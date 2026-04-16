import { LightningElement, api, track,wire } from 'lwc';
import processConsumerRequest from '@salesforce/apex/B2C_AI_Consumer_Request.processConsumerRequest';
import create_AI_Feedback  from '@salesforce/apex/B2C_AI_TranslationLanguage.create_AI_Feedback';
import getErrorMetadata from '@salesforce/apex/B2C_AI_TranslationLanguage.getErrorMetadata';
import getDefaultLanguage from '@salesforce/apex/B2C_AI_TranslationLanguage.getDefaultLanguage';
import operationsField from '@salesforce/schema/MessagingSession.B2C_AI_Operations__c';
import { updateRecord,getRecord} from 'lightning/uiRecordApi';
import RequestButtonLabel from '@salesforce/label/c.B2C_RequestButton';
import copyText from '@salesforce/label/c.B2C_Copy';
import B2C_Error_UC3 from '@salesforce/label/c.B2C_Error_UC3';

const FIELDS = [
    'MessagingSession.B2C_AI_Operations__c'
];

export default class B2c_AI_RequestSummaryCustomer extends LightningElement {
    @api recordId;
    @track summaryResponse = '';
    @track isLoading = false;
    @track hasError = false;
    @track errorMessage = '';
    requestButton=RequestButtonLabel;
    showDetails = false;
    component;
    feature;
    attribute1='';
    attribute2='';
    errorDesc=[];
    custLocale='';
    errorMessageCall = '';
    visible = false;
    CopyDisabled=true;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    record;
    connectedCallback(){
        getDefaultLanguage({ recId: this.recordId })
                            .then(result => {
                                this.custLocale = result.B2C_API_Language_Code__c.split('-')[0];
                        getErrorMetadata({ agentLanguage: this.custLocale,operation:'UC3' })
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
    get toastClass() {
        return `toast ${this.type}`;
    }
 
get iconName() {
        return this.type === 'success' ? 'action:approval' : 'action:reject';
    }
get iconClass() {
         return  this.type === 'error' ? 'error-icon toast-icon' : 'toast-icon';
    }

    handleRequest() {
        this.isLoading = true;
        this.hasError = false;
        this.errorMessage = '';
        this.summaryResponse = '';
        this.showDetails=true;
        this.component='Customer Summary';
        this.feature='Request Customer Summary';
        this.attribute1='';
        this.attribute2='';
        this.create_Feedback();
        processConsumerRequest({ messagingSessionID: this.recordId, operation:'Request Customer Summary'})
            .then(result => {
                console.log('Consumer Raw result from Apex:', result);
                
          if (result.includes('Callout Failed:')) {
            this.summaryResponse = ''; 
            this.showToast(B2C_Error_UC3,'error');
           } 
              else {
                //Error Response
                // Parse the JSON response to extract the summary
                try {
                    const responseObj = JSON.parse(result);
                    
                    this.summaryResponse = responseObj.summary || 'No summary available';
                    if(this.summaryResponse!=''){
                        this.CopyDisabled=false;
                    }
                    const issueResponse=responseObj.summarizationIssues;
                        const opsValue = this.record?.data?.fields?.B2C_AI_Operations__c?.value || '';
                        const ops = opsValue ? opsValue.split(';') : [];
                        if (!ops.includes('UC3 - Customer Summary')) {
                        ops.push('UC3 - Customer Summary');
                        const fields = { Id: this.recordId };
                        fields[operationsField.fieldApiName] = ops.join(';');
                        updateRecord({ fields })
                          .then(() => console.log('Added UC3 - Customer Summary to operations picklist'))
                          .catch(err => console.error('Error updating operations picklist', err));
                        }
                         this.errorDesc=[];
                        if (issueResponse && issueResponse.length > 0) {
                            this.showError=true;
                            issueResponse.forEach((issue,idx) => {
                            this.errorDesc.push({id:idx,text:this.errorMap[issue.issueCode]});
                            });
                }
                } catch (parseError) {
                    console.error('Error parsing response:', parseError);
                    this.summaryResponse = result; // Show raw response if parsing fails
                }
            }
            })
            .catch(error => {
                console.error('Error calling processConsumerRequest:', error);
                this.hasError = true;
                this.errorMessage = error.body?.message || 'An error occurred while processing the request';
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    get hasResponse() {
        return this.summaryResponse && this.summaryResponse.length > 0;
    }

     // New getter for toggle button label
    get toggleButtonLabel() {
        return this.showTextarea ? 'Hide Summary' : 'Show Summary';
    }

    // New getter for toggle button icon
    get toggleButtonIcon() {
        return this.showTextarea ? 'utility:chevronup' : 'utility:chevrondown';
    }

    get detailsClass(){
        return this.showDetails? '':'slds-hide';
 }
 togglePanel() {
     this.showDetails=!this.showDetails;

    }
    
  handleCopy() {
    const text = this.summaryResponse || '';
    if (!text) {
        return;
    }

    // Try modern Clipboard API first
    if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text)
            .then(() => {
                this.showToast(copyText, 'success');
            })
            .catch(() => {
                // Fallback if Clipboard API fails
                this.copyUsingFallback(text);
            });
    } else {
        // Fallback if Clipboard API not available
        this.copyUsingFallback(text);
    }
}

copyUsingFallback(text) {
    try {
        const textarea = document.createElement('textarea');
        textarea.value = text;
        // Prevent scrolling to bottom
        textarea.style.position = 'fixed';
        textarea.style.top = '0';
        textarea.style.left = '0';
        textarea.style.width = '1px';
        textarea.style.height = '1px';
        textarea.style.padding = '0';
        textarea.style.border = 'none';
        textarea.style.outline = 'none';
        textarea.style.boxShadow = 'none';
        textarea.style.background = 'transparent';

        document.body.appendChild(textarea);
        textarea.focus();
        textarea.select();

        const successful = document.execCommand('copy');
        document.body.removeChild(textarea);

        if (successful) {
            this.showToast(copyText, 'success');
        } else {
            this.showToast('Copy failed', 'error');
        }
    } catch (e) {
        console.error('Copy fallback error:', e);
        this.showToast('Copy failed', 'error');
    }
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


      
  disconnectedCallback() {
    
    this.summaryResponse='';
    this.showDetails = '';
    this.errorMessage=[];
    this.errorDesc=[]
       
    }
    errorCallback(error, stack) {
            this.errorMessageCall =error;
            this.showToast('Error', this.errorMessageCall, 'error');
        }
}