import { LightningElement,wire,api } from 'lwc';
import getClaimDetail from '@salesforce/apex/WC_claimscreen_utlityClass.claimDetails';
import modal from "@salesforce/resourceUrl/custommodalcss";
import { loadStyle } from "lightning/platformResourceLoader";
import { CloseActionScreenEvent } from 'lightning/actions';

export default class Wc_ClaimEditCommunity extends LightningElement {
    @api recordId;
    @api claimRecord = {};
    @api claimAccountList = {};
    claimAccountId;
    statusValue;
    showError;
    showClaimEdit;
    cancelButtonLabel;
    errorMessage;

    connectedCallback(){
        loadStyle(this, modal);
    }
    //this function is used to get current Claim details
    @wire(getClaimDetail, { recordId: '$recordId'})
    wiredRecord({ error, data }) {
        if (data) {
            this.claimRecord = data['Claim'];
            this.claimAccountList = data['Account'];
            this.cancelButtonLabel = data['Cancel'];
            this.errorMessage = data['ClaimEdit'];

            if(this.claimRecord.WC_Status__c == 'Refused' || this.claimRecord.WC_Status__c == 'Draft'){
                this.showClaimEdit = true;     
            }else{
                this.showError = true;
            }
        } else if (error) {
            console.error('Error retrieving record:', error);
        }
    }
    //this function is used to close modal popup
    hideModalBox(){
        this.dispatchEvent(new CloseActionScreenEvent());
        this.showError = false;
    }
}