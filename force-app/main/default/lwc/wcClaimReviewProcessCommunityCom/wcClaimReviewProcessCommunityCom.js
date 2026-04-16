import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { RefreshEvent } from 'lightning/refresh';
import { getRecord } from 'lightning/uiRecordApi';
import fetchReviewer from '@salesforce/apex/WC_Claim_ReviewScreen.getReviewTableStatus';
import { notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
import getPicklistLabel from '@salesforce/apex/WC_ClaimSearchButtonController.getPicklistLabel';
import USER_ID from '@salesforce/user/Id';
import ACCOUNTID from "@salesforce/schema/User.AccountId";
const FIELDS = ['WC_Claim__c.WC_Status__c','WC_Claim__c.Account__c'];

export default class WcClaimReviewProcessCommunityCom extends LightningElement {
    @api recordId;

    renderFlow=false;
    flowApiName = 'WC_Custom_Approval_Process';
    flowAPINameBR = 'WC_BR_Result';
    claimField;
    claimStatus;
    renderComponent = false;
    flowInputVariable = [];
    isShowModal = false;
    hasReviewPermission = false;
    claimReviewSection ='';
    approvalButton = '';
    claimApprovalLabel = '';
    claimAccountId = '';
    userAccountId = '';

    connectedCallback(){
       this.fetchReviewePermission();   
    }
    
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredClaimStatus({ error, data }) {
        if (data) {
            this.claimField = data;
            // Access field values
            this.claimStatus = this.claimField.fields.WC_Status__c.value;
            this.claimAccountId = this.claimField.fields.Account__c.value;
            if((this.claimStatus == 'To be Reviewed'|| this.claimStatus == 'Refused'|| this.claimStatus == 'Rejected') && this.recordId !=null && this.recordId !=undefined){
                this.renderComponent = true;
            }
            console.log('Claim Status:', this.claimField.fields.WC_Status__c.value);
            console.log('Claim recordId:', this.recordId);
            console.log('Claim renderComponent:', this.renderComponent);
        } else if (error) {
            console.error('Error fetching account:', error);
        }
    }

    fetchReviewePermission() {
        fetchReviewer()
                .then((result) => {
                    // Assign retrieved
                    if(this.claimStatus == 'To be Reviewed'){
                      this.hasReviewPermission = result;
                    }
                    console.log('this.hasReviewPermission ---'+this.hasReviewPermission );
                })
                .catch((error) => {
                    console.log(error); 
                });
    }

    @wire(getRecord, { recordId: USER_ID, fields: [ACCOUNTID] })
    wireuser({error,data}){
        if(error){
            this.error;
        }else if(data){
            this.userAccountId = data.fields.AccountId.value;
        }
    }
   /* get flowInputVariable(){
        return[{
            name:'recordId',
            type:'String',
            value:this.recordId 
        }];
    }*/
    get flowInputVariableBR(){
        return[{
            name:'claimId',
            type:'String',
            value:this.recordId 
        }];
    }

    handleStatusChange(event){
        if (event.detail.status === 'FINISHED'){
            this.handleFinish();
            this.handleRatingChange();
        }
    }

    handleStatusChangeBR(event){
        if (event.detail.status === 'FINISHED') {
            this.handleFinish();
        }
    }

    handleClick() {
        if(this.claimAccountId == this.userAccountId){
            this.showToast('Error','Reviewer cannot be from the same account as Claimer','error');
            return;
        }
        this.renderFlow=true;
        this.isShowModal = true;
        this.flowInputVariable = [{
            name: "recordId",
            type: "String",
            value: this.recordId
        }];
        console.log('flowInputVariable:'+ this.flowInputVariable);
        console.log('isShowModal--'+isShowModal);
    }

    hideModalBox() {
        this.isShowModal = false;
       // this.renderComponent = false;
        this.dispatchEvent(new RefreshEvent());
    }

    handleFinish() {
        this.isShowModal = false;
        this.renderComponent = false;
        this.hasReviewPermission =false;
        this.dispatchEvent(new RefreshEvent());
    }
    
    async handleRatingChange() {
        await notifyRecordUpdateAvailable([{recordId: this.recordId}]);
    }
    @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Section_Names__c', picklistValues: ['CA','CR'] })
    wiredSectionLabels({ error, data }) {
        if (data) {
            this.claimApprovalLabel = data['CA'];
            this.claimReviewSection = data['CR'];
        } else if (error) {
            console.error('Error:', error);
        }
    }

    @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Buttons__c', picklistValues: ['CA'] })
    wiredButtonLabels({ error, data }) {
        if (data) {
            this.approvalButton = data['CA'];
        } else if (error) {
            console.error('Error:', error);
        }
    }
    showToast(title,errMessage,variant){
        const event = new ShowToastEvent({
            title: title,
            message: errMessage,
            variant: variant,
        });
        this.dispatchEvent(event);
    }
}