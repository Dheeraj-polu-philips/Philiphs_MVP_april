import { LightningElement, track, api, wire } from 'lwc';
import { publish, subscribe, unsubscribe, APPLICATION_SCOPE, MessageContext } from 'lightning/messageService';
import { updateRecord, getRecord,getFieldValue } from 'lightning/uiRecordApi';
import MaxLength from "@salesforce/label/c.B2C_MessageLength";
import ChatEventChannel from '@salesforce/messageChannel/AIChatListeners__c';
import EmojiPickerLMS from '@salesforce/messageChannel/AIUC1toEmojiPicker__c'; // To send record Id from UC1 to emoji picker
import UC5TriggerChannel from '@salesforce/messageChannel/UC5AISuggestions__c';//LMS to send translated data to UC5 
import getLanguages from '@salesforce/apex/B2C_AI_TranslationLanguage.getLanguages';
import create_AI_Feedback  from '@salesforce/apex/B2C_AI_TranslationLanguage.create_AI_Feedback';
import getDefaultLanguage from '@salesforce/apex/B2C_AI_TranslationLanguage.getDefaultLanguage'; 
import getDefaultTargetLanguage from '@salesforce/apex/B2C_AI_TranslationLanguage.getDefaultTargetLanguage';
import languageTranslate from '@salesforce/apex/B2C_AI_TranslationLanguage.languageTranslate';
import getOwnerId from '@salesforce/apex/B2C_AI_TranslationLanguage.getOwnerId';
import getStatus from '@salesforce/apex/B2C_AI_TranslationLanguage.getStatus';
import getChatTranscript from '@salesforce/apex/B2C_AI_TranslationLanguage.getChatTranscript';
import getChatTranscriptnew from '@salesforce/apex/B2C_AI_TranslationLanguage.getChatTranscriptMessages';
import getLastMessages from '@salesforce/apex/B2C_AI_TranslationLanguage.getLastMessages';
import getAPILanguageCode from '@salesforce/apex/B2C_AI_TranslationLanguage.getAPILanguageCode';
import getErrorMetadata from '@salesforce/apex/B2C_AI_TranslationLanguage.getErrorMetadata';
import getSystemErrorMetadata from '@salesforce/apex/B2C_AI_TranslationLanguage.getSystemErrorMetadata';
import recentMessage from '@salesforce/label/c.B2C_Recent_Message';
import Id from '@salesforce/user/Id';
import translating from '@salesforce/label/c.B2C_Translating';
import showTooltip from '@salesforce/label/c.B2C_showTooltip';
import conversation from '@salesforce/label/c.b2c_conversation';
import endchat from '@salesforce/label/c.b2c_endchat';
import timeOut from '@salesforce/label/c.B2C_TimeOut';
import Type_Message from '@salesforce/label/c.b2c_TypeMessage';
import erroCallback_Message from '@salesforce/label/c.B2C_AI_ErrorCallback';
import system_Message_FIELD from '@salesforce/schema/MessagingSession.B2C_System_Message__c';
import sync_FIELD from '@salesforce/schema/MessagingSession.B2C_Translation_Sync__c';
import getOperationField from '@salesforce/apex/B2C_AI_TranslationLanguage.getOperationField';
import end_User_Language from '@salesforce/schema/MessagingSession.EndUserLanguage';
import Client_Message_FIELD from '@salesforce/schema/MessagingSession.B2C_Client_Original_Messages__c';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import operationsField from '@salesforce/schema/MessagingSession.B2C_AI_Operations__c';
import enduser from '@salesforce/label/c.B2C_AI_Log_EndUser';
import chatbot from '@salesforce/label/c.B2C_AI_Log_ChatBot';
import { refreshApex } from '@salesforce/apex';
import translateChatMessages from '@salesforce/apex/B2C_AI_Chatbot_Dailogue.translateChatMessages';
import translateAllChatMessages from '@salesforce/apex/B2C_AI_Chatbot_Dailogue.translateAllChatMessages';
import TIME_ZONE from '@salesforce/i18n/timeZone';
import getLastMessage from '@salesforce/apex/B2C_AI_TranslationLanguage.getAgentLastTranslatedMessage';
import setAgentLastTranslatedMessage from '@salesforce/apex/B2C_AI_TranslationLanguage.setAgentLastTranslatedMessage';
import publishToUC1 from '@salesforce/messageChannel/AIUC5toUC1Message__c';// To get the Messages sent from UC5 to UC1
import ConversationEndedChannel from '@salesforce/messageChannel/lightning__conversationEnded';
import locale from '@salesforce/i18n/locale';



const FIELDS = [
    'MessagingSession.B2C_Client_Original_Messages__c',
    'MessagingSession.B2C_Agent_Translated_Messages__c',
    'MessagingSession.B2C_System_Message__c',
    'MessagingSession.MessagingEndUserId',
    'MessagingSession.MessagingEndUser.B2C_Translated_Chat_Transcript__c',
    'MessagingSession.MessagingEndUser.B2C_Translated_Chat_Transcript2__c',
    'MessagingSession.MessagingEndUser.B2C_Translated_Chat_Summary__c', 
    'MessagingSession.B2C_AI_Translated_Script__c',
    'MessagingSession.Status',
    'MessagingSession.EndUserLanguage',
    'MessagingSession.B2C_AI_Operations__c'
];

export default class B2C_AI_TranslateChat extends NavigationMixin(LightningElement) {
    languageMismatch;
    userId = Id;
    ownerId;
    ownerFirstName = '';
    @api recordId;
    agentChatConfig;
    userChatConfig;
    @wire(MessageContext) messageContext;
    @track messages = [];
    newMessage = '';
    optionsNew;
    @track errorMessage = '';
    errorCode = '';
    errorDesc = '';
    @track sourceLanguage = '';
    @track safetyMessage = '';
    needsScroll = false;
    subscription = null;
    subscriptionEnd = null;
    subscriptionAgent = null;
    errorMsg = '';
    agentTwodigitCode = '';
    @track agentCode = '';
    @track userCode = '';
    autoMessage = '';
    isTranslating = false;
    disableSend = true;
    disableTextarea = false;
    disableButton=false;
    translatingText = translating;
    showTooltipText=showTooltip;
    name = conversation;
    mostRecent=recentMessage;
    endChat = endchat;
    typeMessage = Type_Message;
     status ='';
    errorMap = new Map();
    systemMessage='';
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS }) record;
    namedCredential = 'Chat_Translation';
    @track identifiedLanguage = '';
    @track identLangDisp = '';
    messageQueue = [];
    messageQueueAgent=[];
    processingMessage = false;
    processingMessageAgent = false;
    donotSend;
    routingNoticeSent = false;
    hasRendered = false;
    userMessages = [];
    messagesProcessed = false;
    //@track offlineMessage = false;
    @track isEndChatClicked = false;
    errorMessageCall = '';
    enduserCode='';
    showTooltip=false;
    parsedChatTranscript;
    component;
    feature;
    attribute1='';
    attribute2='';
    translatedMsg;
    operationsList = []; 
    formatChatBotMessages=[];
    wiredResult;
    refreshFlag=false;
    chatLogConfig;
    clientOriginalMessages = ''; 
    agentTranslatedMessages='';
    translationInFlight = false;
    lastAgentMessage='';
    @track showSessionStart = false;
    @track showJumpToRecent = false;
    flagDataInserted=false;
    expectedTranslatedValue=null;
    translatedMessages='';
    @track translatedOut = '';

    // ADD for dedupe and order
    attachmentIds = new Set();
    lastHandleTime = 0;
    transcriptLoading = true;
    newFilesBuffer = [];
    attachmentsIndex = new Map();
    titleIndex = new Map();
    processedFileIds = new Set();
    lastTimestamp = 0;
    messageFlag='';
    lastAgentOriginalSent = '';
    lastAgentTranslatedSent = '';
    lastAgentTranslationTimestamp = 0;
    echoWindowMs = 4000;
    translationEchoSet = new Set();
    ATTACH_PLACEHOLDER_MERGE_WINDOW_MS = 4000;
    preventFlagFile= false;
    successAgent = false;
    sendMessageQueue = [];
    processingOutgoingMessage = false;
    get isSyncAlreadyTrue() {
    return getFieldValue(this.record.data, sync_FIELD) === true;
    }

    userTimeZone = TIME_ZONE || Intl.DateTimeFormat().resolvedOptions().timeZone || 'UTC';
       // ADD normalization helpers
    normalizeFileTitle(raw) {
        return (raw || '')
            .replace(/[\u202f\u00a0]/g,' ')
            .replace(/\s+/g,' ')
            .trim()
            .toLowerCase();
    }
    baseFileTitle(raw) {
        return this.normalizeFileTitle(raw)
            .replace(/\.(png|jpe?g|gif|bmp|webp|svg|pdf|txt|docx?|pptx?|xlsx?|csv)$/i,'');
    }

    // ADD timestamp helpers
    nextTimestamp(base) {
        const now = base || Date.now();
        if (now <= this.lastTimestamp) this.lastTimestamp += 1;
        else this.lastTimestamp = now;
        return this.lastTimestamp;
    }
  
    sortMessagesByTimestamp() { this.messages.sort((a,b)=>(a.timestamp||0)-(b.timestamp||0)); }
    updateMessageIds() { this.messages.forEach((m,i)=> m.id = i+1); }

    indexAttachmentMessage(m) {
        if (!m.file) return;
        const id = m.file.id;
        const norm = this.normalizeFileTitle(m.file.title || '');
        if (id && !this.attachmentsIndex.has(id)) this.attachmentsIndex.set(id, m);
        if (norm && !this.titleIndex.has(norm)) this.titleIndex.set(norm, m);
    }

    // ADD dedupe helpers
    cleanupDuplicateAttachmentPlaceholders() {
        if (!this.messages.length) return;
        const attachmentsByNorm = new Map();
        const attachmentsByBase = new Map();
        this.messages.forEach(m => {
            if (m.type === 'attachment' && m.file?.title) {
                const fn = this.normalizeFileTitle(m.file.title);
                const bn = this.baseFileTitle(m.file.title);
                (attachmentsByNorm.get(fn) || attachmentsByNorm.set(fn, []).get(fn)).push(m);
                (attachmentsByBase.get(bn) || attachmentsByBase.set(bn, []).get(bn)).push(m);
            }
        });
        const toRemove = new Set();
        this.messages.forEach(m => {
            if (m.a === 'System' || m.file) return;
            if (typeof m.c !== 'string') return;
            const norm = this.normalizeFileTitle(m.c);
            const base = this.baseFileTitle(m.c);
            const relatedFull = attachmentsByNorm.get(norm) || [];
            const relatedBase = attachmentsByBase.get(norm) || attachmentsByBase.get(base) || [];
            const related = [...new Set([...relatedFull, ...relatedBase])];
            if (!related.length) return;
            const close = related.some(att => Math.abs((att.timestamp||0)-(m.timestamp||0)) < ATTACH_PLACEHOLDER_MERGE_WINDOW_MS);
            if (close || related.length) toRemove.add(m);
        });
        this.messages.forEach(m => {
            if (m.type === 'attachment' && !m.file && typeof m.c === 'string') {
                const norm = this.normalizeFileTitle(m.c);
                const base = this.baseFileTitle(m.c);
                if (attachmentsByNorm.has(norm) || attachmentsByBase.has(base)) toRemove.add(m);
            }
        });
        if (toRemove.size) {
            this.messages = this.messages.filter(m => !toRemove.has(m));
        }
        this.sortMessagesByTimestamp();
        this.updateMessageIds();
    }

    dedupeAttachmentMessages() {
        if (!this.messages.length) return;
        const byDoc = new Map();
        const byTitle = new Map();
        const toRemove = new Set();

        this.messages.forEach(m=>{
            if (m.type !== 'attachment' || !m.file) return;
            const doc = m.file.id;
            const norm = this.normalizeFileTitle(m.file.title||'');
            if (doc) {
                if (!byDoc.has(doc)) byDoc.set(doc, m);
                else toRemove.add(m);
            } else if (norm) {
                if (!byTitle.has(norm)) byTitle.set(norm, m);
                else toRemove.add(m);
            }
        });

        if (toRemove.size) {
            this.messages = this.messages.filter(m=> !toRemove.has(m));
        }
        this.sortMessagesByTimestamp();
        this.updateMessageIds();
        // Rebuild indices
        this.attachmentsIndex.clear();
        this.titleIndex.clear();
        this.messages.forEach(m=> { if (m.type==='attachment' && m.file) this.indexAttachmentMessage(m); });
    }

    pruneAttachmentDuplicatesStrong() {
        if (!this.messages?.length) return;
        const seenDoc = new Set();
        const seenTitle = new Set();
        const toRemove = new Set();
        this.messages.forEach(m=>{
            if (m.type === 'attachment' && m.file) {
                const doc = m.file.id;
                const norm = this.normalizeFileTitle(m.file.title||'');
                let dup = false;
                if (doc) dup = seenDoc.has(doc);
                else if (norm) dup = seenTitle.has(norm);
                if (dup) toRemove.add(m);
                else {
                    if (doc) seenDoc.add(doc);
                    if (norm) seenTitle.add(norm);
                }
            }
        });
        if (toRemove.size) {
            this.messages = this.messages.filter(m=> !toRemove.has(m));
            this.sortMessagesByTimestamp();
            this.updateMessageIds();
        }
        // Rebuild indexes
        this.attachmentsIndex.clear();
        this.titleIndex.clear();
        this.messages.forEach(m=> { if (m.type==='attachment' && m.file) this.indexAttachmentMessage(m); });
    }

    finalAttachmentConsolidation() {
        // Collapse multiple messages having identical filename followed by same docId (edge race)
        const map = new Map(); // norm+docId -> earliest
        const toRemove = new Set();
        this.messages.forEach(m=>{
            if (m.type === 'attachment' && m.file) {
                const key = (m.file.id||'') + '|' + this.normalizeFileTitle(m.file.title||'');
                if (!map.has(key)) map.set(key, m);
                else toRemove.add(m);
            }
        });
        if (toRemove.size) {
            this.messages = this.messages.filter(m=> !toRemove.has(m));
            this.sortMessagesByTimestamp();
            this.updateMessageIds();
        }
    }

    // ADD buffer helpers
    bufferFiles(files) {
        files.forEach(f=>{
            if (!this.newFilesBuffer.some(b=> b.contentDocumentId === f.contentDocumentId)) {
                this.newFilesBuffer.push(f);
            }
        });
    }
    flushBufferedFiles() {
        if (!this.newFilesBuffer.length) return;
        const buffered = [...this.newFilesBuffer];
        this.newFilesBuffer = [];
        this.handleNewFiles({ detail:{ files: buffered } });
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

    @wire(getChatTranscript, { sessionId: '$recordId' })
    wiredTranscript(result) {
        this.wiredResult = result;
        if (result.data) {
            try {
             //  this.messages=result.data;

               // this.processTranscript(result.data);
                const incoming = JSON.parse(result.data);
                  // convert timestamps
        const processedMessages  = incoming.map(msg => {
        const t = this.formatToLoggedInUserDateTime(msg.timestamp);
        return {
            ...msg,
            t:t,
            timestamp:msg.timestamp
        };
    });
    this.messages=[...processedMessages];
                if (!Array.isArray(incoming)) {
                    console.warn('[TranslateChat] Transcript not array');
                    return;
                }
                const now = Date.now();
                const latestLocalTs = this.messages.length ? this.messages[this.messages.length - 1].timestamp : 0;
                const blockOverwrite = (now - latestLocalTs) < 2000 && this.messages.length > 0;
                if (!this.messages.length) {
                    this.messages = incoming;
                } else if (!blockOverwrite) {
                    const existingKeys = new Set(this.messages.map(m => (m.c || '') + '|' + (m.timestamp || '')));
                    const newOnes = incoming.filter(m => !existingKeys.has((m.c || '') + '|' + (m.timestamp || '')));
                    if (newOnes.length) {
                        this.messages = [...this.messages, ...newOnes];
                    }
                } else {
                    console.log('[TranslateChat] Skipped transcript overwrite (recent local additions)');
                }
                this.sortMessagesByTimestamp?.();
                this.updateMessageIds?.();
            } catch (e) {
                console.error('[TranslateChat] Transcript parse error', e);
            }
        } else if (result.error) {
            console.error('[TranslateChat] Transcript wire error', result.error);
        }
    }
 
 
    

    handleScroll(event) {
        const container = event.target;
        const scrollTop = container.scrollTop;
        const scrollHeight = container.scrollHeight;
        const clientHeight = container.clientHeight;
        this.showSessionStart = scrollTop === 0;
        const isAtBottom = scrollTop + clientHeight >= scrollHeight - 5;
        this.showJumpToRecent = !isAtBottom;
    }

       scrollToBottomNew() {
        const chatList = this.template.querySelector('.chat-scroll-container');
                if (chatList) {
                    window.requestAnimationFrame(() => {
                        chatList.scrollTop = chatList.scrollHeight;
                    });
                }
            this.showJumpToRecent = false;
        }
  

    async handleMessagesLoaded(event) {
        const endUserTypes = enduser.split(',').map(t => t.trim());
        const chatbotTypes = chatbot.split(',').map(t => t.trim());
        const isEndUserType = (t) => endUserTypes.includes(t);
        const isChatbotType = (t) => chatbotTypes.includes(t);
    
        await getOperationField({ recId: this.recordId })
            .then(opsData => {
                this.operationsList = Array.isArray(opsData) ? opsData : (opsData ? opsData.split(';') : []);
            })
            .catch(error => console.error('error in Operation field', error));
       if (!this.hasRendered && !(this.operationsList.includes('UC1 - OfflineMessages'))) {   
            
            const ops = [...this.operationsList];
            ops.push('UC1 - OfflineMessages');
                try {
                    updateRecord({ fields: { Id: this.recordId, [operationsField.fieldApiName]: ops.join(';') } });
                } catch (e) {
                    console.error('Error updating operations picklist', e);
                }
            this.hasRendered = true;
            this.userMessages = event.detail.userMessages || [];
            
            if (this.userMessages.length) {
                const filtered = this.userMessages.filter(m => isEndUserType(m.type) || isChatbotType(m.type));
                this.userMessages = filtered;
                this.formatChatBotMessages = filtered.map((m,i)=> {
                    const type = isEndUserType(m.type) ? 'U' : 'B';
                    return [type, {
                        content: m.content,
                        name: type === 'U' ? 'Guest' : 'Bot',
                        recordId: this.recordId,
                        timestamp: m.timestamp || Date.now(),
                        orderId: i
                    }];
                });
            } else {
                console.warn('[TranslateChat] No userMessages in event.detail');
            }
             await this.fetchAndRenderChatbotMessages();
        } else {
            console.log('[TranslateChat] handleMessagesLoaded skipped (already rendered)');
        }
    }


async fetchAndRenderChatbotMessages() {
    if (!this.recordId) {return; }
    if (this.translationInFlight) { return; }
    if (!this.chatLogConfig) {
        this.chatLogConfig = { sourceLocale:"", targetLocale:" ", agentTimeZone:"", chatMessages:[], numberOfMessages:0, streaming:false };
    }
    try {
        const [src, tgt] = await Promise.all([
            getDefaultLanguage({ recId: this.recordId }).catch(e => { return null; }),
            getDefaultTargetLanguage({ recId: this.recordId }).catch(e => {return null; })
        ]);
        if (src) this.chatLogConfig.sourceLocale = src.B2C_API_Language_Code__c;
        if (tgt) this.chatLogConfig.targetLocale = tgt.B2C_API_Language_Code__c;
        this.chatLogConfig.agentTimeZone = this.userTimeZone;
    } catch (e) {
        console.error('[TranslateChat] Locale fetch error', e);
    }

    // Build chatMessages
    const baseNow = Date.now();
    const chatMessages = Array.isArray(this.formatChatBotMessages)
        ? this.formatChatBotMessages.map((row,i)=>{
            if (!Array.isArray(row) || row.length < 2) return null;
            const type = row[0];
            const obj = row[1];
            const content = obj && typeof obj === 'object' ? obj.content : '';
            if (!content) return null;
            const speaker = (type === 'U' || type === 'B') ? type : (type === 'user' ? 'U' : 'B');
            const ts = (obj && typeof obj.timestamp === 'number') ? obj.timestamp : (baseNow + i);

            return [speaker, content, ts, i];   
        }).filter(v=>v)
        : [];


   const combinedContents = (Array.isArray(this.formatChatBotMessages)
        ? this.formatChatBotMessages
            .filter(([type]) => type === 'U')
            .map(([_, msg]) => (msg && msg.content) ? msg.content : '')
            .filter(c => c && c.trim().length)
        : [])
        .join('{{');
    const combinedOriginals = combinedContents; 
    updateRecord({
        fields: { Id: this.recordId, [Client_Message_FIELD.fieldApiName]: combinedOriginals
         }
    }).then(()=> {
        console.log('[TranslateChat] Original messages saved (pre-translation). len=', combinedOriginals.length);
    }).catch(e=> console.error('[TranslateChat] Original save error', e));
    this.isTranslating=true;
    // Prepare request
    const requestBody = {
        sourceLocale: this.chatLogConfig.sourceLocale,
        targetLocale: this.chatLogConfig.targetLocale,
        agentTimeZone: this.chatLogConfig.agentTimeZone,
        chatMessages: chatMessages.map(m => [m[0], m[1], m[2]]),
        numberOfMessages: chatMessages.length,
        streaming: false
    };
    // Store timestamps from chatMessages keyed by index for use after translation
    const chatTimestamps = chatMessages.map(m => m[2]);

    this.translationInFlight = true;
    translateChatMessages({
        sessionId: this.recordId,
        request: JSON.stringify(requestBody)
        
    }).then(raw => {
       let parsed;
        try { parsed = JSON.parse(raw);} catch(e) {
            return;
        }
        const translations = parsed?.translatedChat?.translations;
        if (!Array.isArray(translations) || !translations.length) {
           return;
        }
       
        if (translations.length) {
           translations.forEach((t, index) => {
                const originalTimestamp = chatTimestamps[index];
                const isUser = t.role === 'user' ? true : false;
                const newMessage={
                    id: this.messages.length + 1,
                    a: isUser ? 'User' : 'Bot',
                    c: t.translatedChatMessage || t.originalChatMessage || '',
                    t: this.formatToLoggedInUserDateTime(originalTimestamp),
                    s:'Bot',
                    type: isUser ? 'received' : 'sent',
                    class: isUser
                        ? 'slds-chat-listitem slds-chat-listitem_inbound'
                        : 'slds-chat-listitem slds-chat-listitem_outbound',
                    msgClass: isUser
                        ? 'slds-chat-message__text slds-chat-message__text_inbound fixed-width-message'
                        : 'slds-chat-message__text slds-chat-message__text_outbound fixed-width-message outbound-chat-bot',
                    timestamp: originalTimestamp
                };
                this.messages=[...this.messages,newMessage];
            });
        }
        this.saveChatLogs(true);
        this.scrollToBottom();
        return refreshApex(this.wiredResult);
       
    }).catch(err => {
        console.error('[TranslateChat] FAST translation call failed', err);
    }).finally(()=>{
        this.translationInFlight = false;
        this.isTranslating=false;
    });
}

adjustTextAreaHeight(el) {
    if (!el) return;
    const maxPx = 224; 
    el.style.height = 'auto';
    const newH = el.scrollHeight;
    el.style.height = (newH > maxPx ? maxPx : newH) + 'px';
    el.style.overflowY = newH > maxPx ? 'auto' : 'hidden';
}

   handleInput(event) {
    const textArea = event.target;
    this.newMessage = textArea.value.trim();
    this.showTooltip = !!this.newMessage.trim();
    this.adjustTextAreaHeight(textArea);
    if (this.newMessage.length === 0) {
        textArea.style.height = '33px';
    } else {
        this.adjustTextAreaHeight(textArea);
    }
   
    if (event.key === 'Enter' && event.shiftKey) {
        event.preventDefault();
        const start = textArea.selectionStart;
        const end = textArea.selectionEnd;
        const alreadyBefore = start > 0 && textArea.value.charAt(start - 1) === '\n';
        if(!alreadyBefore){
          textArea.value = textArea.value.slice(0, start) + '\n' + textArea.value.slice(end);
          textArea.selectionStart = textArea.selectionEnd = start + 1;  
        }
        this.newMessage = textArea.value;
        this.adjustTextAreaHeight(textArea);
        return;
    }
 
    if (event.key === 'Enter') {
       event.preventDefault();
        this.setDisableLogic();
        if (!this.disableTextarea && this.newMessage.trim().length) {
            this.sendMessage(this.newMessage);
            textArea.value = '';
            this.showTooltip = false;
            this.adjustTextAreaHeight(textArea);
        }
    } else {
        this.setDisableLogic();
    }
}

    setDisableLogic() {
        const isBlank = !this.newMessage || !this.newMessage.trim().length;
        if ((this.ownerId === this.userId) && (this.status === 'Active')) {
            this.disableTextarea = false;
            this.disableSend = isBlank;
        } else {
            this.disableTextarea = true;
            this.disableSend = true;
        }
    }

convertLinks(text) {
   const urlRegex = /((?:https?:\/\/|www\.)[^\s<>"\[\]{}|\\^`]+)/gi;
   return text.replace(urlRegex, function(url) {
        let hyperlink = url.trim();
        hyperlink = hyperlink.replace(/[.,;:!?]+$/, '');
        if (!hyperlink.match(/^https?:\/\//i)) {
            hyperlink = 'https://' + hyperlink;
        }
        return hyperlink;
    });
}

normalizeEchoText(txt) {
    return (txt || '')
        .replace(/<[^>]+>/g,'')    
        .replace(/&nbsp;/g,' ')
        .replace(/\s+/g,' ')
        .trim()
        .toLowerCase();
}
markTranslationEcho(text) {
    const norm = this.normalizeEchoText(text);
    if (norm) {
        this.translationEchoSet.add(norm);
        if (this.translationEchoSet.size > 50) {
           this.translationEchoSet = new Set(Array.from(this.translationEchoSet).slice(-30));
        }
    }
}
isTranslationEcho(text) {
    return this.translationEchoSet.has(this.normalizeEchoText(text));
}

extractFirstUrl(text) {
    if (!text) return null;
    // Prefer anchor href
    const anchor = text.match(/<a[^>]+href=["'](https?:\/\/[^"']+|www\.[^"']+)["']/i);
    let url = anchor ? anchor[1] : null;
    if (!url) {
        const plain = text.match(/https?:\/\/[^\s<>"']+|www\.[^\s<>"']+/i);
        url = plain ? plain[0] : null;
    }
    if (!url) return null;
    if (url.startsWith('www.')) url = 'https://' + url;
    url = url.replace(/[),.;!?]+$/,'');
    return url;
}

     sendTextMessage() {
    if(this.newMessage!=''){
       this.sendMessage(this.newMessage);
     }
    }
    
    async sendMessage(message) {
    if (typeof message !== 'string' || message.trim() === '') return;

    // Enqueue and process sequentially to preserve order
    return new Promise((resolve, reject) => {
        this.sendMessageQueue.push({ message, resolve, reject });
        this._processOutgoingQueue();
    });
  }
  
   async _processOutgoingQueue() {
    if (this.processingOutgoingMessage || this.sendMessageQueue.length === 0) return;
    this.processingOutgoingMessage = true;

    const { message, resolve, reject } = this.sendMessageQueue.shift();

    try {
        const result = await this._sendMessageInternal(message);
        resolve(result);
    } catch (err) {
        reject(err);
    } finally {
        this.processingOutgoingMessage = false;
        // Process next message in the queue
        this._processOutgoingQueue();
    }
  }

  async _sendMessageInternal(message) {
    try {
    if(typeof message === 'string' && message.trim() !== '') {
        this.errorMessage = '';
        this.errorCode = '';
        this.errorDesc = '';
        this.safetyMessage = '';
        this.showTooltip = false;
        this.donotSend = false;
       if (this.refs?.textArea) {
            this.refs.textArea.value = '';
            this.refs.textArea.style.height = '37px';
        }
        const systemMessages = this.record?.data?.fields?.B2C_System_Message__c?.value;
        if (!systemMessages && !this.routingNoticeSent) {
            try {
                const auto = await getSystemErrorMetadata({ agentLanguage: this.agentCode });
                if (auto) {
                    this.messages.push({
                        id: this.messages.length + 1,
                        a: 'System',
                        t:new Date().toLocaleString(locale,{
                             year: 'numeric',
                             month: '2-digit',
                             day: '2-digit',
                             hour: '2-digit',
                             minute: '2-digit',
                             second: '2-digit',
                             hour12:true
                        }),
                        c: auto,
                        s: 'agent',
                        type: 'system',
                        class: 'slds-chat-listitem slds-chat-listitem_outbound',
                        msgClass: 'slds-chat-message__text fixed-width-message safety-alert-box',
                        timestamp: Date.now()
                    });
                    
                }
                const sysMsg = await getSystemErrorMetadata({ agentLanguage: this.userCode });
                if (sysMsg) {
                     
                    this.systemMessage = sysMsg;
                    this.messageQueueAgent.push(sysMsg);
                    await this.processNextAgentMessage();
                    this.refs.lwcToolKitApi.sendTextMessage(this.recordId, { text: sysMsg });
                    this.routingNoticeSent = true;
                    const fields = { Id: this.recordId };
                    if (this.isSyncAlreadyTrue) {
                       fields[system_Message_FIELD.fieldApiName] = true;
                     } else {
                       fields[sync_FIELD.fieldApiName] = true;
                       fields[system_Message_FIELD.fieldApiName] = true;
                      }
                    await updateRecord({fields}).catch(()=>{
                        console.error('@@error updating system field');
                    });
                }
            } catch (e) {
                console.error('System metadata error', e);
            }
        }

        
        let outbound = message;
        const hasLinks = this.hasLinksInText(outbound);
      
        if (hasLinks) outbound = this.convertLinks(outbound);
         this.messages.push({
            id: this.messages.length + 1,
            a: 'Agent',
            c: outbound,
            t:new Date().toLocaleString(locale,{
                             year: 'numeric',
                             month: '2-digit',
                             day: '2-digit',
                             hour: '2-digit',
                             minute: '2-digit',
                             second: '2-digit',
                             hour12:true
             }),
            hasLinks,
            type: 'sent',
            class: 'slds-chat-listitem slds-chat-listitem_outbound',
            msgClass: 'slds-chat-message__text slds-chat-message__text_outbound fixed-width-message outbound-color',
            timestamp: Date.now()
        });

       
        this.scrollToBottom();
        this.userChatConfig.sentenceToTranslate = outbound;
        const raw = await languageTranslate({
            requestBody: JSON.stringify(this.userChatConfig),
            namedCredential: this.namedCredential,
            recordID: this.recordId,
            operation: 'null'
        });

        const resp = JSON.parse(raw);
        const issues = resp.translatedText.issues || [];
        issues.forEach(issue => {
            const identifiedLanguage = issue.identifiedLanguage || '';
            const desc = this.errorMap?.[issue.issueCode] ?? '';
            if (desc) {
                this.messages.push({
                    id: this.messages.length + 1,
                    a: 'System',
                    t:new Date().toLocaleString(locale,{
                             year: 'numeric',
                             month: '2-digit',
                             day: '2-digit',
                             hour: '2-digit',
                             minute: '2-digit',
                             second: '2-digit',
                             hour12:true
                        }),
                    c: `${desc} ${identifiedLanguage}`,
                    s: 'Agent',
                    type: 'system',
                    class: 'slds-chat-listitem slds-chat-listitem_outbound',
                    msgClass: 'slds-chat-message__text fixed-width-message safety-alert-box',
                    timestamp: Date.now()
                });
                if (issue.issueCode?.startsWith('5004')) {
                    this.donotSend = true;
                }
            }
        });
        const safetyWords = resp.translatedText.safetyWords || [];
        if (safetyWords.length) {
            const safetyText = safetyWords.map(w => w.safetyWordTargetLocale).join(', ');
            const safetyLabel = this.errorMap?.['Safety'] || '';
            if (safetyLabel) {
                this.messages.push({
                    id: this.messages.length + 1,
                    a: 'System',
                    t:new Date().toLocaleString(locale,{
                             year: 'numeric',
                             month: '2-digit',
                             day: '2-digit',
                             hour: '2-digit',
                             minute: '2-digit',
                             second: '2-digit',
                             hour12:true
                     }),
                    c: `${safetyLabel} ${safetyText}`,
                    s: 'Agent',
                    type: 'system',
                    class: 'slds-chat-listitem slds-chat-listitem_outbound',
                    msgClass: 'slds-chat-message__text fixed-width-message safety-alert-box',
                    timestamp: Date.now()
                });
            }
        }

       
        if (!this.donotSend && !this.chatBotSend) {
            const translatedRaw = resp.translatedText.translation || '';
            const singleUrl = this.extractFirstUrl(translatedRaw);
            const deliver = singleUrl || translatedRaw;
            const who = (message.name || '').toLowerCase();
            this.refs.lwcToolKitApi.sendTextMessage(this.recordId, { text: translatedRaw }); 
            this.markTranslationEcho(deliver);
        }
       
         
        if (this.messages.length) {   
            this.saveChatLogs(false);
            this.scrollToBottom();
        }
        this.newMessage = '';
        this.identifiedLanguage = '';
        this.errorDesc = '';
        return resp;
    }
    } catch (err) {
        this.messages.push({
            id: this.messages.length + 1,
            a: 'System',
            t:new Date().toLocaleString(locale,{
                             year: 'numeric',
                             month: '2-digit',
                             day: '2-digit',
                             hour: '2-digit',
                             minute: '2-digit',
                             second: '2-digit',
                             hour12:true
            }),
            c: timeOut,
            s: 'Agent',
            type: 'system',
            class: 'slds-chat-listitem slds-chat-listitem_outbound',
            msgClass: 'slds-chat-message__text fixed-width-message safety-alert-box',
            timestamp: Date.now()
        });
        if (this.messages.length) this.saveChatLogs(false);
        this.newMessage = '';
        this.identifiedLanguage = '';
        this.errorDesc = '';
        return Promise.reject(err);
    }
}

    connectedCallback() {
        this.scrollToBottomNew();
        this.transcriptLoading = true;
        this.agentChatConfig = {
            "sourceLocale": "",
            "targetLocale": "",
            "author": "user",
            "sentenceToTranslate": "",
            "numberOfMessages": 0,
            "streaming": false,
            "sessionContext": ""
        };
        this.userChatConfig = {
            "sourceLocale": "",
            "targetLocale": "",
            "author": "agent",
            "sentenceToTranslate": "",
            "numberOfMessages": 0,
            "streaming": false,
            "sessionContext": ""
        };
        this.chatLogConfig = {
            "sourceLocale": "",
            "targetLocale": "",
            "agentTimeZone":"",
            "chatMessages": [],    
            "numberOfMessages": 0,
            "streaming": false,
           
        };
        this.messages = [];
        getDefaultLanguage({ recId: this.recordId })
            .then(result => {
                this.agentChatConfig.sourceLocale = result.B2C_API_Language_Code__c;
                this.userChatConfig.targetLocale = result.B2C_API_Language_Code__c;
                this.userCode = this.userChatConfig.targetLocale.split('-')[0];
            })
            .catch(error => {
                console.error('error in getDefaultLanguage' + error);
            });

        getDefaultTargetLanguage({ recId: this.recordId })
            .then(result => {
                this.agentChatConfig.targetLocale = result.B2C_API_Language_Code__c;
                this.userChatConfig.sourceLocale = result.B2C_API_Language_Code__c;
                this.agentCode = this.userChatConfig.sourceLocale.split('-')[0];
                getErrorMetadata({ agentLanguage: this.agentCode,operation:'UC1'})
                    .then(result => {
                        this.errorMap = result;
                    })
                    .catch(error => {
                        console.error('Error in fetchErrorMessage:', error);
                    });
            })
            .catch(error => {
                console.error('error in getDefaultTargetLanguage' + JSON.stringify(error));
            });
        
        this.subscribeToChatEventChannel();
        this.subscribeToEndMessageChannel();
        this.subscriptionUC5();
        this.fetchLanguages();
        
         getChatTranscriptnew({ sessionId: this.recordId })
                    .then(transcript => {
                      if (transcript) {
                            this.messages = JSON.parse(transcript);
                            let base = Date.now() - (this.messages.length * 2);
                            this.messages.forEach((m,i)=>{
                                if (typeof m.timestamp !== 'number') {
                                    if (m.t) {
                                        const pt = Date.parse(m.t);
                                        m.timestamp = isNaN(pt) ? base+i : pt;
                                    } else {
                                        m.timestamp = base+i;
                                    }
                                }
                                this.lastTimestamp = Math.max(this.lastTimestamp, m.timestamp);
                                m.t = this.formatToLoggedInUserDateTime(m.timestamp);
                                if (m.type==='attachment' && m.file?.id) {
                                    if (!this.attachmentsIndex.has(m.file.id)) {
                                        this.attachmentIds.add(m.file.id);
                                        this.indexAttachmentMessage(m);
                                    }
                                }
                               if (m.file && m.file.isImage && !m.file.thumbUrl && m.file.versionId) {
                                    m.file.thumbUrl = '/sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB120BY90&versionId=' + m.file.versionId;
                                }
                            });
                            
                         
                            this.cleanupDuplicateAttachmentPlaceholders();
                            this.dedupeAttachmentMessages();
                            this.pruneAttachmentDuplicatesStrong();
                            this.finalAttachmentConsolidation();
                            this.sortMessagesByTimestamp();
                            this.updateMessageIds();
                        }
                    })
                    .catch(error => {
                        console.error('Error fetching chat transcript:', error);
                    })
                    .finally(()=>{
                        this.transcriptLoading = false;
                        this.flushBufferedFiles();
                        setTimeout(()=> this.scrollToBottomNew(), 50);
                    });

         getOwnerId({ recId: this.recordId })
                    .then(ownerData => {
                        if (ownerData) {
                            // Support both new Map response and legacy string
                            if (typeof ownerData === 'string') {
                                this.ownerId = ownerData;
                            } else {
                                this.ownerId = ownerData.OwnerId || ownerData.ownerId || this.ownerId;
                                this.ownerFirstName = ownerData.OwnerFirstName || ownerData.ownerFirstName || this.ownerFirstName;
                            }
                        }
                    })
                    .catch(error => {
                        console.error('Error fetching OwnerId', error);
                    });
        getStatus({ recId: this.recordId })
            .then(statusData => {
                if (statusData) {
                    this.status = statusData;
                    if(this.status!='Active'){
                        this.disableButton=true;
                    }
                    this.setDisableLogic();
                     publish(this.messageContext, EmojiPickerLMS, {
                        recordId: this.recordId,
                        status:this.status
                 });
                }
            })
            .catch(error => {
                console.error('Error fetching status', error);
            });
    }

    fetchLanguages() {
        getLanguages()
            .then((data) => {
                this.optionsNew = data.map((language) => ({
                    label: language.B2C_Language__c,
                    value: language.B2C_language_code__c
                }));
                this.optionsNew.sort((a, b) => a.label.localeCompare(b.label));
                getDefaultLanguage({ recId: this.recordId })
                    .then((defaultLanguage) => {
                        if (defaultLanguage && defaultLanguage.B2C_Language__c) {
                            this.optionsNew = this.optionsNew.map((option) => {
                                if (option.label === defaultLanguage.B2C_Language__c) {
                                    option.label = `Auto-detect (${defaultLanguage.B2C_Language__c})`;
                                }
                                return option;
                            });
                            this.sourceLanguage = defaultLanguage.B2C_language_code__c;
                        }
                    })
                    .catch((error) => {
                        console.error('Error fetching default language:', error);
                        this.sourceLanguage = 'en-GB';
                    });
            })
            .catch((error) => {
                console.error('Error fetching languages:', error);
            });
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
           this.disableButton= true;
           this.disableTextarea=true;
            publish(this.messageContext, EmojiPickerLMS, {
                        recordId: this.recordId,
                        status: 'Ended'
                 });
        }
   }
    async subscribeToChatEventChannel() {
       if (!this.subscription) {
            this.subscription = subscribe(
                this.messageContext,
                ChatEventChannel,
                async (message) => {
                    try {
                        if (!message || message.recordId !== this.recordId) return;
                        const direction = (message.direction || '').toLowerCase();
                      if (direction === 'incoming') {
                           if (message.content)this.handleReceiveMessage(message);
                        } else {
                          try {
                               const result = await getLastMessage({ recId: this.recordId });
                               this.lastAgentMessage = result ? result.split("{{").pop() : '';
                           } catch (error) {
                               console.error('Error fetching last agent message', error);
                           }
                            if(!this.lastAgentMessage?.includes(message.content)){
                           
                            this.handleSendMessage(message);
                             }
                        }
                    } catch (e) {
                        console.warn('[TranslateChat] ChatEvent handling error', e);
                    }
                },
                { scope: APPLICATION_SCOPE }
            );
        }
    }

    subscriptionUC5() {
        //To get data from UC5 
        if (!this.subscriptionUC5Ref) {
            this.subscriptionUC5Ref = subscribe(
                this.messageContext,
                publishToUC1,
                (message) => {
                    try {
                         if (( message.recordId == this.recordId) && (message.content)) {
                            this.sendMessage(message.content);
                        }
                    } catch (e) {
                        console.warn('[TranslateChat] UC5 subscription handler error', e);
                    }
                },
                { scope: APPLICATION_SCOPE }
            );
        }
    }
    

    // Handler for message received by component
    handleMessageEnd(message) {
        this.recordId = message.recordId;
    }

    disconnectedCallback() {
        if (this.subscription) {
            unsubscribe(this.subscription);
            this.subscription = null;
        }
        if (this.subscriptionUC5Ref) {
            unsubscribe(this.subscriptionUC5Ref);
            this.subscriptionUC5Ref = null;
        }
        if (this.subscriptionAgent) {
            unsubscribe(this.subscriptionAgent);
            this.subscriptionAgent = null;
        }
        if (this.subscriptionEnd) {
            unsubscribe(this.subscriptionEnd);
            this.subscriptionEnd = null;
        }
        this.messageQueue = [];
        this.messageQueueAgent=[];
        this.sendMessageQueue = [];
        this.processingOutgoingMessage = false;
        this.processingMessage = false;
        this.messages = [];
        this.newMessage = '';
        this.errorMessage = '';
        this.errorCode = '';
        this.errorDesc = '';
    }

    hasLinksInText(text) {
    const urlRegex = /((?:https?:\/\/|www\.)[^\s<>"\[\]{}|\\^`]+)/gi;
    return urlRegex.test(text);
}
  
    async handleReceiveMessage(message) {
    try {
        if (!message || message.recordId !== this.recordId) {
            return null;
        }
        this.messageQueue.push(message);
        this.processNextClientMessage();
        this.agentChatConfig.sentenceToTranslate = message.content;
        this.isTranslating = true;
        this.scrollToBottom();

        const raw = await languageTranslate({
            requestBody: JSON.stringify(this.agentChatConfig),
            namedCredential: this.namedCredential,
            recordID: this.recordId,
            operation: 'Quality Feedback'
        });

        const resp = JSON.parse(raw);
        this.isTranslating = false;

        let translated = resp.translatedText.translation || '';
        let hasLinks = this.hasLinksInText(translated);
        if (hasLinks) translated = this.convertLinks(translated);
        const last = this.messages[this.messages.length - 1];
        if (last && last.c === translated) {
            return resp;
        }
        this.messages.push({
            id: this.messages.length + 1,
            a: 'User',
            t: this.formatToLoggedInUserDateTime(message.timestamp), 
            c: translated,
            hasLinks,
            type: 'received',
            isCustomerMessage: true,
            original: message.content,
            class: 'slds-chat-listitem slds-chat-listitem_inbound',
            msgClass: 'slds-chat-message__text slds-chat-message__text_inbound fixed-width-message',
            orderId: typeof message.orderId === 'number' ? message.orderId : undefined,
            timestamp:message.timestamp
        });
       if (!this.isSyncAlreadyTrue) {
         updateRecord({
          fields: {
           Id: this.recordId,
           [sync_FIELD.fieldApiName]: true
         }
        }).catch(()=>{
           console.error('@@error updating sync field');
        });
      }


        // Translation issues
        const issues = resp.translatedText.issues || [];
        issues.forEach(issue => {
            const identifiedLanguage = issue.identifiedLanguage || '';
            const desc = this.errorMap?.[issue.issueCode] ?? '';
            if (desc) {
                this.messages.push({
                    id: this.messages.length + 1,
                    a: 'System',
                    t: new Date().toLocaleString(locale,{
                             year: 'numeric',
                             month: '2-digit',
                             day: '2-digit',
                             hour: '2-digit',
                             minute: '2-digit',
                             second: '2-digit',
                             hour12:true
                    }),
                    c: `${desc} ${identifiedLanguage}`,
                    s: 'User',
                    type: 'system',
                    class: 'slds-chat-listitem slds-chat-listitem_inbound',
                    msgClass: 'slds-chat-message__text fixed-width-message safety-alert-box',
                    orderId: typeof message.orderId === 'number' ? message.orderId : undefined,
                    timestamp:message.timestamp
                });
            }
        });

        // Safety words
        const safetyWords = resp.translatedText.safetyWords || [];
        if (safetyWords.length) {
            const safetyText = safetyWords.map(w => w.safetyWordTargetLocale).join(', ');
            const safetyLabel = this.errorMap?.['Safety'] || '';
            if (safetyLabel) {
                this.messages.push({
                    id: this.messages.length + 1,
                    a: 'System',
                    t:new Date().toLocaleString(locale,{
                             year: 'numeric',
                             month: '2-digit',
                             day: '2-digit',
                             hour: '2-digit',
                             minute: '2-digit',
                             second: '2-digit',
                             hour12:true
                    }),
                    c: `${safetyLabel} ${safetyText}`,
                    s: 'User',
                    type: 'system',
                    class: 'slds-chat-listitem slds-chat-listitem_inbound',
                    msgClass: 'slds-chat-message__text fixed-width-message safety-alert-box',
                    orderId: typeof message.orderId === 'number' ? message.orderId : undefined,
                    timestamp:message.timestamp
                });
            }
        }
        if (this.messages.length) {
            this.saveChatLogs(true);
            this.scrollToBottom();
        }
        return resp;
    } catch (e) {
       this.messages.push({
            id: this.messages.length + 1,
            a: 'System',
            t:new Date().toLocaleString(locale,{
                             year: 'numeric',
                             month: '2-digit',
                             day: '2-digit',
                             hour: '2-digit',
                             minute: '2-digit',
                             second: '2-digit',
                             hour12:true
            }),
            c: timeOut,
            s: 'User',
            type: 'system',
            class: 'slds-chat-listitem slds-chat-listitem_inbound',
            msgClass: 'slds-chat-message__text fixed-width-message safety-alert-box',
            timestamp:message.timestamp
      });
        if (this.messages.length) this.saveChatLogs(true);
        this.isTranslating = false;
        return Promise.reject(e);
    }

}

    async processNextClientMessage() {
        if (this.processingMessage || this.messageQueue.length === 0) return;
        this.processingMessage = true;
        const message = this.messageQueue.shift();
       if (!this.clientOriginalMessages && this.record.data) {
            
            this.clientOriginalMessages = this.record.data.fields.B2C_Client_Original_Messages__c.value || '';
        }
        if (this.clientOriginalMessages) {
            this.clientOriginalMessages += '{{' + message.content;
        } else {
            this.clientOriginalMessages = message.content;
        }

        const fields = {};
        fields['Id'] = this.recordId;
        fields[Client_Message_FIELD.fieldApiName] = this.clientOriginalMessages;
        const recordInput = { fields };

        try {
            await updateRecord(recordInput);
            this.success = true;
            this.error = undefined;
        } catch (error) {
            this.error = error.body.message;
            this.success = false;
        } finally {
            this.processingMessage = false;
            this.processNextClientMessage();
        }
    }

 async processNextAgentMessage() {
       if (this.processingMessageAgent || this.messageQueueAgent.length === 0) return;
        this.processingMessageAgent = true;
        this.messageFlag = this.messageQueueAgent.shift();
     try {
            await setAgentLastTranslatedMessage({ recId: this.recordId, agentLastMessage: this.messageFlag });
            this.successAgent = true;
            this.error = undefined;

        } catch (error) {
            this.error = error?.body?.message || error?.message || String(error);
            this.successAgent = false;
        } finally {
            this.processingMessageAgent = false;
            this.processNextAgentMessage();
        }
    }


    handleSendMessage(message) {
        const last = this.messages[this.messages.length - 1];
        if (last && last.c === message.c) {
            return ;
        }
        this.messages.push({
            id: this.messages.length + 1,
            a: 'Agent',
            t: this.formatToLoggedInUserDateTime(message.timestamp),
            c: message.content,
            type: 'sent',
            class: 'slds-chat-listitem slds-chat-listitem_outbound',
            msgClass: 'slds-chat-message__text slds-chat-message__text_outbound outbound-color',
            timestamp:message.timestamp
        });
        if (!this.isSyncAlreadyTrue) {
         updateRecord({
          fields: {
           Id: this.recordId,
           [sync_FIELD.fieldApiName]: true
         }
        
        }).catch(()=>{
           console.error('@@error updating sync field');
        });
      }

        if (this.messages.length) {
            this.saveChatLogs(false);
            this.scrollToBottom();
        }
    }

   handleLanguageSelectNew(event) {
        this.sourceLanguage = event.detail.value;
         this.fetchLanguageCode(this.sourceLanguage);
    }

  
   fetchLanguageCode(selectedLanguageCode) {
        getAPILanguageCode({ languageCode: selectedLanguageCode })
            .then((apiLanguageCode) => {
                if (apiLanguageCode) {
        this.agentChatConfig.sourceLocale = apiLanguageCode;
        this.userChatConfig.targetLocale = apiLanguageCode;
        this.userCode = this.userChatConfig.targetLocale.split('-')[0];
        this.attribute1=this.record.data.fields.EndUserLanguage.value || '';
         const fields = {};
         fields['Id'] = this.recordId;
         fields[end_User_Language.fieldApiName] = selectedLanguageCode;
         const recordInput = { fields };
         updateRecord(recordInput)
            .then(() => {
            this.success = true;
            this.error = undefined;
         })
           .catch(error => {
            this.error = error.body.message;
            this.success = false;
        });

        this.component='Translation';
        this.feature='Language Selector';
        this.attribute2=this.sourceLanguage;
        this.create_Feedback();
                    
     } 
     })
      .catch((error) => {
                console.error('Error fetching API language code:', error);
     });

   }
    saveChatLogs(flag) {
       if (!this.record || !this.record.data) {
            return;
        }
        this.normalizeAttachmentTypes();
        this.cleanupDuplicateAttachmentPlaceholders();
        this.dedupeAttachmentMessages();
        this.pruneAttachmentDuplicatesStrong();
        this.finalAttachmentConsolidation();
        this.messages.forEach(m=>{
            if (typeof m.timestamp !== 'number') {
                m.timestamp = this.nextTimestamp();
                m.t = new Date(m.timestamp).toLocaleString();
            }
            if (!m.t) m.t = new Date(m.timestamp).toLocaleString();
        });
        this.sortMessagesByTimestamp();
        this.updateMessageIds();

        const chatTranscript = JSON.stringify(this.messages);
        this.parsedChatTranscript = JSON.parse(chatTranscript);
        const chatSummary = this.parsedChatTranscript.filter((message) => message.a !== 'System').map(({ id, a, c }) => ({
            id, a, c
        }));
        const chatSummaryUpdated = JSON.stringify(chatSummary);
        const chatNew = this.parsedChatTranscript.map(({ id, a, t, c, s, type, file, timestamp }) => ({
            id, a, t, c, s, type, file, timestamp
        }));
        const chatTranscriptUpdated = JSON.stringify(chatNew);
        if (this.record.data) {
            const messagingEndUserId = this.record.data.fields.MessagingEndUserId.value;
            const fields = {};
            fields.Id = messagingEndUserId;
            fields.B2C_Translated_Chat_Summary__c = chatSummaryUpdated;
            this.setAI_TraslatedData(this.parsedChatTranscript,flag);
            const translatedChat = this.record.data.fields.MessagingEndUser.value.fields.B2C_Translated_Chat_Transcript__c.value || '';
            const translatedChatNew = this.record.data.fields.MessagingEndUser.value.fields.B2C_Translated_Chat_Transcript2__c.value || '';
           if ((translatedChat.length + chatTranscriptUpdated.length) <= MaxLength) {
               fields.B2C_Translated_Chat_Transcript__c = chatTranscriptUpdated;
            } else if ((translatedChatNew.length + chatTranscriptUpdated.length) <= MaxLength) {
                fields.B2C_Translated_Chat_Transcript2__c = chatTranscriptUpdated;
            } else {
                fields.B2C_Translated_Chat_Transcript__c = '';
                fields.B2C_Translated_Chat_Transcript__c = this.record.data.fields.MessagingEndUser.value.fields.B2C_Translated_Chat_Transcript2__c.value;
                fields.B2C_Translated_Chat_Transcript2__c = chatTranscriptUpdated;
            }

            const recordInput = { fields };
            updateRecord(recordInput)
                .then(() => {
                     if(this.refreshFlag){
                        this.refreshFlag=false;
                        return refreshApex(this.wiredResult)
                    .then(()=>{
                       this.scrollToBottom();
                        });
              
             }
                })
                .catch((error) => {
                    console.error('@Error updating B2C_Translated_Chat_Transcript__c field:', error);
                });
           
        }
    }


    async setAI_TraslatedData(parsedChatTranscript,flag) {
           
    const chatTranslated = parsedChatTranscript.filter((message) => message.a !== 'System' && message.type !== 'attachment')
    .map(({ a, c }) => {
        let role;
         const author = a?.trim();
        if (author === 'Agent') {
            role = 'A';
        } else if (author === 'User') {
            role = 'U';
        } else if (author === 'Bot') {
            role = 'B';
        }
        return [role, c];
    });

    const chatTranslatedUpdated = JSON.stringify(chatTranslated);
    const fields = {};
    fields.Id = this.recordId;
    fields.B2C_AI_Translated_Script__c = chatTranslatedUpdated;
    this.translatedMessages=chatTranslatedUpdated;
    if (this.translatedMessages) {
           if(!this.preventFlagFile && flag){
            this.preventFlagFile= false;
           publish(this.messageContext, UC5TriggerChannel, {
               recordId: this.recordId,
               content: this.translatedMessages || '',
               name: 'user',
               timestamp: Date.now()
           });
        }
           
        }

    const recordInput = { fields };
    updateRecord(recordInput)
                .then(() => {
                    console.log('@Successfully updated B2C_AI_Translated_Script__c field.');
                })
                .catch((error) => {
                    console.error('@Error updating B2C_AI_Translated_Script__c field:', error);
                });
   

}
    scrollToBottom() {
        this.needsScroll = true;
    }

    renderedCallback() {
        if (this.needsScroll) {
            const chatList = this.template.querySelector('.chat-scroll-container');
            if (chatList) {
                window.requestAnimationFrame(() => {
                    chatList.scrollTop = chatList.scrollHeight;
                });
            }
            this.needsScroll = false;
        }
        // Publish status to EmojiPicker when it changes to non-Active
        const currentStatus = this.sessionStatus;
        if (currentStatus && currentStatus !== 'Active' && currentStatus !== this._lastStatusPublished) {
            this._lastStatusPublished = currentStatus;
            publish(this.messageContext, EmojiPickerLMS, {
                recordId: this.recordId,
                status: currentStatus
            });
        }
    }
      // Handler for emoji picker
    handleEmojiSelected(event) {
        const emoji = event.detail.emoji;
        const textarea = this.refs.textArea;
        if (textarea) {
            const currentValue = textarea.value || '';
            const cursorPos = textarea.selectionStart || currentValue.length;
            const newValue = currentValue.slice(0, cursorPos) + emoji + currentValue.slice(cursorPos);
            textarea.value = newValue;
            this.newMessage = newValue;
            this.disableSend = !this.newMessage.trim();
            // Set cursor after emoji
            textarea.selectionStart = textarea.selectionEnd = cursorPos + emoji.length;
            textarea.focus();
        }
    }
     handleFeedbackSubmitted(event) {
        const { messageId, rating, comment } = event.detail;
    }

    refreshHandle() {
        this.component='Translation';
        this.feature='Refresh/Retry';
        this.attribute1='';
        this.attribute2='';
        this.create_Feedback();
        getLastMessages({ sessionId: this.recordId })
            .then(messages => {
                if (messages && messages.length > 0) {
                    const translationPromises = messages.map((originalMessage, idx) => {
                        this.agentChatConfig.sentenceToTranslate = originalMessage;
                        return languageTranslate({
                            requestBody: JSON.stringify(this.agentChatConfig),
                            namedCredential: this.namedCredential,
                            recordID: this.recordId,
                            operation:'Refresh/Retry'
                        })
                            .then(result => {
                                const translatedMessage = JSON.parse(result).translatedText.translation;
                                return { idx, translatedMessage };
                            })
                            .catch(error => {
                                return { idx, translatedMessage: '[Translation failed]' };
                            });
                    });

                    Promise.all(translationPromises).then(results => {
                        results.sort((a, b) => a.idx - b.idx);
                        const orderedTranslations = results.map(r => r.translatedMessage);
                        const newMessage={
                            id: this.messages.length + 1,
                            a: 'User',
                            t:new Date().toLocaleString(locale,{
                             year: 'numeric',
                             month: '2-digit',
                             day: '2-digit',
                             hour: '2-digit',
                             minute: '2-digit',
                             second: '2-digit',
                             hour12:true
                        }),
                            c: orderedTranslations.join('\n'),
                            type: 'received',
                            class: 'slds-chat-listitem slds-chat-listitem_inbound',
                            msgClass: 'slds-chat-message__text slds-chat-message__text_inbound fixed-width-message',
                            timestamp: Date.now()
                        };
                        this.messages=[...this.messages,newMessage];
                        this.saveChatLogs(false);
                      
                    setTimeout(() => {
                        this.scrollToBottom();
                    }, 0);
                    });
                    
                } 
            })
            .catch(error => {
                console.error('Error fetching messages:', error);
            });
        
        
    }

    async endConversation( event ) {
        this.disableButton=true;
        const toolKit = this.refs.lwcToolKitApi;
        let endConversation = await toolKit.endConversation(
            this.recordId
        );
        getStatus({ recId: this.recordId })
            .then(statusData => {
                if (statusData) {
                    this.status = statusData;
                   // this.setDisableLogic();
                   
                }
            })
            .catch(error => {
                console.error('Error fetching status', error);
            });
    }

    get sessionStatus() {
       return this.record.data?.fields.Status.value;
    }

    get isEmojiDisabled() {
        return this.sessionStatus !== 'Active';
    }

     get isTranslateAllDisabled() {
        return this.sessionStatus == 'Active';
    }
    

    // Click handler for Translate All button

         handleTranslateAllMessages() {
            this.isTranslating = true;
            translateAllChatMessages({recId:this.recordId})
            .then(transResult => {
                let parsed;
                try {
                    parsed = typeof transResult === 'string' ? JSON.parse(transResult) : transResult;
                } catch (e) {
                    console.error('[TranslateChat] translateAll parse error', e);
                    return;
                }
                const translations = parsed?.translatedChat?.translations;
                if (!Array.isArray(translations) || !translations.length) {
                    console.warn('[TranslateChat] No translations returned for translateAll');
                    return;
                }
            
                // 2) Clear UI messages and reset indices
                this.messages = [];
                this.attachmentsIndex.clear();
                this.titleIndex.clear();
                this.processedFileIds.clear();
                this.lastTimestamp = 0;

                // 3) Render translations by role
                translations.forEach((t, i) => {
                    const role = (t?.role || '').toLowerCase();
                    const content = t?.translatedChatMessage || '';
                    if (!content) return;

                    // Display timestamp string if provided; else fallback
                    const displayTs = (t?.timestamp && String(t.timestamp).trim().length)
                        ? t.timestamp
                        : new Date().toLocaleString(locale,{
                             year: 'numeric',
                             month: '2-digit',
                             day: '2-digit',
                             hour: '2-digit',
                             minute: '2-digit',
                             second: '2-digit',
                             hour12:true
                        });
                    const tsNum = this.nextTimestamp();
                    let author = 'System';
                    let type = 'system';
                    if (role === 'user') { author = 'User'; type = 'received'; }
                    else if (role === 'agent') { author = 'Agent'; type = 'sent'; }
                    else if (role === 'bot') { author = 'Bot'; type = 'botSent'; }

                    const msgClass = type === 'received'
                        ? 'slds-chat-message__text slds-chat-message__text_inbound fixed-width-message'
                        : (type === 'sent'
                            ? 'slds-chat-message__text slds-chat-message__text_outbound fixed-width-message outbound-color'
                            : 'slds-chat-message__text slds-chat-message__text_outbound fixed-width-message outbound-chat-bot');
                    const className = type === 'received'
                        ? 'slds-chat-listitem slds-chat-listitem_inbound'
                        : (type === 'sent'
                            ? 'slds-chat-listitem slds-chat-listitem_outbound'
                            : 'slds-chat-listitem slds-chat-listitem_outbound');
                    this.messages.push({
                        id: this.messages.length + 1,
                        a: author,
                        t: displayTs,
                        c: content,
                        type,
                        class: className,
                        msgClass: msgClass,
                        timestamp: tsNum
                    });

                });

                // 4) Finalize ordering and UI
                this.sortMessagesByTimestamp();
                this.updateMessageIds();
                this.scrollToBottom();

            })
            .catch(error => {
                console.error('Error in Translate All Messages:', error);
            }).finally(() => {
                this.isTranslating = false;
            });    
        }

    errorCallback(error, stack) {
        this.errorMessageCall =erroCallback_Message;
        this.showToast('Error', this.errorMessageCall, 'error');
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
            mode: 'dismissable'
        });
        this.dispatchEvent(event);
    }
       create_Feedback(){
        create_AI_Feedback({recId:this.recordId,component:this.component,feature:this.feature,attribute1:this.attribute1,attribute2:this.attribute2,additional:''})
       .then(result => {
                        if(result=='success'){
                            console.log('Feedback created');
                        }
                        else{
                            console.log('Feedback not created');
                        }
                    })
        .catch(error => {
                        console.error('error in inserting AI_Feedback' + JSON.stringify(error));
                    });
                    
}

    iconName(ext) {
            switch ((ext || '').toLowerCase()) {
                case 'pdf': return 'doctype:pdf';
                case 'png': case 'jpg': case 'jpeg': case 'gif': case 'bmp': case 'webp': case 'svg': return 'doctype:image';
                case 'xls': case 'xlsx': return 'doctype:excel';
                case 'ppt': case 'pptx': return 'doctype:ppt';
                case 'doc': case 'docx': return 'doctype:word';
                case 'csv': return 'doctype:csv';
                case 'txt': return 'doctype:txt';
                case 'mp4': case 'mov': case 'avi': case 'webm': case 'mkv': case 'm4v': return 'utility:video'; // ADDED
                default: return 'doctype:unknown';
            }
        }
        isImage(ext) {
            return ['png','jpg','jpeg','gif','bmp','webp','svg'].includes((ext||'').toLowerCase());
        }
    
        isVideo(ext) { // ADDED
            return ['mp4','mov','avi','webm','mkv','m4v'].includes((ext||'').toLowerCase());
        }
    
        videoMime(ext) { // ADDED simple mapping
            switch ((ext||'').toLowerCase()) {
                case 'mp4': return 'video/mp4';
                case 'webm': return 'video/webm';
                case 'mov': return 'video/quicktime';
                case 'avi': return 'video/x-msvideo';
                case 'mkv': return 'video/x-matroska';
                case 'm4v': return 'video/x-m4v';
                default: return 'video/mp4';
            }
        }
        mimeType(ext) {
            const e = (ext||'').toLowerCase();
            // Images
            if (this.isImage(e)) {
                switch (e) {
                    case 'png': return 'image/png';
                    case 'jpg':
                    case 'jpeg': return 'image/jpeg';
                    case 'gif': return 'image/gif';
                    case 'bmp': return 'image/bmp';
                    case 'webp': return 'image/webp';
                    case 'svg': return 'image/svg+xml';
                    default: return 'image/*';
                }
            }
            // Videos
            if (this.isVideo(e)) return this.videoMime(e);
            // Common docs
            switch (e) {
                case 'pdf': return 'application/pdf';
                case 'txt': return 'text/plain';
                case 'csv': return 'text/csv';
                case 'xls': case 'xlsx': return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
                case 'doc': case 'docx': return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
                case 'ppt': case 'pptx': return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
                default: return 'application/octet-stream';
            }
        }
        canInlinePlay(ext) { // ADDED (basic browser support check)
            const v = document.createElement('video');
            const mime = this.videoMime(ext);
            return !!v.canPlayType && v.canPlayType(mime) !== '';
        }

        // Ensure any message carrying a file is consistently marked as an attachment
        normalizeAttachmentTypes() {
            if (!Array.isArray(this.messages)) return;
            this.messages.forEach(m => {
                if (m && m.file) {
                    m.type = 'attachment';
                    if (m.a !== 'Agent') {
                        m.class = 'slds-chat-listitem slds-chat-listitem_inbound';
                        m.msgClass = 'slds-chat-message__text slds-chat-message__text_inbound fixed-width-message attachment-message';
                    }
                }
            });
        }
            
        playInlineVideo(event) {
                const container = event.currentTarget;
                const vid = container.querySelector('video');
                if (!vid) return;
                if (vid.paused) {
                    vid.play().then(() => {
                        container.classList.add('playing');
                    }).catch(err => console.error('Video play error', err));
                } else {
                    vid.pause();
                    container.classList.remove('playing');
                }
            }
            blockContextMenu(event) {
                event.preventDefault();
            }
            downloadVideo(event) {
                event.stopPropagation(); // avoid toggling play
                const url = event.currentTarget.dataset.url;
                if (url) {
                    window.open(url, '_blank');
                }
            }
    
        async fetchFiles(initial) {
            if (!this.recordId) return;
            this.loading = initial;
            try {
                const newList = await getRecentImages({
                    sessionId: this.recordId,
                    lastFetched: this.lastFetched || null
                });
    
                if (newList && newList.length) {
                    // Guard missing createdDate
                    let latest = this.lastFetched;
                    newList.forEach(f => {
                        if (f.createdDate) {
                            const cd = new Date(f.createdDate);
                            if (!latest || cd > new Date(latest)) latest = f.createdDate;
                        }
                    });
                    if (latest) this.lastFetched = latest;
    
                    const existingIds = new Set(this.files.map(f => f.contentDocumentId));
                    const decorate = f => {
                        const ext = (f.fileExtension || '').toLowerCase();
                        f.iconName = this.iconName(ext);
                        f.isImage = this.isImage(ext);
                        f.isVideo = this.isVideo(ext);
                        return f;
                    };
                    const decoratedNew = newList.map(decorate);
                    const newlyAdded = decoratedNew.filter(f => f.contentDocumentId && !existingIds.has(f.contentDocumentId));
                    const merged = [...newlyAdded, ...this.files];
                    this.files = merged.length > this.maxVisible ? merged.slice(0, this.maxVisible) : merged;
    
                    if (newlyAdded.length) {
                        this.dispatchEvent(new CustomEvent('newfiles', {
                            detail: { files: newlyAdded }
                        }));
                    }
                } else if (initial && !this.files.length) {
                    this.files = [];
                }
                this.error = undefined;
            } catch (e) {
                this.error = e?.body?.message || e.message;
            } finally {
                this.loading = false;
            }
        }
    
        handleNewFiles(event) {
            this.preventFlagFile= true;
            const now = Date.now();
            if (now - this.lastHandleTime < 2000) return;
            this.lastHandleTime = now;
            const files = event.detail?.files || [];
            if (!files.length) return;
            if (this.transcriptLoading) {
                this.bufferFiles(files);
                return;
            }
            let changed = false;
            let newFiles = files.filter(f => {
                const docId = f.contentDocumentId;
                if (this.processedFileIds.has(docId)) return false;
                this.processedFileIds.add(docId);
                return true;
            });
            if (!newFiles.length) return;
    
            newFiles = newFiles.filter(f => now - new Date(f.createdDate).getTime() < 120000);
            if (!newFiles.length) return;
    
            newFiles.sort((a,b)=> new Date(a.createdDate) - new Date(b.createdDate));
    
            newFiles.forEach(f=>{
                const docId = f.contentDocumentId;
                const normTitle = this.normalizeFileTitle(f.title);
               if (docId && this.attachmentsIndex.has(docId)) return;
               if (!docId && this.titleIndex.has(normTitle)) return;
    
                const fileTs = new Date(f.createdDate).getTime();
                const placeholder = this.messages.find(m =>
                    !m.file &&
                    m.type !== 'system' &&
                    typeof m.c === 'string' &&
                    this.normalizeFileTitle(m.c) === normTitle &&
                    Math.abs((m.timestamp||0) - fileTs) < ATTACH_PLACEHOLDER_MERGE_WINDOW_MS
                );
    
                const ext = (f.fileExtension||'').toLowerCase();
                const isImg = this.isImage(ext);
                const isVid = this.isVideo(ext); 
                const inlinePlayable = isVid && this.canInlinePlay(ext);
                const vidUrl = inlinePlayable
                 ? '/sfc/servlet.shepherd/version/download/' + f.contentVersionId
                : null;
                const fileMeta = {
                    id: docId,
                    versionId: f.contentVersionId,
                    title: f.title,
                    ext,
                    size: f.contentSize,
                    thumbUrl: isImg ? '/sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB120BY90&versionId=' + f.contentVersionId : null,
                    downloadUrl: f.downloadUrl,
                    isImage: isImg,
                    isVideo: isVid,
                    inlinePlayable,  // ADDED
                    videoUrl: vidUrl, // ADDED
                    mimeType: this.mimeType(ext),
                    iconName: isImg ? 'doctype:image' : this.iconName(ext)
                };
    
                if (placeholder) {
                   const stale = this.messages.filter(x =>
                        x !== placeholder &&
                        x.type === 'attachment' &&
                        x.file &&
                        ((docId && x.file.id === docId) ||
                         this.normalizeFileTitle(x.file.title||'') === normTitle)
                    );
                    if (stale.length) {
                        const removeSet = new Set(stale);
                        this.messages = this.messages.filter(m=> !removeSet.has(m));
                    }
                    placeholder.type = 'attachment';
                    placeholder.file = fileMeta;
                    placeholder.msgClass = 'slds-chat-message__text slds-chat-message__text_inbound fixed-width-message attachment-message';
                    placeholder.class = 'slds-chat-listitem slds-chat-listitem_inbound';
                    if (!placeholder.timestamp) {
                        placeholder.timestamp = this.nextTimestamp(fileTs);
                        placeholder.t = this.formatToLoggedInUserDateTime(placeholder.timestamp);
                    }
                    this.indexAttachmentMessage(placeholder);
                    if (docId) this.attachmentIds.add(docId);
                    changed = true;
                    return;
                }
    
                const ts = this.nextTimestamp(fileTs);
                const msg = {
                    a:'User',
                    c:f.title,
                  //  t:new Date(ts).toLocaleString(),
                    t:new Date(ts).toLocaleString(locale,{
                             year: 'numeric',
                             month: '2-digit',
                             day: '2-digit',
                             hour: '2-digit',
                             minute: '2-digit',
                             second: '2-digit',
                             hour12:true
                        }),
                    type:'attachment',
                    file:fileMeta,
                    class:'slds-chat-listitem slds-chat-listitem_inbound',
                    msgClass:'slds-chat-message__text slds-chat-message__text_inbound fixed-width-message attachment-message',
                    timestamp: Date.now()
                };
                this.messages = [...this.messages,msg];
               // this.addMessage(msg);
                if (docId) this.attachmentIds.add(docId);
                changed = true;
            });
    
            if (changed) {
                this.normalizeAttachmentTypes();
                this.cleanupDuplicateAttachmentPlaceholders();
                this.dedupeAttachmentMessages();
                this.pruneAttachmentDuplicatesStrong();
                this.finalAttachmentConsolidation();
                this.saveChatLogs(false);
                this.scrollToBottom();
            }
        }
    
        previewAttachment(event) {
            const docId = event.currentTarget.dataset.docid;
            if (!docId) return;
            this[NavigationMixin.Navigate]({
                type: 'standard__namedPage',
                attributes: { pageName: 'filePreview' },
                state: { selectedRecordId: docId }
            });
        }
        // Disable refresh button when session status is not Active
        get isRefreshDisabled() {
            return this.sessionStatus !== 'Active';
        }
}