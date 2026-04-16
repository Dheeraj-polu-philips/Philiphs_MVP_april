import { LightningElement,api, wire, track } from 'lwc';
import { subscribe,unsubscribe, publish, APPLICATION_SCOPE, MessageContext } from 'lightning/messageService';
import ConversationEndUserChannel from '@salesforce/messageChannel/lightning__conversationEndUserMessage';
import ConversationAgentSendChannel from '@salesforce/messageChannel/lightning__conversationAgentSend';
import ChatEventChannel from '@salesforce/messageChannel/AIChatListeners__c';
import { updateRecord,getRecord} from 'lightning/uiRecordApi';
import operationsField from '@salesforce/schema/MessagingSession.B2C_AI_Operations__c';
import transcriptField from '@salesforce/schema/MessagingSession.B2C_AI_Original_Transcript__c';
import alltranscriptField from '@salesforce/schema/MessagingSession.B2C_AI_All_Original_Transcript__c';
import enduser from '@salesforce/label/c.B2C_AI_Log_EndUser';
import chatbot from '@salesforce/label/c.B2C_AI_Log_ChatBot';
import { refreshApex } from '@salesforce/apex'; // ADD
import UC5OriginalTriggerChannel from '@salesforce/messageChannel/UC5AIOriginalMessage__c';
import ConversationEndedChannel from '@salesforce/messageChannel/lightning__conversationEnded';
import syncConversationMessages from '@salesforce/apex/B2C_AI_Chatbot_Dailogue.syncConversationMessages';
import MaxLength from "@salesforce/label/c.B2C_MessageLength";
import locale from '@salesforce/i18n/locale';

const endUserTypes = enduser.split(',').map(t => t.trim());
const isEndUserType = (t) => endUserTypes.includes(t);

const chatbotTypes = chatbot.split(',').map(t => t.trim());
const isChatbotType = (t) => chatbotTypes.includes(t);

const FIELDS = [
    'MessagingSession.B2C_AI_Original_Transcript__c',
    'MessagingSession.B2C_AI_Operations__c',
    'MessagingSession.B2C_Translation_Sync__c',
    'MessagingSession.MessagingEndUser.B2C_Translated_Chat_Transcript__c',
    'MessagingSession.MessagingEndUser.B2C_Translated_Chat_Transcript2__c',
    'MessagingSession.MessagingEndUserId'
];

const TRANSCRIPT_MAX = 130000; // slightly under 131072 safety

export default class b2C_ConversationListener extends LightningElement {
    @api recordId;
    @track messages = [];
    subscriptionEndUser = null;
    subscriptionAgent = null;
    transcript = [];
    tranallscript = [];
    messageArray = [];
    rendered = false;
    allMessagesRecieved;
    saveTimer;
    flagDataInserted=false;
    expectedValue=null;
    originalMessages='';
    source;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    record;
    @wire(MessageContext) messageContext;
    
   
    async  handleMessagesLoaded(event) {
        const opsValue = (this.record?.data?.fields?.B2C_AI_Operations__c?.value || '').split(';').map(v=>v.trim()).filter(v=>v);
        const ops = [...opsValue];
        if (!this.rendered && !ops.includes('UC3 - Messages')) {
            
            ops.push('UC3 - Messages');
            const newValue = ops.join(';'); 
            try {
                await updateRecord({
                    fields: {
                        Id: this.recordId,
                        [operationsField.fieldApiName]: newValue
                    }
                });
               this.rendered = true;
                // Force wire refresh to avoid stale overwrite
                await refreshApex(this.record);
                const refreshed = this.record?.data?.fields?.B2C_AI_Operations__c?.value;

                const raw = event.detail.userMessages || [];
                 this.transcript = raw
                .filter(m => isEndUserType(m.type) || isChatbotType(m.type))
                .map(m => [isEndUserType(m.type) ? 'U' : 'B', m.content]);
                this.tranallscript= raw
                .filter(m => isEndUserType(m.type) || isChatbotType(m.type))
                .map(m => [isEndUserType(m.type) ? 'U' : 'B', m.content,m.timestamp]);
                 this.scheduleSave(true);
               
            } catch (e) {
                console.error('[Listener] Update operations failed', e);
            }
        } else {
            console.log('[Listener] UC3 - Messages already present or previously added');
        }
          
}
        
connectedCallback() {
        this.subscribeToAgent();
        this.subscribeToEndUser();
        this.subscribeToEndMessageChannel();
    }

    subscribeToEndMessageChannel() {
        if (!this.subscriptionEnd) {
            this.subscriptionEnd = subscribe(
                this.messageContext,
                ConversationEndedChannel,
                (message) => this.handleEndMessage(message),
                { scope: APPLICATION_SCOPE }
            );
            if (this.subscriptionEnd) {
                console.log('Subscribed to ConversationEndedChannel', this.subscriptionEnd);
            }
           
        }
    }
   handleEndMessage(message) {
        if(this.recordId == message.recordId){
            //callout
           const syncValue= this.record.data.fields.B2C_Translation_Sync__c.value;
            if(!syncValue){
           syncConversationMessages({recId:this.recordId})
            .then(transResult => {
                let parsed;
                try {
                    parsed = typeof transResult === 'string' ? JSON.parse(transResult) : transResult;
                    
                    this.appendCompactTranscriptFromParsed(parsed);
                } catch (e) {
                    console.error('[ConversationLiatner] translateAll parse error', e);
                    return;
                }
            });
        }
   }
   }
    subscribeToAgent() {
        if (!this.subscriptionAgent) {
            this.subscriptionAgent = subscribe(
                this.messageContext,
                ConversationAgentSendChannel,
                (m) => this.handleOutgoingMessage(m),
                { scope: APPLICATION_SCOPE }
            );
        }
    }

    subscribeToEndUser() {
        if (!this.subscriptionEndUser) {
            this.subscriptionEndUser = subscribe(
                this.messageContext,
                ConversationEndUserChannel,
                (m) => this.handleIncomingMessage(m),
                { scope: APPLICATION_SCOPE }
            );
        }
    }

    handleIncomingMessage(message) {
        if (message.recordId === this.recordId) {
        // Check if the new message content is the same as the last one in the transcript
        const lastMessage = this.transcript.length > 0 ? this.transcript[this.transcript.length - 1] : null;
        
        if (!lastMessage || lastMessage[1] !== message.content) {
            this.transcript.push(['U', message.content]);
            this.tranallscript.push(['U', message.content,message.timestamp]);
            this.scheduleSave(true);
           
            try {
                const evt = {
                    recordId: this.recordId,
                    content: message.content,
                    name: message.name || 'EndUser',
                    timestamp: (typeof message.timestamp === 'number') ? message.timestamp : Date.now(),
                    direction: 'incoming'
                };
                publish(this.messageContext, ChatEventChannel, evt);
            } catch (e) {
                console.warn('[Listener] ChatEvent publish (incoming) failed', e);
            }
        } else {
            console.log('Duplicate incoming message detected, skipping save.');
        }
    }
    }

    handleOutgoingMessage(message) {
        if (message.recordId === this.recordId) {
       const lastMessage = this.transcript.length > 0 ? this.transcript[this.transcript.length - 1] : null;
        if (!lastMessage || lastMessage[1] !== message.content) {
            this.transcript.push(['A', message.content]);
             this.tranallscript.push(['A', message.content,message.timestamp]);
            this.scheduleSave(false);
            try {
                console.log('@@Publishing outgoing message event:', message.content);
                const evt = {
                    recordId: this.recordId,
                    content: message.content,
                    name: message.name || 'Agent',
                    timestamp: (typeof message.timestamp === 'number') ? message.timestamp : Date.now(),
                    direction: 'outgoing'
                };
               publish(this.messageContext, ChatEventChannel, evt);
            } catch (e) {
                // eslint-disable-next-line no-console
                console.warn('[Listener] ChatEvent publish (outgoing) failed', e);
            }
        } else {
            console.log('Duplicate outgoing message detected, skipping save.');
        }
    }
    }

    scheduleSave(flag) {
        clearTimeout(this.saveTimer);
        this.saveTimer = setTimeout(() => this.saveTranscript(flag), 400); // debounce
    }

 


     saveTranscript(flag) {
        const json = JSON.stringify(this.transcript);
        const jsonall=JSON.stringify(this.tranallscript);
    
        const truncated = json.length > TRANSCRIPT_MAX ? json.slice(0, TRANSCRIPT_MAX - 1) + ']' : json;
        const truncatedall = jsonall.length > TRANSCRIPT_MAX ? jsonall.slice(0, TRANSCRIPT_MAX - 1) + ']' : jsonall; 
        this.originalMessages=truncated;
         if(this.originalMessages && flag){
            // Publish original messages to UC5OriginalTriggerChannel via LMS
            try {
                
                publish(this.messageContext, UC5OriginalTriggerChannel, {
                    recordId: this.recordId,
                    content: this.originalMessages,
                    name: 'user',
                    timestamp: Date.now()
                });
            } catch (e) {
                console.warn('[UC5Trigger] Failed to publish original transcript', e);
            }
            }


        const fields = {
            Id: this.recordId,
            [transcriptField.fieldApiName]: truncated,
            [alltranscriptField.fieldApiName]:truncatedall
        };

        updateRecord({ fields })
            .then(() => {
               console.log('Successfully saved B2C_AI_Original_Transcript__c');
            })
            .catch(error => this.logError('Error saving transcript', error));
    }

    logError(label, error) {
        let msg = '';
        if (error?.body) {
            if (Array.isArray(error.body)) {
                msg = error.body.map(e => e.message).join(' | ');
            } else {
                msg = error.body.message || JSON.stringify(error.body);
            }
        } else {
            msg = error?.message || JSON.stringify(error);
        }
        console.error(`${label}: ${msg}`, error);
    }

     disconnectedCallback() {
        this.isDisconnected = true;
        clearTimeout(this.saveTimer);
        if (this.subscriptionAgent) {
            try { unsubscribe(this.subscriptionAgent); } catch (e) { /* noop */ }
            this.subscriptionAgent = null;
        }
        if (this.subscriptionEndUser) {
            try { unsubscribe(this.subscriptionEndUser); } catch (e) { /* noop */ }
            this.subscriptionEndUser = null;
        }
    }

    errorCallback(error, stack) {
        // eslint-disable-next-line no-console
        console.error('[B2C_ConversationListener] errorCallback', error, stack);
    }

    /**
     * Build and append compact transcript entries to transcript fields.
     */
    appendCompactTranscriptFromParsed(parsed) {
        try {
            const translations = parsed?.translatedChat?.translations || [];
            const tsList = Array.isArray(parsed?.timestamps) ? parsed.timestamps : [];
            if (!Array.isArray(translations) || translations.length === 0) {
                return;
            }

            // Map roles
            const roleMap = { user: 'User', agent: 'Agent', bot: 'Bot' };

            // Determine next id from existing compact arrays stored on MessagingEndUser
            const translatedChat = this.record?.data?.fields?.MessagingEndUser?.value?.fields?.B2C_Translated_Chat_Transcript__c?.value || '';
            const translatedChatNew = this.record?.data?.fields?.MessagingEndUser?.value?.fields?.B2C_Translated_Chat_Transcript2__c?.value || '';

            let existingCompactAll = [];
            try {
                const arr1 = translatedChat ? JSON.parse(translatedChat) : [];
                const arr2 = translatedChatNew ? JSON.parse(translatedChatNew) : [];
                existingCompactAll = ([]).concat(Array.isArray(arr1) ? arr1 : [], Array.isArray(arr2) ? arr2 : []);
            } catch (e) {
                existingCompactAll = [];
            }

            const lastExistingId = existingCompactAll.length && typeof existingCompactAll[existingCompactAll.length - 1].id === 'number'
                ? existingCompactAll[existingCompactAll.length - 1].id
                : 0;
            
            const newItems = translations.map((t, idx) => {
            const ts = tsList?.[idx];
            const role = (t.role || '').toLowerCase();
            if(role=='bot'){
               this.source='Bot';
            }
            else if(role=='agent'){
                this.source='Agent';
            }
            else{
                this.source='User';
            }
             return {
                    id: lastExistingId + idx + 1,
                    a: roleMap[role] ,
                    timestamp:ts,
                    t: t.timestamp,
                    s:this.source,
                    c: t.translatedChatMessage ||  ''
                };
            });

            const chatTranscriptUpdated = JSON.stringify(newItems);
            // Prepare field updates for MessagingEndUser through parent record update
            // We need parent Id and nested field paths; using Lightning UI API we set fields on parent and child via relationship fields by Id.
            const endUserId = this.record?.data?.fields?.MessagingEndUserId?.value;
            const fields = { Id: this.recordId };

            // Enforce per-field MaxLength bucket logic exactly as requested
            const maxLen = Number(MaxLength) || 130000;
            if ((translatedChat.length + chatTranscriptUpdated.length) <= maxLen) {
                // Append into first bucket
                const current = translatedChat ? JSON.parse(translatedChat) : [];
                const merged = JSON.stringify([...(Array.isArray(current) ? current : []), ...newItems]);
                // Assign to child field via relationship update shape
                fields.B2C_Translated_Chat_Transcript__c = merged;
            } else if ((translatedChatNew.length + chatTranscriptUpdated.length) <= maxLen) {
                const current2 = translatedChatNew ? JSON.parse(translatedChatNew) : [];
                const merged2 = JSON.stringify([...(Array.isArray(current2) ? current2 : []), ...newItems]);
                fields.B2C_Translated_Chat_Transcript2__c= merged2;
            } else {
                // Roll buckets: move bucket2 -> bucket1, write new to bucket2
                const moved = translatedChatNew || '[]';
                fields.B2C_Translated_Chat_Transcript__c = moved;
                fields.MessagingEndUser.B2C_Translated_Chat_Transcript2__c = chatTranscriptUpdated;
            }

            // If UI API cannot directly write nested child fields without Id, include child Id if available
            if (endUserId) {
                 fields.Id = endUserId;
            }

             const recordInput = { fields };
            updateRecord(recordInput)
                .then(() => {
                    console.log('[AppendTranscript] updated success ');
                })
                .catch(error => this.logError('[AppendTranscript] Error', error));
        } catch (e) {
           
            console.error('[AppendTranscript] Unexpected error', e);
        }
    }

    formatToLoggedInUserDateTime(timestamp) {
   if (!timestamp) return '';
    
    const date = new Date(Number(timestamp));
    return date.toLocaleString(locale, {
        year: 'numeric',
        month: '2-digit',
        day: '2-digit',
        hour: '2-digit',
        minute: '2-digit',
        second: '2-digit',
        hour12:true
    });
}
}