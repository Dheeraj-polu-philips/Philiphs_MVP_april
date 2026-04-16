import { LightningElement, track, api, wire } from 'lwc';
import { subscribe, unsubscribe, APPLICATION_SCOPE, MessageContext, publish } from 'lightning/messageService';
import { getRecord,updateRecord } from 'lightning/uiRecordApi';
import UC5TriggerChannel from '@salesforce/messageChannel/UC5AISuggestions__c';//to get translated data from translation
import UC5OriginalTriggerChannel from '@salesforce/messageChannel/UC5AIOriginalMessage__c';//to get original data from conversation listner
import AIChatListeners from '@salesforce/messageChannel/AIChatListeners__c';//To Send message from conversation listner to UC1 and uc5
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import saveSuggestion from '@salesforce/apex/B2C_AI_UC5_SuggestionController.saveSuggestion';
import loadSuggestions from '@salesforce/apex/B2C_AI_UC5_SuggestionController.loadSuggestions';
import deleteSuggestion from '@salesforce/apex/B2C_AI_UC5_SuggestionController.deleteSuggestion';
import getAISuggestions from '@salesforce/apex/B2C_AI_UC5_SuggestionController.getAISuggestions';
import getConsumerRegion from '@salesforce/apex/B2C_AI_UC5_SuggestionController.getConsumerRegion';
import getOwnerName from '@salesforce/apex/B2C_AI_UC5_SuggestionController.getOwnerName';
import getCaseDetails from '@salesforce/apex/B2C_AI_UC5_SuggestionController.getCaseDetails';
import getAgentLanguage from '@salesforce/apex/B2C_AI_TranslationLanguage.get_AgentLanguage';
import getMismatch from '@salesforce/apex/B2C_AI_TranslationLanguage.getMismatch';
import getDefaultLanguage from '@salesforce/apex/B2C_AI_TranslationLanguage.getDefaultLanguage'; 
import getErrorMetadata from '@salesforce/apex/B2C_AI_TranslationLanguage.getErrorMetadata';
import getUserInfoFromAccount from '@salesforce/apex/B2C_AI_UC5_SuggestionController.getUserInfoFromAccount';
import erroCallback_Message from '@salesforce/label/c.B2C_AI_ErrorCallback';
import create_AI_Feedback  from '@salesforce/apex/B2C_AI_TranslationLanguage.create_AI_Feedback';
import B2C_View_Translation_Tab from '@salesforce/customPermission/B2C_View_Translation_Tab';
import getLastMessage from '@salesforce/apex/B2C_AI_TranslationLanguage.getAgentLastTranslatedMessage';
import publishToUC1 from '@salesforce/messageChannel/AIUC5toUC1Message__c';
import getOwnerId from '@salesforce/apex/B2C_AI_TranslationLanguage.getOwnerId';
import getMessageContext from '@salesforce/apex/B2C_AI_UC5_SuggestionController.getMessageContext';
import Id from '@salesforce/user/Id';
import getStatus from '@salesforce/apex/B2C_AI_TranslationLanguage.getStatus';
import ConversationEndedChannel from '@salesforce/messageChannel/lightning__conversationEnded';


const FIELDS = [
    'MessagingSession.Status',
    'MessagingSession.MessagingEndUserId',
    'MessagingSession.B2C_Langauge_Mismatch__c',
    'MessagingSession.B2C_AI_Translated_Script__c',
    'MessagingSession.B2C_AI_Original_Transcript__c',
    'MessagingSession.B2C_AI_Context_UC5__c'

];


export default class B2C_UC5_AI_Suggestions extends LightningElement {
    subscriptionEnd='';
    messagingContext='';
    userId = Id;
    ownerId
    @api recordId;
    @wire(MessageContext) messageContext;
    messageToProcess='';
    isOriginalReady;
    isTranslatedReady;
    @track sessionStatus = 'Initializing...';
    @track isLoadingSuggestions = false;
    @track errorMessage = '';
    @track isExpanded = false; // Component starts collapsed by default
    isExpandedTFragment=false;
    @track namedCredential = 'AI_Suggestion'; // Named credential for AI Suggestions API
    @track namedCredential_AgentInput = 'AI_Suggestion_Agent_Input';
    @track namedCredential_updateSuggestion='AI_Suggestion_Update';
    @track originalTranscript = ''; // Store the original transcript from MessagingSession
    translatedTranscript='';
    @track stagePersonalityData = {};
    @track aiMessagesData = {};
    @track agentGuidanceData = {};
    @track editingGuidanceId = null;
    @track showReferencesModal = false;
    @track currentReferences = [];
    @track currentCardTitle = '';
    userInfo = {};
    agentName='';
    subscription = null;
    subscriptionChat = null;
    subscriptionOriginal=null;
    lastCustomerMessage = '';
    messagetranslated='';
    messageoriginal='';
    hidetranslate=false;
    systemMessage='';
    conversationStageValue='OPENING';
    personalityTypeValue='AUTO_DETECTION';
    factsDetectedList='';
    newAgentMessage='';
    showOverlay = false;
    show_Overlay = false;
    kb_region='';
    agentLocale='';
    userLocale='';
    matchingLocale=false;
    guidances=[];
    showOverlayGuidance=false;
    guidancesReference=[];
    showcard=false;
    showreferences=false;
    referenceData=[];
    agent_updatesuggestions='';
    showOverlayForMessageId=null;
    disableSend=true;
    disableButton=false;
    card_Type='';
    card_Name='';
    card_Id='';
    errorDesc=[];
    showError=false;
    isExpandedStage=true;
    isExpandedMessage=true;
    isExpandedGuide=true;
    agentCode='';
    errorMap='';
    sessionContext='';
    dataMessages;
    resposnePersonlityType='';
    isPersonalityChange=false;
    component='Suggestion';
    feature;
    attribute1='';
    attribute2='';
    deletedSuggestion='';
    isMessageDeleted=false;
    isMessageEdited=false;
    editedSuggestion='';
    existingSuggestion='';
    deletedGuidance='';
    isGuidanceDeleted=false;
    isAgentInput=false;
    isAgentUpdate=false;
    responseAgentInput='';
    agentUpdatedOutput='';
    agentUpdateInput='';
    caseSubject='';
    caseSummary='';
    mismatch=false;
    disableSendMessage=false;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS }) 
    record({ data, error }) {
        try {
        if (data) {
                this.systemMessage=data.fields.B2C_Langauge_Mismatch__c.value;
                this.sessionStatus = data.fields?.Status?.value || 'Unknown';
                console.log('@@sessionStatus'+this.sessionStatus);
                
        } else if (error) {
            console.error('Error fetching record: ', error);
            }
        } catch (err) {
            console.error('Error in @wire record method:', err);
        }
    }


    get showTranslate(){
        const canView = B2C_View_Translation_Tab === true;
        return canView;
    }

   async sendMessage(){
      const textArea = this.template.querySelector('[data-id="replyAssistant"]');
      if (textArea) {
                textArea.value = '';
       }
    this.generateAgentSuggestion(this.messageToProcess);
   }

   async generateAgentSuggestion(customerMessage){
       try {
            this.isLoadingSuggestions=true
          if (typeof customerMessage === 'string') {
                 customerMessage = JSON.parse(customerMessage);
            }
       const requestBody = {
                "dialogue": 
                   customerMessage,
                "userLocale": this.userLocale,
                "agentLocale": this.agentLocale,
                 "conversationStage": this.conversationStageValue ,
                "personalityType": this.personalityTypeValue,
                "agentInput": this.newAgentMessage
            };
            
            // Make API call
           const response = await getAISuggestions({
                requestBody: JSON.stringify(requestBody),
                namedCredential: this.namedCredential_AgentInput,
                recordID: this.recordId,
                operation: 'Agent Input',
                cardType:'',

            });
           if (response && response !== 'Callout failed:' && !response.startsWith('Callout failed:')) {
                const apiData = JSON.parse(response);
                this.processAPI_AgentInputResponse(apiData) ;
            } else {
                throw new Error('API call failed: ' + response);
            }
            
        } catch (error) {
            this.errorMessage = 'Failed to generate suggestions for AgentInput. Please try again.';
            this.showToast('Error', 'Failed to generate AI suggestionsfor Agent Input', 'error');
        } finally {
            this.isLoadingSuggestions = false;
            
        }
    
    }
    processAPI_AgentUpdateResponse(apiData,messageContentId,cardType){
    
      this.agent_updatesuggestions = apiData.updatedSuggestion.agentSuggestion || [];
      this.card_Type=cardType;
      if (this.agent_updatesuggestions.length > 0) {
       if(cardType=='message'){
        const message = this.aiMessagesData.proposedMessages.find(msg => msg.id === messageContentId);
        
        if (message) {
            message.showoverlay=false;    
         }
              this.aiMessagesData.proposedMessages.forEach(message => {
            if (messageContentId === message.id) {
              message.isNew = true;  // Mark as new for glow animation
              message.cardClass = this.getMessageCardClass(message);
              message.content = this.agent_updatesuggestions;
              this.saveMessageToDatabase(message);
            }
          });
       }
        if(cardType=='guidance'){
            const guidance = this.agentGuidanceData.guidanceItems.find(g => g.id === messageContentId);
        if (guidance) {
            guidance.showoverlay = false;
        }
              this.agentGuidanceData.guidanceItems.forEach(message => {
            if (messageContentId === message.id) {
              message.isNew = true;  // Mark as new for glow animation
              message.cardClass = this.getGuidanceCardClass(message);
              message.content = this.agent_updatesuggestions;
              this.saveGuidanceToDatabase(message);
            }
          });
        }    
        
    } else {
        console.warn('No updated suggestions received from the API.');
    }
    }
     processAPI_AgentInputResponse(apiData){
         const agent_suggestions = apiData.suggestion.agentSuggestion || [];
          const newAiMessagesData = {
                    replyAssistant: {
                        placeholder: "Type keywords, instructions or what you need (e.g. 'apologize for delay', 'explain warranty') to generate a reply...",
                        value: ''
                    },
                    proposedMessages: [
                        {
                            id: 'api_msg_' + Date.now(),
                            timestamp: new Date().toLocaleString(),
                            content: agent_suggestions || 'No suggestion available',
                            isPinned: false,
                            isNew: true,
                            isEditing: false,
                            references: '',
                            showoverlay:false,
                            isSent:false
                        }
                    ]
                }; 


         this.updateAiMessagesData(newAiMessagesData);
     }
  get formattedText(){
    return this.guidance?.content?.replace
  }
   
  
    handleKeyPress(event){  
        const inputValue = event.target.value;
        
         this.newAgentMessage = inputValue;
        if(inputValue!='' && this.sessionStatus=='Active' &&(this.ownerId==this.userId)){
            this.disableSend=false;
        }
        else{
            this.disableSend=true;
        }
       if (event.key === 'Enter') {
          
           if(this.newAgentMessage){
               this.sendMessage();
               
            const textArea = this.template.querySelector('[data-id="replyAssistant"]');
            if (textArea) {
                textArea.value = '';
            }

           }
       }
    }


  handleConversationStage(event){
        this.conversationStageValue=event.target.value;
  }
  handlePersonalityType(event){
        this.personalityTypeValue=event.target.value;
    if(this.personalityTypeValue!=this.resposnePersonlityType){
         //AI FEEDBACK
       this.isPersonalityChange=true;
        this.isAgentInput=false;
        this.isAgentUpdate=false;
        this.isMessageEdited=false;
        this.isGuidanceDeleted=false;
        this.isMessageDeleted=false;
       this.feature='Update Personality Type';
       this.createJsonFormat();
       this.create_Feedback();
        
    }

  }
 async processMessage() {
     this.isExpanded = true;
    try{ 
 
     if(this.messageToProcess){
     await getCaseDetails({ recId: this.recordId })
    .then(result => {
        this.caseSubject=result.caseSubject? result.caseSubject : '';
        this.caseSummary=result.caseSummary? result.caseSummary : '';
    })
    .catch(error => {
        console.error('Error fetching consumer region:', error);
    });
      this.generateSuggestions(this.messageToProcess);
     }
     } catch (error) {
        console.error('Error in processMessage:', error?.message || error);
    }

   }

  

connectedCallback() {
   this.loadSuggestions();
   this.subscribeToChatEventChannel();
   this.subscribeToEndMessageChannel();
    getStatus({ recId: this.recordId })
            .then(statusData => {
                if (statusData) {
                    this.status = statusData;
                }
            })
            .catch(error => {
                console.error('Error fetching status', error);
            });
    getOwnerId({ recId: this.recordId })
                    .then(ownerData => {
                        if (ownerData) {
                            // Support both new Map response and legacy string
                            if (typeof ownerData === 'string') {
                                this.ownerId = ownerData;
                                 if((this.ownerId != this.userId) || (this.status!='Active')){
                                     this.disableSend=true;
                                     this.disableButton=true;
                                  }
                            } else {
                                this.ownerId = ownerData.OwnerId || ownerData.ownerId || this.ownerId;
                                if((this.ownerId != this.userId) || (this.status!='Active')){
                                     this.disableSend=true;
                                     this.disableButton=true;
                                  }
                            }
                        }
                    })
                    .catch(error => {
                        console.error('Error fetching OwnerId', error);
                    });
   getUserInfoFromAccount({ recId: this.recordId })
    .then(result => {
       this.userInfo=result;
    })
    .catch(error => {
        console.error('Error fetching userinfo:', error);
    });
   getOwnerName({ recId: this.recordId })
    .then(result => {
       this.agentName=result;
    })
    .catch(error => {
        console.error('Error fetching consumer region:', error);
    });
  getConsumerRegion({ recId: this.recordId })
    .then(result => {
        this.kb_region=result.B2C_API_Language_Code__c;
    })
    .catch(error => {
        console.error('Error fetching consumer region:', error);
    });
   getMessageContext({ recId: this.recordId })
    .then(resultContext => {
        // resultContext may be a JSON string; normalize to object for mapping
        const raw = resultContext;
        let ctx = null;
        try {
            ctx = typeof raw === 'string' ? JSON.parse(raw) : raw;
        } catch (e) {
            console.error('Failed to parse messagingContext from server', e);
        }
        // Keep raw for persistence, but use parsed ctx for values
        this.messagingContext = raw;
        if (ctx) {
            console.log('Parsed messagingContext object:', ctx);
            if (ctx.personalityType && ctx.personalityType !== '') {
                this.personalityTypeValue = ctx.personalityType;
            }
            if (ctx.stage && ctx.stage !== '') {
                this.conversationStageValue = ctx.stage;
            }
            if (ctx.facts && ctx.facts !== '') {
                this.factsDetectedList =ctx.facts;
            }
            if (ctx.sessionContext && ctx.sessionContext !== '') {
                this.sessionContext = ctx.sessionContext;
            }
        }
        const newStagePersonalityData = this.createMockStagePersonalityData();
        this.updateStagePersonalityData(newStagePersonalityData);
            
        }).catch(error => {console.error('error in getMessageContext' + error);});
 getAgentLanguage({ recId: this.recordId })
   .then(result => {
    this.agentLocale= result;
    this.agentCode = this.agentLocale.split('-')[0];
                getErrorMetadata({ agentLanguage: this.agentCode,operation:'UC5'})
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
 getDefaultLanguage({ recId: this.recordId })
     .then(result => {
     this.userLocale = result.B2C_API_Language_Code__c;
     })
    .catch(error => {
     console.error('error in getDefaultLanguage' + error);
    });
        this.factsDetectedList='';
        this.sessionStatus = 'Connected - Listening for messages';
        
        // Add click event listener for debugging
        setTimeout(() => {
            const expandButton = this.template.querySelector('.toggle-button');
            if (expandButton) {
                expandButton.addEventListener('click', (event) => {
                });
            } else {
                console.error('Expand button not found');
            }
        }, 2000);
      
    }
  
    


    disconnectedCallback() {
        this.unsubscribeFromMessageChannel();
        
          
    }
    errorCallback(error, stack) {
        this.errorMessageCall =erroCallback_Message;
        this.showToast(this.errorMessageCall,'error');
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
            this.disableSend=true;
            this.disableButton=true;
        
        }
    }
    async subscribeToChatEventChannel() {
    await getMismatch({ recId: this.recordId })
     .then(result => {
     this.mismatch = result;
    })
    .catch(error => {
     console.error('error in mismatch' + error);
    });
      // Subscribe to dedicated UC5 channel
        if(this.mismatch==true){
            //To get Translated Data from UC1(TRANSLATION)
        if (!this.subscription) {
            this.subscription = subscribe(
                this.messageContext,
                UC5TriggerChannel,
                async (message) => {
                    try {
                       if (!message || message.recordId !== this.recordId) return;
                        const who = (message.name || '').toLowerCase();
                        if (who === 'user') {
                            this.messageToProcess = message.content;
                            this.processMessage();
                        }
                    } catch (e) {
                        console.warn('[UC5Suggestions] UC5 handling error', e);
                    }
                },
                { scope: APPLICATION_SCOPE }
            );
        }
    }
      else{ 
        //To get Original Data from (Conversation Listener)
         if (!this.subscriptionOriginal) {
           this.subscriptionOriginal = subscribe(
                this.messageContext,
                UC5OriginalTriggerChannel,
                async (message) => {
                    try {
                        if (!message || message.recordId !== this.recordId) return;
                        const who = (message.name || '').toLowerCase();
                        if (who === 'user') {
                             this.messageToProcess=message.content;
                             this.processMessage();
                        }
                    } catch (e) {
                        console.warn('[UC5Suggestions] UC5 handling error', e);
                    }
                },
                { scope: APPLICATION_SCOPE }
            );
        }
    }
        // Also subscribe to general ChatEvent channel of UC1 From Conversation listner
        if (!this.subscriptionChat) {
            this.subscriptionChat = subscribe(
                this.messageContext,
                AIChatListeners,
                async (message) => {
                    try {
                        if (!message || message.recordId !== this.recordId) return;
                        const who = (message.name || '').toLowerCase();
                        // Normalize names: guest/enduser -> user
                        const isUser = (who === 'guest' || who === 'enduser' || who === 'user');
                        if (isUser) {
                          //no action needed
                        } else if (who === 'agent') {
                            try {
                                const result = await getLastMessage({ recId: this.recordId });
                                this.lastAgentMessage = result ? result.split("{{").pop() : '';
                            } catch (error) {
                                console.error('Error fetching last agent message', error);
                            }
                            if (this.lastAgentMessage !== message.content) {
                                this.handleSendMessage(message);
                            }
                        }
                    } catch (e) {
                        console.warn('[UC5Suggestions] ChatEvent handling error', e);
                    }
                },
                { scope: APPLICATION_SCOPE }
            );
        }
    }
    
    unsubscribeFromMessageChannel() {
        if (this.subscription) {
            unsubscribe(this.subscription);
            this.subscription = null;
        }
        
        if (this.subscriptionChat) {
            unsubscribe(this.subscriptionChat);
            this.subscriptionChat = null;
        }
         if (this.subscriptionOriginal) {
            unsubscribe(this.subscriptionOriginal);
            this.subscriptionOriginal = null;
        }

         if (this.subscriptionEnd) {
            unsubscribe(this.subscriptionEnd);
            this.subscriptionEnd = null;
        }
    }
    
    // Handle incoming customer messages
 async  handleReceiveMessage(message) {
        try {
         if (message.recordId === this.recordId && message.content) {
            this.lastCustomerMessage = message.content;
            this.processMessage();
        } else {
            console.error('Message not for current session or no content');
        }
        } catch (e) {
            console.warn('handleReceiveMessage error', e);
        }
    }


    // Generate AI suggestions using real API
    async generateSuggestions(customerMessage) {
        this.isLoadingSuggestions = true;
        this.errorMessage = '';
        try {
            
          if (typeof customerMessage === 'string') {
                 customerMessage = JSON.parse(customerMessage);
            }
            const requestBody = {
                "dialogue": 
                   customerMessage,
                    "userInformation": {   
                        "userId": this.userInfo.userId,
                        "userEmail": this.userInfo.userEmail,
                        "userPhoneNumber": this.userInfo.userPhone
                    },
                "language":this.agentLocale,
                "kb_region":this.kb_region,
                "conversationStage": this.conversationStageValue ,
                "personalityType": this.personalityTypeValue,
                "facts":this.factsDetectedList,
                "sessionContext":this.sessionContext,
                "agentIdentifier": this.agentName,
                "caseSubject":this.caseSubject,
                "caseSummary":this.caseSummary  
            };
            const response =await getAISuggestions({
                requestBody: JSON.stringify(requestBody),
                namedCredential: this.namedCredential,
                recordID: this.recordId,
                operation: 'generate_suggestions',
                card_Type:''
            });
           if (response && response !== 'Callout failed:' && !response.startsWith('Callout failed:')) {
                const apiData = JSON.parse(response);
                await this.processAPIResponse(apiData, customerMessage);
            } else {
               throw new Error('API call failed: ' + response);
            }
            
        } catch (error) {
            this.errorMessage = 'Failed to generate suggestions. Please try again.';
            this.showToast('Error', 'Failed to generate AI suggestions', 'error');
            
        } finally {
            this.isLoadingSuggestions = false;
        }
    }
    
  async processAPIResponse(apiData, customerMessage) {
        try {
            if(this.kb_region==this.agentLocale){
                this.matchingLocale=true;
            }
                // Normalize suggestions: API may return an array or an object like { suggestions: [...] }
                const rawSuggestions = apiData?.suggestions;
                const suggestions = Array.isArray(rawSuggestions)
                    ? rawSuggestions
                    : (rawSuggestions && Array.isArray(rawSuggestions.suggestions) ? rawSuggestions.suggestions : []);
              
            const issueResponse=apiData.issues;
    if (issueResponse && issueResponse.length > 0) {
        this.errorDesc=[];
        this.showError=true;
        issueResponse.forEach((issue,idx) => {
          if(this.errorMap[issue.issueCode]){
          this.errorDesc.push({id:idx,text:this.errorMap[issue.issueCode]});
          }
        });
      }
      else{
        this.errorDesc=[];
        this.showError=false;
      }
            // Normalize guidance: prefer matching locale path, but fallback gracefully
            const actionSuggestion = apiData?.actionSuggestion || {};
            const origGuidance = actionSuggestion?.actionSuggestion;
            const transGuidance = actionSuggestion?.translatedActionSuggestion;
            const refs = actionSuggestion?.references || {};
            const origRef = refs?.matchedDescription;
            const transRef = refs?.translatedMatchedDescription;
            if (this.matchingLocale) {
                this.guidances = (origGuidance ?? '').toString();
                this.guidancesReference = origRef?? '';
            } else {
                this.guidances = (transGuidance ?? '').toString();
                this.guidancesReference = transRef ?? '';
            }
            // Ensure references are an array when absent or empty string
            if (!Array.isArray(this.guidancesReference)) {
                this.guidancesReference = this.guidancesReference ? this.guidancesReference : [];
            }
            if (suggestions.length > 0) {
                const suggestion = suggestions[0]; 
                this.resposnePersonlityType=apiData.personalityType.personalityType?.trim() ||  'AUTO_DETECTION';
                this.personalityTypeValue=apiData.personalityType.personalityType?.trim() ||  'AUTO_DETECTION';
                if(apiData.facts!='None' &&  apiData.facts!=''){
                     this.factsDetectedList=this.normalizeLines(apiData.facts);
                     // trigger glow animation ONLY for API response
                    setTimeout(() => {
                       const el = this.template.querySelector('.facts-section');
 
                       if (el) {
                             el.classList.remove('ai-new'); // reset animation
                             void el.offsetWidth;           // force browser reflow
                             el.classList.add('ai-new');    // start glow
                           }
                          }, 0);
                }
                if(apiData.sessionContext.sessionContext!='None' &&  apiData.sessionContext.sessionContext!=''){
                     
                     this.sessionContext=apiData.sessionContext.sessionContext;
                }
                this.conversationStageValue = apiData.conversationStage?.trim() || 'OPENING';
                await this.saveSessionContextToRecord(); 
                const newAiMessagesData = {
                    replyAssistant: {
                        placeholder: "Type keywords, instructions or what you need (e.g. 'apologize for delay', 'explain warranty') to generate a reply...",
                        value: ''
                    },
                    proposedMessages: [
                        {
                            id: 'api_msg_' + Date.now(),
                            timestamp: new Date().toLocaleString(),
                            content: suggestion.reply || 'No suggestion available',
                            isPinned: false,
                            isNew: true,
                            isEditing: false,
                            references: suggestion.references || [],
                            showoverlay:false,
                            isSent:false
                        }
                    ]
                };
                
               const newStagePersonalityData = this.createMockStagePersonalityData();
               this.updateStagePersonalityData(newStagePersonalityData);
                this.updateAiMessagesData(newAiMessagesData);
            
            } else {
                console.log('No suggestions returned from API');
            }
            const guidanceText = typeof this.guidances === 'string' ? this.guidances.trim() : '';
            if (guidanceText && guidanceText.length > 0) {
                const newAgentGuidanceData = {
                guidanceAssistant: {
                    placeholder: '',
                    value: ''
                },
              guidanceItems: [
                        {
                            id: 'api_guidance_' + Date.now(),
                            timestamp: new Date().toLocaleString(),
                            content: guidanceText,
                            isPinned: false,
                            isNew: true,
                            references: this.guidancesReference|| [],
                            showoverlay:false
                        }
                    ]

            };
               
                this.updateAgentGuidanceData(newAgentGuidanceData);
            }
            else{
                 console.log('No guidances returned from API');
            }
        } catch (error) {
            console.error('Error processing API response: ', error);
            throw error;
        }
    }

  // Persist a minimal session context JSON into MessagingSession.B2C_AI_Session_Context__c
    async saveSessionContextToRecord() {
        try {
            const payload = {
                facts: this.factsDetectedList || '',
                personalityType: this.personalityTypeValue || '',
                stage: this.conversationStageValue || '',
                sessionContext: this.sessionContext || ''
            };

            // Keep an object copy in-memory and a string for the record field
            this.messagingContext = JSON.stringify(payload);
           

            await updateRecord({
                fields: {
                    Id: this.recordId,
                    B2C_AI_Context_UC5__c: this.messagingContext
                }
            });
            console.log('Session context persisted to record:', this.messagingContext);
        } catch (e) {
            console.error('Failed to persist session context', e);
        }
    }

  
    // Update methods that preserve pinned items
    updateStagePersonalityData(newData) {
        // Stage + Personality data can be updated (not pinned)
        this.stagePersonalityData = newData;
    }
    
    
    // Helper to compute CSS class for message cards
    getMessageCardClass(message) {
        let classes = 'message-card';
        if (message && message.isPinned) {
            classes += ' message-pinned';
        }
        if (message && message.isNew) {
            classes += ' ai-new';
        }
        return classes;
    }

     // Helper to compute CSS class for message cards
    getGuidanceCardClass(guidance) {
        let classes = 'guidance-card';
        if (guidance && guidance.isNew) {
            classes += ' ai-new';
        }
        return classes;
    }


updateAiMessagesData(newData) {
    // Initialize if not exists
    if (!this.aiMessagesData.proposedMessages) {
        this.aiMessagesData.proposedMessages = [];
    }

    // Add new messages (avoid duplicates)
    newData.proposedMessages.forEach(newMessage => {
        
        const formattedContent = this.normalizeLines(newMessage.content);
         
// 2) Normalize references safely (object -> object)
 {
  const refs = Array.isArray(newMessage.references)
    ? newMessage.references
    : (newMessage.references ? [newMessage.references] : []);

  newMessage.references = refs.map(r => {
    // If r is already an object reference, normalize its string fields
    if (r && typeof r === 'object') {
      return {
        ...r,
        title: r.title ? this.normalizeLines(r.title) : r.title,
        translatedTitle: r.translatedTitle ? this.normalizeLines(r.translatedTitle) : r.translatedTitle,
        fragment: r.fragment ? this.normalizeLines(r.fragment) : r.fragment,
        translatedFragment: r.translatedFragment ? this.normalizeLines(r.translatedFragment) : r.translatedFragment,
      };
    }

    // Fallback: if r is a string, normalize it (keeps backward compatibility)
    return this.normalizeLines(String(r ?? ''));
  });
}
        const exists = this.aiMessagesData.proposedMessages.some(msg => msg.content === formattedContent);
        if (!exists) {
            newMessage.content = formattedContent;
            newMessage.isNew = true;  // Mark as new for glow animation
            newMessage.cardClass = this.getMessageCardClass(newMessage);  // Set initial class
            this.aiMessagesData.proposedMessages.unshift(newMessage); // Add to the beginning
            this.saveMessageToDatabase(newMessage);
        }
    });

    // Separate pinned and non-pinned messages
    const newMessages = this.aiMessagesData.proposedMessages.filter(msg =>
        newData.proposedMessages.some(nm => nm.content === msg.content)
    );
    const pinnedMessages = this.aiMessagesData.proposedMessages.filter(msg => msg.isPinned === true && !newMessages.includes(msg));
    const oldMessages = this.aiMessagesData.proposedMessages.filter(msg => !newMessages.includes(msg) && !pinnedMessages.includes(msg));

    // Merge: new → pinned → old
    this.aiMessagesData.proposedMessages = [...newMessages, ...pinnedMessages, ...oldMessages];

    // Keep only last 10 messages
    if (this.aiMessagesData.proposedMessages.length > 10) {
        this.aiMessagesData.proposedMessages = this.aiMessagesData.proposedMessages.slice(0, 10);
    }

    // Update card classes for all messages
    this.aiMessagesData.proposedMessages.forEach(msg => {
        msg.cardClass = this.getMessageCardClass(msg);
    });

    // Remove isNew flag after animation completes (1.6s)
    this.aiMessagesData.proposedMessages.forEach(msg => {
        if (msg.isNew) {
            setTimeout(() => {
                msg.isNew = false;
                msg.cardClass = this.getMessageCardClass(msg);
                // Trigger reactivity update
                this.aiMessagesData = {...this.aiMessagesData};
            }, 1600);
        }
    });

    // Update reply assistant
    this.aiMessagesData.replyAssistant = newData.replyAssistant;
    
    // Force reactivity on data objects
    this.aiMessagesData = {...this.aiMessagesData};
}

 /**
 * Markdown -> HTML (subset per your requirement)
 * Safe-by-default: escapes HTML first, then adds allowed tags.
 * Intended to render using <lightning-formatted-rich-text value={html}>
 * which sanitizes unsupported tags/attributes. [1](https://github.com/StartPolymer/s-markdown)
 */
normalizeLines(md) {
    if (typeof md !== 'string') return '';

    // 0) Normalize line endings + trim trailing whitespace
    md = md.replace(/\r\n?/g, '\n').replace(/[ \t]+$/gm, '');

    // 1) Fenced code blocks ```...```  (protect BEFORE escaping)
    const codeBlocks = [];
    md = md.replace(/```([\s\S]*?)```/g, (_, code) => {
        const idx = codeBlocks.length;
        // Escape inside code
        codeBlocks.push(`<pre><code>${this.escapeHtml(code)}</code></pre>`);
        return `@@CODEBLOCK_${idx}@@`;
    });

    // 2) Inline code `code` (protect BEFORE escaping)
    const inlineCodes = [];
    md = md.replace(/`([^`]+)`/g, (_, code) => {
        const idx = inlineCodes.length;
        inlineCodes.push(`<code>${this.escapeHtml(code)}</code>`);
        return `@@INLINE_${idx}@@`;
    });

    // 3) Escape raw HTML to prevent injection
    md = this.escapeHtml(md);

    // 4) Horizontal rule --- (line alone)
    md = md.replace(/^---$/gm, '<hr>');

    // 5) Headings (#..######)
    md = md.replace(/^(#{1,6})\s+(.+)$/gm, (_, hashes, text) => {
        const level = hashes.length;
        return `<h${level}>${text}</h${level}>`;
    });

   
    // 7) Markdown links: [text](url)
    md = md.replace(/\[([^\]]+)\]\((\S+?)(?:\s+[^)]*)?\)/g, (_, text, url) => {
        const safe = this.safeUrl(url);
        if (!safe) return text;
        return `<a href="${safe}" target="_blank" rel="noopener noreferrer">${text}</a>`;
    });

    // 8) Tables (simple markdown table)
    md = md.replace(/((?:\|.*\|\n)+)/g, (table) => this.renderTable(table));

    // 9) Ordered lists (1. item)
    md = md.replace(/(?:^|\n)(\d+\.\s.+(?:\n\d+\.\s.+)*)/g, (m, block) => {
        const items = block.split('\n')
            .map(l => l.replace(/^\d+\.\s+/, '').trim())
            .filter(Boolean)
            .map(v => `<li>${v}</li>`)
            .join('');
        return `\n<ol>${items}</ol>`;
    });

    // 10) Unordered lists (- item)
    md = md.replace(/(?:^|\n)(-\s.+(?:\n-\s.+)*)/g, (m, block) => {
        const items = block.split('\n')
            .map(l => l.replace(/^-\s+/, '').trim())
            .filter(Boolean)
            .map(v => `<li>${v}</li>`)
            .join('');
        return `\n<ul>${items}</ul>`;
    });

    // 11) Bold + italic + strike
    md = md.replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>');
    md = md.replace(/(^|[^*])\*(?!\s)(.+?)(?<!\s)\*(?!\*)/g, '$1<em>$2</em>');
    md = md.replace(/~~(.+?)~~/g, '<s>$1</s>');

   

    // 13) Bare URLs -> <a> (avoid URLs already used in src/href)
    md = md.replace(
        /(^|[\s(])(https?:\/\/[^\s<>"']+)/g,
        (full, prefix, url) => {
            const safe = this.safeUrl(url);
            if (!safe) return full;
            // If already part of an HTML attribute, skip.
            if (prefix.endsWith('"') || prefix.endsWith("'") || prefix.endsWith('=')) return full;
            return `${prefix}<a href="${safe}" target="_blank" rel="noopener noreferrer">${safe}</a>`;
        }
    );

    // 14) Restore inline + fenced code blocks
    md = md.replace(/@@INLINE_(\d+)@@/g, (_, i) => inlineCodes[Number(i)]);
    md = md.replace(/@@CODEBLOCK_(\d+)@@/g, (_, i) => codeBlocks[Number(i)]);

    // 15) Light paragraph handling: convert only blank lines (2+) into <br/><br/>, preserve single newlines
    md = md.replace(/\n{2,}/g, '<br/><br/>');

    return md.trim();
}



/* ---------- helpers ---------- */
escapeHtml(str) {
    // Correct escaping (prevents double-encoding)
    return String(str)
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;');
 
}


// allow only http/https; strip common trailing punctuation
safeUrl(url) {
    if (!url) return '';
    const cleaned = String(url).replace(/[)\],.]+$/g, '');
    return /^https?:\/\/\S+$/i.test(cleaned) ? cleaned : '';
}

renderTable(tableText) {
    const lines = tableText.trim().split('\n').filter(Boolean);

    // Ignore separator row like |---|---|
    const rows = lines
        .filter((l, idx) => !(idx === 1 && /^\|?\s*:?-+:?\s*(\|\s*:?-+:?\s*)+\|?$/.test(l)))
        .map(l => l.trim());

    if (rows.length < 2) return tableText;

    const parsed = rows.map(r =>
        r.split('|')
            .map(c => c.trim())
            .filter((c, i, arr) => !(i === 0 && c === '') && !(i === arr.length - 1 && c === ''))
    );

    const headerCells = parsed[0].map(c => `<th>${c}</th>`).join('');
    const bodyRows = parsed
        .slice(1)
        .map(cols => `<tr>${cols.map(c => `<td>${c}</td>`).join('')}</tr>`)
        .join('');

    return `<table><thead><tr>${headerCells}</tr></thead><tbody>${bodyRows}</tbody></table>`;
}
    updateAgentGuidanceData(newData) {
        // Initialize if not exists
        if (!this.agentGuidanceData.guidanceItems) {
            this.agentGuidanceData.guidanceItems = [];
        }
        // Helper to normalize text into display-friendly HTML
       /*  const normalizeNewlines = (s) =>
            (s ?? '')
            //    .replace(/\*\*(.+?)\*\*///g, '<strong>$1</strong>')// convert **bold** to <strong>bold</strong>
            //    .replace(/\\n/g, '\n')   // turn escaped \n into real newline
            //    .replace(/\r\n/g, '\n')  // normalize CRLF
            //    .replace(/\n/g, '<br>'); // convert newline to HTML break

           newData.guidanceItems.forEach(newGuidance => {
           const formattedContent = this.normalizeLines(newGuidance.content);
           // Ensure references is always an array of strings and normalize each element
           {
               const refs = Array.isArray(newGuidance.references)
                   ? newGuidance.references
                   : (newGuidance.references ? [newGuidance.references] : []);
               newGuidance.references = refs.map(r => this.normalizeLines(r));
           }
            const existingGuidance = this.agentGuidanceData.guidanceItems.find(g => g.content === formattedContent);
            if (!existingGuidance) {
                newGuidance.content = formattedContent;
                 newGuidance.isNew = true;  // Mark as new for glow animation
                newGuidance.cardClass = this.getGuidanceCardClass(newGuidance);  
                this.agentGuidanceData.guidanceItems.unshift(newGuidance);
                this.saveGuidanceToDatabase(newGuidance);
            }
        });
        // Separate pinned and non-pinned messages
    const newMessages = this.agentGuidanceData.guidanceItems.filter(msg =>
        newData.guidanceItems.some(nm => nm.content === msg.content)
    );
    const pinnedMessages = this.agentGuidanceData.guidanceItems.filter(msg => msg.isPinned === true && !newMessages.includes(msg));
    const oldMessages = this.agentGuidanceData.guidanceItems.filter(msg => !newMessages.includes(msg) && !pinnedMessages.includes(msg));

    // Merge: new → pinned → old
    this.agentGuidanceData.guidanceItems = [...newMessages, ...pinnedMessages, ...oldMessages];

    // Keep only last 10 messages
    if (this.agentGuidanceData.guidanceItems.length > 10) {
        this.agentGuidanceData.guidanceItems = this.agentGuidanceData.guidanceItems.slice(0, 10);
    }


     // Update card classes for all messages
    this.agentGuidanceData.guidanceItems.forEach(msg => {
        msg.cardClass = this.getGuidanceCardClass(msg);
    });

    // Remove isNew flag after animation completes (1.6s)
    this.agentGuidanceData.guidanceItems.forEach(msg => {
        if (msg.isNew) {
            setTimeout(() => {
                msg.isNew = false;
                msg.cardClass = this.getGuidanceCardClass(msg);
                // Trigger reactivity update
                this.agentGuidanceData = {...this.agentGuidanceData};
            }, 1600);
        }
    });
        // Update guidance assistant
         this.agentGuidanceData.guidanceAssistant = newData.guidanceAssistant;
    }
    
    // Create mock Stage + Personality data to match wireframe
    createMockStagePersonalityData() {

        return {
            conversationStage: this.conversationStageValue,
            personalityType:this.personalityTypeValue,
            factsDetected:this.factsDetectedList
        };
    }
    
    
    // Utility method to show toast messages
    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(event);
    }
 
     toggleExpandGuide(){
          this.isExpandedGuide = !this.isExpandedGuide;
          this.isExpanded=true;
    }
    
    toggleExpandStage(){
          this.isExpandedStage = !this.isExpandedStage;
          this.isExpanded=true;
    }
     toggleExpandMessage(){
          this.isExpandedMessage = !this.isExpandedMessage;
          this.isExpanded=true;
    }
    toggleExpanded() {
        this.isExpanded = !this.isExpanded;
        if (this.isExpanded) {
            this.aiMessagesData = {...this.aiMessagesData};
            this.agentGuidanceData = {...this.agentGuidanceData};
            //Forced reactivity on data objects
        }
    }
    async loadSuggestions() {

        if (!this.recordId) {
            return;
        }

        try {
            const allData = await loadSuggestions({
                messagingSessionId: this.recordId
            });
            
            if (allData && allData.length > 0) {
                // Separate messages and guidance
                const dataMessages = allData.filter(item => item.Suggestion_Type__c === 'Message');
                const dataGuidances = allData.filter(item => item.Suggestion_Type__c === 'Guidance');
                
                // Initialize data structures if they don't exist
                if (!this.aiMessagesData) {
                    this.aiMessagesData = {};
                }
                if (!this.agentGuidanceData) {
                    this.agentGuidanceData = {};
                }
                
                // Add pinned messages to the main messages array
                dataMessages.forEach((item, index) => {
                    const dataMessage = {
                        id: item.Suggestion_Id__c,
                        content: item.Suggestion_Content__c,
                        timestamp: item.Additional_Data__c ? JSON.parse(item.Additional_Data__c).timestamp : new Date().toLocaleString(),
                        isPinned: item.Additional_Data__c ? JSON.parse(item.Additional_Data__c).isPinned : false,
                        isNew: false,
                        isEditing: false,
                        isSent: item.Additional_Data__c ? JSON.parse(item.Additional_Data__c).isSent: false
                    };
                    
                    // Add to AI messages data if it doesn't exist
                    if (!this.aiMessagesData.proposedMessages) {
                        this.aiMessagesData.proposedMessages = [];
                    }
                    
                    // Check if message already exists (avoid duplicates)
                    const existingMessage = this.aiMessagesData.proposedMessages.find(msg => msg.id === item.Suggestion_Id__c);
                    if (!existingMessage) {
                        this.aiMessagesData.proposedMessages.push(dataMessage);
                    }
                });
                
                // Add pinned guidance to the main guidance array
                dataGuidances.forEach((item, index) => {
                    const dataGuidance = {
                        id: item.Suggestion_Id__c,
                        content: item.Suggestion_Content__c,
                        timestamp: item.Additional_Data__c ? JSON.parse(item.Additional_Data__c).timestamp : new Date().toLocaleString(),
                        isPinned:  item.Additional_Data__c ? JSON.parse(item.Additional_Data__c).isPinned : false,
                        isNew: false,
                     };
                    
                    // Add to agent guidance data if it doesn't exist
                    if (!this.agentGuidanceData.guidanceItems) {
                        this.agentGuidanceData.guidanceItems = [];
                    }
                    
                    // Check if guidance already exists (avoid duplicates)
                    const existingGuidance = this.agentGuidanceData.guidanceItems.find(g => g.id === item.Suggestion_Id__c);
                    if (!existingGuidance) {
                        this.agentGuidanceData.guidanceItems.push(dataGuidance);
                    }
                });
                
           
                
                const filteredMessages = this.aiMessagesData.proposedMessages.filter(msg => !msg.isSent);
                     this.aiMessagesData = {
                             ...this.aiMessagesData,
                          proposedMessages: [...filteredMessages]
                     };
                   
                this.agentGuidanceData = {...this.agentGuidanceData};
                
            } else {
                console.error('No pinned suggestions found in database');
            }
        } catch (error) {
            console.error('Error loading pinned suggestions:', error);
        }
    }
   
 handleOptionClick(event) {
    //uc5 endpoint 3
        const option = event.currentTarget.dataset.option;
        // this.option_Type=option;
         const messageContent = event.currentTarget.dataset.messageContent;
         const messageContentId = event.currentTarget.dataset.cardId;
         const cardType = event.currentTarget.dataset.cardType;
         this.generateUpdateSuggestion(option,messageContent,messageContentId,cardType);
          this.showOverlay = false;
    }

  async  generateUpdateSuggestion(optionName,messageContent,messageContentId,cardType) {
         this.agentUpdateInput=messageContent;
          try {
          this.isLoadingSuggestions=true;
          const requestBody = {
               "suggestion":messageContent ,
               "userLocale": this.userLocale,
               "agentLocale": this.agentLocale,
               "updateType": optionName
            };
          
            const response = await getAISuggestions({
                requestBody: JSON.stringify(requestBody),
                namedCredential: this.namedCredential_updateSuggestion,
                recordID: this.recordId,
                operation: 'Agent Update',
                cardType:cardType
            });
           
           if (response && response !== 'Callout failed:' && !response.startsWith('Callout failed:')) {
               const apiData = JSON.parse(response);
               this.processAPI_AgentUpdateResponse(apiData,messageContentId,cardType);
            } else {
              throw new Error('API call failed: ' + response);
            }
            
        } catch (error) {
            this.errorMessage = 'Failed to generate suggestions for Agent Update. Please try again.';
            this.showToast('Error', 'Failed to generate AI suggestionsfor Agent Update', 'error');
        } finally {
            this.isLoadingSuggestions = false;
        }
    }
 
    handleShowReferencesAgent(event){
         const guidanceId = event.target.dataset.guidanceId;
        const guidance = this.agentGuidanceData.guidanceItems.find(g => g.id === guidanceId);
        if (guidance) {
            guidance.showoverlay = true;
        }

    }
    handleShowReferences(event){
       const messageId = event.target.dataset.messageId;
        const message = this.aiMessagesData.proposedMessages.find(msg => msg.id === messageId);
        if (message) {
            message.showoverlay=true;
    }
}
   
   handleClose(event){
        const messageId = event.target.dataset.messageId;
        const message = this.aiMessagesData.proposedMessages.find(msg => msg.id === messageId);
        if (message) {
            message.showoverlay=false;    
    }
   } 
   handleCloseAgent(event){
        const guidanceId = event.target.dataset.guidanceId;
        const guidance = this.agentGuidanceData.guidanceItems.find(g => g.id === guidanceId);
        if (guidance) {
            guidance.showoverlay = false;
        }
   }
  handleWhyThisSuggestion(event) {
        
    const cardId = event.currentTarget.dataset.messageId;
    const cardType = event.currentTarget.dataset.cardType;
    this.card_Name=cardType;
    this.card_Id=cardId;
        
        let card = null;
        let cardTitle = '';
        
        if (cardType === 'message') {
            card = this.aiMessagesData.proposedMessages?.find(msg => msg.id === cardId);
            cardTitle = 'Why this Suggestions?';
        }
         if (cardType === 'guidance') {
            card = this.agentGuidanceData.guidanceItems?.find(g => g.id === cardId);
            cardTitle = 'Why this Suggestions?';
        }

        
        if (card && Array.isArray(card.references) && card.references.length > 0) {
            //
            if(cardType=='guidance'){
                this.showcard=true;
                if(card.references!=''){
                  this.showreferences=true;
                }
                this.referenceData=card.references;
                this.showReferencesModal = true;
            }
            else{
            this.showcard=false;
            this.currentReferences = card.references.map(ref => {
            return {
              ...ref,
              relevance: ref.relevance ? ref.relevance.toFixed(3) : null
              };
            });

            this.currentCardTitle = cardTitle;
            this.showReferencesModal = true;
            }
           
        } else {
         
            this.showToast('Info', 'No references available for this item', 'info');
        }

    }
    
    handleCloseReferencesModal(event) {
      
        this.showReferencesModal = false;
        this.currentReferences = [];
        this.currentCardTitle = '';
        if (this.card_Name=='guidance'){
           const guidance = this.agentGuidanceData.guidanceItems.find(g => g.id === this.card_Id);
        if (guidance) {
            guidance.showoverlay = false;
        }
        }
        if(this.card_Name=='message'){
        const message = this.aiMessagesData.proposedMessages.find(msg => msg.id === this.card_Id);
        if (message) {
            message.showoverlay=false;    
         }
        }

       
    }
    
    // Button functionality methods
    handlePinMessage(event) {
        const messageId = event.target.dataset.messageId;
        const message = this.aiMessagesData.proposedMessages.find(msg => msg.id === messageId);
        if (message) {
            message.isPinned = true;
            message.cardClass = this.getMessageCardClass(message);
            this.saveMessageToDatabase(message);
            this.showToast('Success', 'Message pinned successfully', 'success');
        } else {
            this.showToast('Error', 'Message not found', 'error');
        }
    }
    
    handleUnpinMessage(event) {
        const messageId = event.target.dataset.messageId;
        const message = this.aiMessagesData.proposedMessages.find(msg => msg.id === messageId);
        if (message) {
            message.isPinned = false;
            message.cardClass = this.getMessageCardClass(message);
            this.saveMessageToDatabase(message);
           // this.deletePinnedMessageFromDatabase(messageId);
            this.showToast('Success', 'Message unpinned successfully', 'success');
                } else {
            this.showToast('Error', 'Message not found', 'error');
        }
    }
    
    handleDeleteMessage(event) {
        const messageId = event.target.dataset.messageId;
        const deletedMessage = this.aiMessagesData.proposedMessages.find(msg => msg.id === messageId);
        if (deletedMessage) {
             this.deletedSuggestion=deletedMessage.content;
        } 
        this.deleteMessageFromDatabase(messageId);
        this.aiMessagesData.proposedMessages = this.aiMessagesData.proposedMessages.filter(msg => msg.id !== messageId);
        this.showToast('Success', 'Message deleted successfully', 'success');
         //AI FEEDBACK
        this.feature='Delete Suggestion';
        this.isPersonalityChange=false;
        this.isAgentInput=false;
        this.isAgentUpdate=false;
        this.isMessageEdited=false;
        this.isGuidanceDeleted=false;
        this.isMessageDeleted=true;
        this.createJsonFormat();
        this.create_Feedback();
    
    }
    
    handleEditMessage(event) {
        const messageId = event.target.dataset.messageId;
        const message = this.aiMessagesData.proposedMessages.find(msg => msg.id === messageId);
        if (message) {
            message.isEditing = true;
        }
    }
    
    handleCancelEditMessage(event) {
        const messageId = event.target.dataset.messageId;
        const message = this.aiMessagesData.proposedMessages.find(msg => msg.id === messageId);
        if (message) {
            message.isEditing = false;
        }
    }
    
    handleEditGuidance(event) {
        const guidanceId = event.target.dataset.guidanceId;
        this.editingGuidanceId = guidanceId;
    }
    
    handleCancelEditGuidance(event) {
        this.editingGuidanceId = null;
    }
   
    
    handleSendMessage(event) {
        const messageId = event.target.dataset.messageId;
        const message = this.aiMessagesData.proposedMessages.find(msg => msg.id === messageId); if (message) {
            let messageToSend = message.content;
            this.existingSuggestion=message.content;
            message.isSent=true;

            if (message.isEditing) {
                const textarea = this.template.querySelector(`lightning-textarea[data-message-id="${messageId}"]`);
                if (textarea) {
                    messageToSend = textarea.value;
                    message.content = messageToSend;
                    message.isEditing = false;
                     //AI FEEDBACK
                    this.feature='Edit Suggestion';
                    this.isMessageEdited=true;
                    this.isPersonalityChange=false;
                    this.isAgentInput=false;
                    this.isAgentUpdate=false;
                    this.isGuidanceDeleted=false;
                    this.isMessageDeleted=false;
                    this.editedSuggestion=messageToSend;
                    this.createJsonFormat();
                    this.create_Feedback();
                }
            }

            try {
                if (this.refs.lwcToolKitApi) {
                      
                    if(this.systemMessage){
                         publish(this.messageContext, publishToUC1, {
                            content: messageToSend,
                            recordId: this.recordId
                        });
                    }
                    else{
                    this.refs.lwcToolKitApi.sendTextMessage(this.recordId, { text: messageToSend });
                    this.showToast('Success', 'Message sent to customer', 'success');
               } 
              
            } else {
                    this.showToast('Error', 'Unable to send message - API not available', 'error');
                    return;
                }
            } catch (error) {
                this.showToast('Error', 'Failed to send message', 'error');
                return;
            }
            this.saveMessageToDatabase(message);
            this.aiMessagesData.proposedMessages = this.aiMessagesData.proposedMessages.filter(msg => msg.id !== messageId);
            this.saveMessageToDatabase(message);
        }
    }
    
    handlePinGuidance(event) {
        const guidanceId = event.target.dataset.guidanceId;
        const guidance = this.agentGuidanceData.guidanceItems.find(g => g.id === guidanceId);
        if (guidance) {
            guidance.isPinned = true;
            guidance.cardClass = this.getGuidanceCardClass(guidance);
            this.saveGuidanceToDatabase(guidance);
            this.showToast('Success', 'Guidance pinned successfully', 'success');
        }
    }
    
    handleUnpinGuidance(event) {
        const guidanceId = event.target.dataset.guidanceId;
        const guidance = this.agentGuidanceData.guidanceItems.find(g => g.id === guidanceId);
        if (guidance) {
            guidance.isPinned = false;
            guidance.cardClass = this.getGuidanceCardClass(guidance);
            this.saveGuidanceToDatabase(guidance);
            this.showToast('Success', 'Guidance unpinned successfully', 'success');
        }
    }
    
    handleDeleteGuidance(event) {
        const guidanceId = event.target.dataset.guidanceId;
        const deletedGuidance = this.agentGuidanceData.guidanceItems.find(msg => msg.id === guidanceId);
        if (deletedGuidance) {
             this.deletedGuidance=deletedGuidance.content;
        } 
         //AI FEEDBACK
        this.feature='Delete Guidance';
        this.isGuidanceDeleted=true;
        this.isPersonalityChange=false;
        this.isAgentInput=false;
        this.isAgentUpdate=false;
        this.isMessageDeleted=false;
        this.isMessageEdited=false;
        this.createJsonFormat();
        this.create_Feedback();
        this.deleteGuidanceFromDatabase(guidanceId);
        this.agentGuidanceData.guidanceItems = this.agentGuidanceData.guidanceItems.filter(g => g.id !== guidanceId);
        this.showToast('Success', 'Guidance deleted successfully', 'success');
      
    }
    
    
    // Database operations for pinned items
    async saveMessageToDatabase(message) {
        try {
            const result = await saveSuggestion({
                suggestionId: message.id,
                suggestionType: 'Message',
                content: message.content,
                messagingSessionId: this.recordId,
                additionalData: JSON.stringify({
                    timestamp: message.timestamp,
                    isPinned: message.isPinned,
                    isSent:   message.isSent
                })
            });
        } catch (error) {
          this.showToast('Error', 'Failed to save message', 'error');
        }
    }
    
    async saveGuidanceToDatabase(guidance) {
        try {
            const result = await saveSuggestion({
                suggestionId: guidance.id,
                suggestionType: 'Guidance',
                content: guidance.content,
               // relevancyScore: guidance.relevancyScore,
                messagingSessionId: this.recordId,
                additionalData: JSON.stringify({
                    timestamp: guidance.timestamp,
                    isPinned: guidance.isPinned,
                   
                })
            });
        } catch (error) {
            this.showToast('Error', 'Failed to save pinned guidance', 'error');
        }
    }
    
    async deleteMessageFromDatabase(messageId) {
        try {
            const result = await deleteSuggestion({
                suggestionId: messageId,
                messagingSessionId: this.recordId
            });
           
        } catch (error) {
            this.showToast('Error', 'Failed to delete  message', 'error');
        }
    }
    
    async deleteGuidanceFromDatabase(guidanceId) {
        try {
            const result = await deleteSuggestion({
                suggestionId: guidanceId,
                messagingSessionId: this.recordId
            });
          
        } catch (error) {
           this.showToast('Error', 'Failed to delete pinned guidance', 'error');
        }
    }

    // Computed properties for UI
    get hasAnyData() {
        try {
            const hasStageData = this.stagePersonalityData && Object.keys(this.stagePersonalityData).length > 0;
            const hasMessageData = this.aiMessagesData && this.aiMessagesData.proposedMessages && Array.isArray(this.aiMessagesData.proposedMessages) && this.aiMessagesData.proposedMessages.length > 0;
            const hasGuidanceData = this.agentGuidanceData && this.agentGuidanceData.guidanceItems && Array.isArray(this.agentGuidanceData.guidanceItems) && this.agentGuidanceData.guidanceItems.length > 0;
            return hasStageData || hasMessageData || hasGuidanceData;
        } catch (error) {
            return false;
        }
    }
    
    get hasStagePersonalityData() {
        return this.stagePersonalityData && Object.keys(this.stagePersonalityData).length > 0;
    }
    
    get hasAiMessagesData() {
       const value= this.aiMessagesData && this.aiMessagesData.proposedMessages && this.aiMessagesData.proposedMessages.length > 0;
        return this.aiMessagesData && this.aiMessagesData.proposedMessages && this.aiMessagesData.proposedMessages.length > 0;
    }
    
    get hasAgentGuidanceData() {
        return this.agentGuidanceData && this.agentGuidanceData.guidanceItems && this.agentGuidanceData.guidanceItems.length > 0;
    }
    
    
    get toggleButtonIcon() {
        return this.isExpanded ? 'utility:chevronup' : 'utility:chevrondown';
    }
     
    get toggleButtonIconStage(){
        return this.isExpandedStage ? 'utility:chevronup' : 'utility:chevrondown';
    }
    get toggleButtonIconMessage(){
        return this.isExpandedMessage ? 'utility:chevronup' : 'utility:chevrondown';
    }

    get toggleButtonIconGuide(){
        return this.isExpandedGuide ? 'utility:chevronup' : 'utility:chevrondown';
    }
    get toggleButtonTitle() {
        return this.isExpanded ? 'Collapse' : 'Expand';
    }
    
    get replyAssistantPlaceholder() {
        return this.aiMessagesData && this.aiMessagesData.replyAssistant && this.aiMessagesData.replyAssistant.placeholder ? this.aiMessagesData.replyAssistant.placeholder : '';
    }
    
    // Personality type options
    get personalityTypeOptions() {
        return [
            { label: 'Dominant - concise tone-of-voice', value: 'DOMINANCE' },
            { label: 'Influence - friendly tone-of-voice', value: 'INFLUENCE' },
            { label: 'Steadiness - empathatic tone-of-voice', value: 'STEADINESS' },
            { label: 'Conscientiousness - formal tone-of-voice', value: 'CONSCIENTIOUSNESS'},
           
        ];
    }
     get conversationStageOptions() {
        return [
            
            { label: 'OPENING', value: 'OPENING' },
            { label: 'PROBLEM SOLVING', value: 'PROBLEM_SOLVING' },
            { label: 'VALIDATION', value: 'VALIDATION' },
            { label: 'TRIAGE', value: 'TRIAGE'},
            { label: 'CONCLUSION', value: 'CONCLUSION' },
            { label: 'CLOSING', value: 'CLOSING' },
        ];
    }
     //AI FEEDBACK
create_Feedback(){
        create_AI_Feedback({recId:this.recordId,component:this.component,feature:this.feature,attribute1:this.attribute1,attribute2:this.attribute2,additional:'' })
       .then(result => {
                        if(result=='success'){
                            console.log('Feedback created uc5');
                        }
                        else{
                            console.log('Feedback not created uc5');
                        }
                    })
        .catch(error => {
                        console.error('error in inserting AI_Feedback uc5' + JSON.stringify(error));
                    });
}
 createJsonFormat(){
  let jsonData = [];


if (this.isPersonalityChange) {
  jsonData.push({
    field: "Personality Type",
    oldValue: this.resposnePersonlityType,
    newValue: this.personalityTypeValue,
    isChanged:true
  });
}

if(this.isMessageDeleted){
 jsonData.push({
    field: "Delete Suggestion",
    oldValue: this.deletedSuggestion,
    newValue: "",
    isChanged:true
  });
}


if(this.isMessageEdited){
 jsonData.push({
    field: "Edit Suggestion",
    oldValue: this.existingSuggestion,
    newValue: this.editedSuggestion,
    isChanged:true
  });
}

if(this.isGuidanceDeleted){
 jsonData.push({
    field: "Delete Guidance",
    oldValue: this.deletedGuidance,
    newValue: "",
    isChanged:true
  });
}

if(jsonData.length>0){
  this.attribute1=JSON.stringify(jsonData);
}
else{
  this.attribute1='';
}
this.attribute2='';

}
}