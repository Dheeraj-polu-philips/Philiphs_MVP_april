import { LightningElement,api,wire} from 'lwc';
import {IsConsoleNavigation,refreshTab,getFocusedTabInfo} from 'lightning/platformWorkspaceApi'
import updateCaseSummary from '@salesforce/apex/B2C_AI_CaseSummarization.updateCaseSummary';
import getCaseId from '@salesforce/apex/B2C_AI_CaseSummarization.getCaseId';
import calloutmethod from '@salesforce/apex/B2C_AICaseSummarization.processMessagingSessionAI';
import getCaseDetails from '@salesforce/apex/B2C_AI_CaseSummarization.getCaseDetails';
import getdialogue from '@salesforce/apex/B2C_AI_CaseSummarization.getdialogue';
import getErrorMetadata from '@salesforce/apex/B2C_AI_TranslationLanguage.getErrorMetadata';
import create_AI_Feedback  from '@salesforce/apex/B2C_AI_TranslationLanguage.create_AI_Feedback';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import { updateRecord,getRecord} from 'lightning/uiRecordApi';
import CASE_OBJECT from '@salesforce/schema/Case';
import DOMAIN_FIELD from '@salesforce/schema/Case.Case_Domain__c';
import ISSUE_FIELD from '@salesforce/schema/Case.B2C_Case_Issue__c';
import ACTION_FIELD from '@salesforce/schema/Case.Case_Action_Resolution__c';
import REASON_FIELD from '@salesforce/schema/Case.Case_Reason__c';
import PRODUCTCATEGORY_FIELD from '@salesforce/schema/Case.B2C_Product_Category__c';
import PRODUCTREASON_FIELD from '@salesforce/schema/Case.B2C_Product_Case_Reason__c';
import TYPE_FIELD from '@salesforce/schema/Case.Case_Type__c';
import languageTranslate from '@salesforce/apex/B2C_AI_TranslationLanguage.languageTranslate';
import getAgentLanguage from '@salesforce/apex/B2C_AI_TranslationLanguage.getAgentLanguage';
import summary_Message_FIELD from '@salesforce/schema/Case.B2C_Case_Summary_English__c';
import erroCallback_Message from '@salesforce/label/c.B2C_AI_ErrorCallback';
import B2C_Case_Update_Success from '@salesforce/label/c.B2C_Case_Update_Success';
import B2C_Conversation_Text from '@salesforce/label/c.B2C_Conversation_Text';
import B2C_No_Case from '@salesforce/label/c.B2C_No_Case';
import requestButton from '@salesforce/label/c.B2C_RequestButton';
import updateButton from '@salesforce/label/c.B2C_UpdateButton';
import B2C_Error_UC3 from '@salesforce/label/c.B2C_Error_UC3';
import B2C_Case_Update_Error from '@salesforce/label/c.B2C_Case_Update_Error';
import operationsField from '@salesforce/schema/MessagingSession.B2C_AI_Operations__c';

import {
    subscribe,
    unsubscribe,
    APPLICATION_SCOPE,
    MessageContext
} from 'lightning/messageService';
const FIELDS = [
    'MessagingSession.B2C_AI_Operations__c'
];
import ConversationEndedChannel from '@salesforce/messageChannel/lightning__conversationEnded';

export default class b2c_AI_CaseRequestSummary extends LightningElement{
  @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
  record;
  @wire (IsConsoleNavigation)
  isConsoleApp;
  @wire(MessageContext) messageContext;
  requestLabel=requestButton;
  updateLabel=updateButton;
  agentLocalePrevious;
  getRequest;
  agentChatConfig;
  namedCredential = 'Chat_Translation';
  isLoading=false;
  showDetails=false;
  @api recordId;
  DisableSave=false;
  caseSummary = '';
  caseSummaryEnglish='';
  caseDomain = '';
  caseType = '';
  productCategory = '';
  productReason = '';
  caseIssue = '';
  caseReason = '';
  caseAction = '';
  msgError='';
  caseRecId='';
  disableRequest=false;
  caseDataResult={};
  jsonData=[];
  casePrevDetails={};
  DomainapiName;
  DomainLabelName;
  domainOptions = [];
  issueOptions=[];
  reasonOptions=[];
  actionOptions=[];
  productCategoryOptions=[];
  productReasonOptions=[];
  typeOptions=[];
  summaryClass;
  issueClass;
  typeClass;
  domainClass;
  reasonClass;
  actionClass;
  productClass;
  productReasonClass;
  getDialog;
  subscription = null;
  visible = false;
  message = '';
  type = '';
  translatedText;
  ownerRecId='';
  showError=false;
  component;
  feature;
  attribute1='';
  attribute2='';
  isDomainChanged=false;
  isSummaryChanged=false;
  isActionChanged=false;
  isReasonChanged=false;
  isTypeChanged=false;
  isIssueChanged=false;
  isProductChanged=false;
  isProductReasonChanged=false;
  errorDesc=[];
  subject='';
 
    @wire(getObjectInfo, { objectApiName: CASE_OBJECT })
    objectInfo;
 
    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: DOMAIN_FIELD
    })
    wiredDomainPicklist({ error, data }) {
        if (data) {
            this.domainOptions = data.values;
        } else if (error) {
            console.error(error);
        }
    }
    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: ISSUE_FIELD
    })
    wiredIssuePicklist({ error, data }) {
        if (data) {
            this.issueOptions = data.values;
           
        } else if (error) {
            console.error(error);
        }
    }

     @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: ACTION_FIELD
    })
    wiredActionPicklist({ error, data }) {
        if (data) {
            this.actionOptions = data.values;
           
        } else if (error) {
            console.error(error);
        }
    }
      @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: REASON_FIELD
    })
    wiredReasonPicklist({ error, data }) {
        if (data) {
            this.reasonOptions = data.values;
           
        } else if (error) {
            console.error(error);
        }
    }

     @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: PRODUCTREASON_FIELD
    })
    wiredProductReasonPicklist({ error, data }) {
        if (data) {
            this.productReasonOptions = data.values;
           
        } else if (error) {
            console.error(error);
        }
    }

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: PRODUCTCATEGORY_FIELD
    })
    wiredProductPicklist({ error, data }) {
        if (data) {
            this.productCategoryOptions = data.values;
           
        } else if (error) {
            console.error(error);
        }
    }
    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: TYPE_FIELD
    })
    wiredTypePicklist({ error, data }) {
        if (data) {
            this.typeOptions = data.values;
           
        } else if (error) {
            console.error(error);
        }
    }

async refreshTab(){
  if(this.isConsoleApp){
    const{tabId}=await getFocusedTabInfo()
    await refreshTab(tabId,{
      includeAllSubtabs:true
    })
  }
}

convertLineBreaksModern(text) {
    this.translatedText= text.replaceAll('\\n', '\n');
}
    
getValueByLabel(label) {
 const Domainapi = this.domainOptions.find(entry => entry.label === label);
 if(Domainapi){
 this.DomainapiName=Domainapi.value;
 }
}

getValueByApi(api) {
 const DomainLabel = this.domainOptions.find(entry => entry.value === api);
 if(DomainLabel){
 this.DomainLabelName=DomainLabel.label;
 }
}
 get detailsClass(){
  return this.showDetails? '':'slds-hide';
 }


  connectedCallback(){
   this.subscribeToMessageChannel();
     this.agentChatConfig = {
            "sourceLocale": "",
            "targetLocale": "en-US",
            "author": "agent",
            "sentenceToTranslate": "",
            "numberOfMessages": 0,
            "streaming": false,
            "isSummaryTranslation": this.isSummaryChanged,
             "sessionContext":""
        };
  
   getAgentLanguage({ recId: this.recordId })
                    .then(result => {
                        this.agentChatConfig.sourceLocale = result;
                        this.agentCode = this.agentChatConfig.sourceLocale.split('-')[0];
                getErrorMetadata({ agentLanguage: this.agentCode,operation:'UC3' })
                    .then(result => {
                        this.errorMap = result;
                    })
                    .catch(error => {
                        console.error('Error in fetchErrorMessage:', error);
                    });
                      })
                    .catch(error => {
                        console.error('error in getDefaultLanguage' + error);
                    });
               
  }

  subscribeToMessageChannel() {
        if (!this.subscription) {
            this.subscription = subscribe(
                this.messageContext,
                ConversationEndedChannel,
                (message) => this.handleMessage(message),
                { scope: APPLICATION_SCOPE }
            );
            if (this.subscription) {
                console.log('Subscribed to ConversationEndedChannel', this.subscription);
            }
           
        }
    }
   handleMessage(message) {
        if(this.recordId == message.recordId){
        console.log('conversation Ended'+this.recordId);
        this.handleRequest();
        }
   }

showToast(message,type){
       this.type = type;
        this.visible = true;
        this.message = message;
        // Hide toast after 4 seconds
       setTimeout(() => {
            this.visible = false;
        }, 4000);
   }

hideToast() {
        this.visible = false;
    }

async handleRequest() {  

  this.isDomainChanged=false;
  this.isSummaryChanged=false;
  this.isActionChanged=false;
  this.isReasonChanged=false;
  this.isTypeChanged=false;
  this.isIssueChanged=false;
  this.isProductChanged=false;
  this.isProductReasonChanged=false;
  this.component='Categorization & Summarization';
  this.feature='Request Summary';
  this.attribute1='';
  this.attribute2='';
  this.create_Feedback();
   await getCaseId({ recId: this.recordId })
      .then(caseData => {
        if (caseData) {
                this.caseRecId =caseData;
            }
            })
      .catch(error => {
                console.error('Error fetching case', error);
      });

    
   await getdialogue({recId:this.recordId})
     .then(result => {
          this.getDialog=result;
         })
     .catch(error =>
       {
         console.error('error in getdialogue' + JSON.stringify(error));
       });
     if(this.caseRecId){
    await  getCaseDetails({ recId: this.caseRecId })
         .then(caseDataOld => {
           if (caseDataOld) {
               // this.casePrevDetails =caseDataOld;
           if(caseDataOld){
           this.casePrevDetails = {
                B2C_Case_Summary__c: caseDataOld.B2C_Case_Summary__c ?? '',
                Case_Domain__c: caseDataOld.Case_Domain__c ?? '',
                Case_Type__c: caseDataOld.Case_Type__c ?? '',
                B2C_Case_Issue__c: caseDataOld.B2C_Case_Issue__c ?? '',
                Case_Reason__c: caseDataOld.Case_Reason__c ?? '',
                Case_Action_Resolution__c: caseDataOld.Case_Action_Resolution__c ?? '',
                B2C_Product_Category__c: caseDataOld.B2C_Product_Category__c ?? '',
                B2C_Product_Case_Reason__c:caseDataOld.B2C_Product_Case_Reason__c??''
                };
                }
                console.log('Case Prev'+JSON.stringify(this.casePrevDetails));
                }
            })
            .catch(error => {
                console.error('Error fetching case Data', error);
            });
   }
   this.showDetails=true;
   if(!this.getDialog){
        this.showToast(B2C_Conversation_Text,'error');
     return;
   }
  if( this.caseRecId==''){
        this.showToast(B2C_No_Case,'error');
    return;
  }

 
  this.isLoading = true;
  calloutmethod({messagingSessionId: this.recordId,operation:'Request Summary'})
  .then(result => {
    this.isLoading = false;
    
    console.log('Raw result from Apex:', result);
    const opsValue = this.record?.data?.fields?.B2C_AI_Operations__c?.value || '';
    const ops = opsValue ? opsValue.split(';') : [];
    if (!ops.includes('UC3 - Summary')) {
    ops.push('UC3 - Summary');
    const fields = { Id: this.recordId };
    fields[operationsField.fieldApiName] = ops.join(';');
    updateRecord({ fields })
      .then(() => console.log('Added UC3 - Summary  to operations picklist'))
      .catch(err => console.error('Error updating operations picklist', err));
    }
    
    let parsedResult;
    try {
      // The result should now be a JSON string from Apex
      if (typeof result === 'string') {
        if (result.includes('Callout Failed:')) {
            this.showToast(B2C_Error_UC3,'error');
           } 
        parsedResult = JSON.parse(result);
            
      } else {
        // If it's already an object, use it directly
        if (result.includes('Callout Failed:')) {
            this.showToast(B2C_Error_UC3,'error');
           } 
        parsedResult = result;
      }
    } catch (e) {
      console.error('JSON Parse Error:', e);
      console.error('Raw result that failed to parse:', result);
      return;
    }

    // Extract data from the AI response
    const categorization = parsedResult.categorization;
    const summarization = parsedResult.summarization;
    const issueResponse=parsedResult.issues;
    this.errorDesc=[];
    if (issueResponse && issueResponse.length > 0) {
        this.showError=true;
        issueResponse.forEach((issue,idx) => {
          this.errorDesc.push({id:idx,text:this.errorMap[issue.issueCode]});
        });
      }
  
    const categorized = categorization.categorizedDialogue;
    const summary = summarization.summaryInAgentLocale;
    const summaryEnglish=summarization.summaryInBaseLocale;
    // Map the response to local variables
    this.caseDataResult = {
      summary: summary || '',
      summaryEnglish: summaryEnglish ||'',
      domain: categorized.caseDomain || '',
      type: categorized.caseType || '',
      productCategory: categorized.productCategory || '',
      issue: categorized.caseIssue || '',
      reason: categorized.caseReason || '',
      action: categorized.caseActionResolution || '',
      productReason: categorized.productCaseReason || ''
    };
    

    // Update the form fields with the AI response
    try {
      // Set summary
 this.caseSummary=this.caseDataResult.summary;
 this.caseSummaryEnglish=this.caseDataResult.summaryEnglish;
 this.template.querySelector('[data-field="B2C_Case_Summary__c"]').value = this.caseDataResult.summary;    
const isDomainValid = this.domainOptions.some(option => option.label == this.caseDataResult.domain);
if( this.caseDataResult.domain && isDomainValid){
        this.getValueByLabel(this.caseDataResult.domain);
        this.template.querySelector('[data-field="Case_Domain__c"]').value= this.DomainapiName;
        this.onDomainChange();
}



const isIssueValid = this.issueOptions.some(option => option.label == this.caseDataResult.issue);
if( this.caseDataResult.issue && isIssueValid){
 this.template.querySelector('[data-field="B2C_Case_Issue__c"]').value=this.caseDataResult.issue;
  this.onIssueChange();
}

 

 const isTypeValid = this.typeOptions.some(option => option.label == this.caseDataResult.type);

if( this.caseDataResult.type && isTypeValid){
    this.template.querySelector('[data-field="Case_Type__c"]').value= this.caseDataResult.type;   
    this.onTypeChange();
}

 const isReasonValid = this.reasonOptions.some(option => option.label == this.caseDataResult.reason);
 
 if( this.caseDataResult.reason && isReasonValid){
   this.template.querySelector('[data-field="Case_Reason__c"]').value= this.caseDataResult.reason;
  this.onReasonChange();
 }
 
 

const isProductValid = this.productCategoryOptions.some(option => option.label == this.caseDataResult.productCategory);
 
 if( this.caseDataResult.productCategory && isProductValid){
    this.template.querySelector('[data-field="B2C_Product_Category__c"]').value= this.caseDataResult.productCategory;  
    this.onProductChange();
}

const isActionValid = this.actionOptions.some(option => option.label == this.caseDataResult.action);
 
if (isActionValid && this.caseDataResult.action) {
   this.template.querySelector('[data-field="Case_Action_Resolution__c"]').value= this.caseDataResult.action;
    this.onActionChange();
}



 const isProductReasonValid = this.productReasonOptions.some(option => option.label == this.caseDataResult.productReason);
 
 if( this.caseDataResult.productReason && isProductReasonValid){
    this.template.querySelector('[data-field="B2C_Product_Case_Reason__c"]').value= this.caseDataResult.productReason;  
    this.onProductReasonChange();
}


 } catch (fieldError) {
      console.error('Error setting field values:', fieldError);
    }
               
  })
  .catch(error => {
    this.isLoading = false;
    console.error('Error in callout:', error);
      this.showToast(B2C_Error_UC3,'error');
  });
}


togglePanel() {
     this.showDetails=!this.showDetails;

    }
  

async  handleUpdate(){
       this.component='Categorization & Summarization';
       this.feature='Update Case';
       this.createJsonFormat();
       this.create_Feedback();
       
   if(this.caseSummary!=''){
      this.handleFieldChange();
    }
    this.subject=' '+this.caseDomain+' '+this.caseType+' '+this.productCategory+' '+this.caseIssue+' '+this.caseReason+' '+this.caseAction+' '+this.productReason;
  if (this.subject.length > 255) {
        this.subject = this.subject.substring(0, 255);
    }
    if(this.isSummaryChanged){
      this.caseSummaryEnglish=null;
    }
    const caseDataNew={
      summary: this.caseSummary,  
      summaryEnglish:this.caseSummaryEnglish,
      domain: this.caseDomain,
      type:this.caseType,
      productCategory:this.productCategory,
      issue: this.caseIssue,
      reason:this.caseReason,
      action: this.caseAction,
      productReason:this.productReason,
      subject:this.subject

    };
  if(this.caseRecId==''){
   await getCaseId({ recId: this.recordId })
      .then(caseData => {
        if (caseData) {
                this.caseRecId =caseData;
            } })
      .catch(error => {
           console.error('Error fetching case', error);

      });
  }
  this.isLoading=true;
  updateCaseSummary({caseData:caseDataNew,caseId:this.caseRecId,subject:this.subject})
    .then((data) => {
      this.isLoading=false;
    if (data.success) {
       this.showToast(B2C_Case_Update_Success,'success');
     
    } else {
      this.msgError = B2C_Case_Update_Error;
      if (data.failedFields && data.failedFields.length > 0) {
        this.msgError += ` | Failed Fields: ${data.failedFields.join(', ')}`;
      }
      else{
        this.msgError +=' : '+ data.errorMessage;

      }
        this.showToast(this.msgError,'error');

    }
    this.refreshTab();
  })
  .catch((error) => {
    console.error('Unexpected error:', JSON.stringify(error));
    this.errorMessageCall =erroCallback_Message;
    this.showToast(this.errorMessageCall,'error');
 
  });
 }
 handleFieldChange() {
if(this.isSummaryChanged){
if(this.agentChatConfig.sourceLocale==this.agentChatConfig.targetLocale){
                     const fields = {};
                     fields['Id'] = this.caseRecId;
                     fields[summary_Message_FIELD.fieldApiName] = this.caseSummary;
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
}
else if(this.agentChatConfig.sourceLocale!=this.agentChatConfig.targetLocale){
       this.agentChatConfig.sentenceToTranslate=this.caseSummary;
  if(this.isSummaryChanged==true){
     this.agentChatConfig.isSummaryTranslation= this.isSummaryChanged;
  }
 // languageTranslate
  languageTranslate({
                 requestBody: JSON.stringify(this.agentChatConfig),
                 namedCredential: this.namedCredential,
                 recordID : this.recordId
             })
                 .then(result => {
                    let message = JSON.parse(result);
                    let messageUpdated=JSON.stringify(message.translatedText.translation);
                    this.convertLineBreaksModern(messageUpdated);
                     const fields = {};
                     fields['Id'] = this.caseRecId;
                     fields[summary_Message_FIELD.fieldApiName] = this.translatedText;
                    const recordInput = { fields };
                     updateRecord(recordInput)
                       .then(() => {
                        this.success = true;
                        this.error = undefined;
                        console.log('success- Summary english updated');
                       })
                       .catch(error => {
                        this.error = error.body.message;
                        this.success = false;
                        console.log('error-Summary english updated'+this.error);
                       });
                 })
                .catch(error => {;
                    console.log('error in translation'+error);
                   
                });
           }
 
} 


 }

onProductReasonChange(){
  this.productReason=this.template.querySelector('[data-field="B2C_Product_Case_Reason__c"]').value;
  
  const isProductReasonValid = this.productReasonOptions.some(option => option.label == this.productReason);
 if((this.productReason!=this.caseDataResult.productReason)&& this.caseDataResult!={}){
  this.isProductReasonChanged=true;
}
if (!isProductReasonValid  && this.productReason!='') {
   this.productReasonClass='red-bg';
}
else if(this.casePrevDetails.B2C_Product_Case_Reason__c==this.productReason)
 {
  this.productReasonClass='green-bg';
 }
 else {
    this.productReasonClass='yellow-bg';
 }

}

onProductChange(){
  this.productCategory=this.template.querySelector('[data-field="B2C_Product_Category__c"]').value;

  if((this.productCategory!=this.caseDataResult.productCategory)&& this.caseDataResult!={}){
  this.isProductChanged=true;
}
  const isProductValid = this.productCategoryOptions.some(option => option.label == this.productCategory);
 if (!isProductValid && this.productCategory!='') {
   this.productClass='red-bg';
}
else if(this.casePrevDetails.B2C_Product_Category__c==this.productCategory)
 {
  this.productClass='green-bg';
 }
 else {
    this.productClass='yellow-bg';
 }
  
}



onSummaryChange(){

this.caseSummary=this.template.querySelector('[data-field="B2C_Case_Summary__c"]').value;


if((this.caseSummary!=this.caseDataResult.summary)&& this.caseDataResult!={}){
  this.isSummaryChanged=true;
}

}

onDomainChange(){
this.caseDomain=this.template.querySelector('[data-field="Case_Domain__c"]').value;

if(this.caseDomain){
  this.getValueByApi(this.caseDomain);
}
if((this.DomainLabelName!=this.caseDataResult.domain)&& this.caseDataResult!={}){
  this.isDomainChanged=true;
}
const isDomainValid = this.domainOptions.some(option => option.label == this.DomainLabelName);
 if (!isDomainValid &&  this.caseDomain !='') {
        this.domainClass='red-bg';
}
else if(this.casePrevDetails.Case_Domain__c==this.caseDomain)
 {
  this.domainClass='green-bg';
 }
else{
    this.domainClass='yellow-bg';
 }

}

onActionChange(){
this.caseAction=this.template.querySelector('[data-field="Case_Action_Resolution__c"]').value;
const isActionValid = this.actionOptions.some(option => option.label == this.caseAction);

if((this.caseAction!=this.caseDataResult.action)&& this.caseDataResult!={}){
  this.isActionChanged=true;
}

 if (!isActionValid &&  this.caseAction !='') {
   this.actionClass='red-bg';
}
 else if(this.casePrevDetails.Case_Action_Resolution__c==this.caseAction)
 {
  this.actionClass='green-bg';
 }
 else{
  this.actionClass='yellow-bg';
 }     

}

onReasonChange(){
this.caseReason=this.template.querySelector('[data-field="Case_Reason__c"]').value;
if((this.caseReason!=this.caseDataResult.reason)&& this.caseDataResult!={}){
  this.isReasonChanged=true;
}
const isReasonValid = this.reasonOptions.some(option => option.label == this.caseReason);
 if (!isReasonValid && this.caseReason!='') {
   this.reasonClass='red-bg';
}
 else if (this.casePrevDetails.Case_Reason__c==this.caseReason)
{
  this.reasonClass='green-bg';
 }
  else{
    this.reasonClass='yellow-bg';
  }


}
onTypeChange(){
 
 this.caseType=this.template.querySelector('[data-field="Case_Type__c"]').value;
 if((this.caseType!=this.caseDataResult.type)&& this.caseDataResult!={}){
  this.isTypeChanged=true;
}
const isTypeValid = this.typeOptions.some(option => option.label == this.caseType);
 if (!isTypeValid  && this.caseType!='') {
        this.typeClass='red-bg';
}
else if(this.casePrevDetails.Case_Type__c==this.caseType)
 {
  this.typeClass='green-bg';
 }
 else{
  this.typeClass='yellow-bg';
 }    




}
onIssueChange(){
 this.caseIssue=this.template.querySelector('[data-field="B2C_Case_Issue__c"]').value;
 if((this.caseIssue!=this.caseDataResult.issue)&& this.caseDataResult!={}){
  this.isIssueChanged=true;
}
const isIssueValid = this.issueOptions.some(option => option.label == this.caseIssue);
 if (!isIssueValid && this.caseIssue!='') {
        this.issueClass='red-bg';
}
else if(this.casePrevDetails.B2C_Case_Issue__c==this.caseIssue)
 {
  this.issueClass='green-bg';
 }
 else{
  this.issueClass='yellow-bg';
 }
}

get toastClass() {
        return `toast ${this.type}`;
    }
 
get iconName() {
        return this.type === 'success' ? 'action:approval' : 'action:reject';
    }
get iconClass() {
         return  this.type === 'error' ? 'error-icon toast-icon' : 'toast-icon';
    }

errorCallback(error, stack) {
        console.error('Component error:', error);
        console.error('Stack trace:', stack);
        this.errorMessageCall =erroCallback_Message;
        this.showToast(this.errorMessageCall,'error');
    }

disconnectedCallback() {
   if (this.subscription) {
            unsubscribe(this.subscription);
            this.subscription = null;
        }
  this.casePrevDetails={};
  this.domainOptions = [];
  this.issueOptions=[];
  this.reasonOptions=[];
  this.actionOptions=[];
  this.productCategoryOptions=[];
  this.typeOptions=[];
     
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
createJsonFormat(){
  let jsonData = [];

if (this.isDomainChanged) {
  jsonData.push({
    field: "Case Domain",
    oldValue: this.caseDataResult.domain,
    newValue: this.caseDomain,
    isChanged:true
  });
}

if (this.isSummaryChanged) {
  jsonData.push({
    field: "Case Summary",
    oldValue: this.caseDataResult.summary,
    newValue: this.caseSummary,
    isChanged:true
  });
}

if (this.isActionChanged) {
  jsonData.push({
    field: "Case Action/ Resolution",
    oldValue: this.caseDataResult.action,
    newValue: this.caseAction,
    isChanged:true
  });
}

if (this.isReasonChanged) {
  jsonData.push({
    field: "Case Reason",
    oldValue: this.caseDataResult.reason,
    newValue: this.caseReason,
    isChanged:true
  });
}

if (this.isTypeChanged) {
  jsonData.push({
    field: "Case Type",
    oldValue: this.caseDataResult.type,
    newValue: this.caseType,
    isChanged:true
  });
}

if (this.isIssueChanged) {
  jsonData.push({
    field: "Case Issue",
    oldValue: this.caseDataResult.issue,
    newValue: this.caseIssue,
    isChanged:true
  });
}

if (this.isProductChanged) {
  jsonData.push({
    field: "Product Category",
    oldValue: this.caseDataResult.productCategory,
    newValue: this.productCategory,
    isChanged:true
  });
}

if (this.isProductReasonChanged) {
  jsonData.push({
    field: "Product Case Reason",
    oldValue: this.caseDataResult.productReason,
    newValue: this.productReason,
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