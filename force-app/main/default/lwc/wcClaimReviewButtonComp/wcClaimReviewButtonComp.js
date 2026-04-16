import { LightningElement,api,wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
const FIELDS = ['WC_Claim__c.WC_Status__c'];
import getPicklistLabel from '@salesforce/apex/WC_ClaimSearchButtonController.getPicklistLabel';
import { RefreshEvent } from 'lightning/refresh';


export default class WcClaimReviewButtonComp extends LightningElement {
        @api recordId;
    
        renderFlow=false;
        flowApiName = 'WC_Custom_Update_Status_to_be_reviewed';
        claimField;
        claimStatus;
        renderComponent = false;
        flowInputVariable = [];
        isShowModal = false;
        hasReviewPermission = false;
        claimReviewSection ='';
         hasRendered = true;

        @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
        wiredClaimStatus({ error, data }) {
            if (data) {
                this.claimField = data;
                // Access field values
                this.claimStatus = this.claimField.fields.WC_Status__c.value
                if(this.claimStatus == 'Refused' && this.recordId !=null && this.recordId !=undefined){
                    this.renderComponent = true;
                }
            } else if (error) {
                console.error('Error fetching account:', error);
            }
        }
    
        handleClick() {
            this.renderFlow=true;
            this.isShowModal = true;
            this.flowInputVariable = [{
                name: "recordId",
                type: "String",
                value: this.recordId
            }];
        }
    
        hideModalBox() {
            this.isShowModal = false;
            this.renderComponent = false;
            this.handleRefereshChange();
            this.dispatchEvent(new RefreshEvent());
        }
    
        handleFinish() {
            this.isShowModal = false;
            this.renderComponent = false;
            this.dispatchEvent(new RefreshEvent());
            
        }
        handleStatusChange(event){
            if (event.detail.status === 'FINISHED'){
                this.handleFinish();
                this.handleRefereshChange();
            }
        }    
        async handleRefereshChange() {
            await notifyRecordUpdateAvailable([{recordId: this.recordId}]);
        }
        @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Buttons__c', picklistValues: ['RPR'] })
            wiredButtonLabels({ error, data }) {
                if (data) {
                    this.claimReviewSection = data['RPR'];
                } else if (error) {
                    console.error('Error:', error);
                }
        }
    
}