import { LightningElement, api,track } from 'lwc';
import getSamplingData from '@salesforce/apex/BP_SurveyController.getSamplingData';
import lnlSignUpLabel from '@salesforce/label/c.BP_CustomerSure_Lunch_Learn_SignUp_Name';

export default class Bp_accountSurveyForm extends LightningElement {
    @api recordId; // Account ID
    @api sampleRecId //BP_Sampling__c record Id

    @track sampleData;
    @track showLoading=true;
    territoryBMExists;

    label={
            lnlSignUpLabel
          };

    connectedCallback(){
        this.getSamplingData();
    }

    getSamplingData(){
        getSamplingData({sampleId: this.sampleRecId})
        .then(result => {
            this.sampleData = result;
            let territoryBM = this.sampleData.BP_TerritoryBusinessManager__c;
            
            if(territoryBM === undefined){
                this.territoryBMExists = false;
            }else{
                this.territoryBMExists = true;
            }
            window.setTimeout(() => { this.showLoading = false;}, 3000);

        }).catch(error => {
            this.sampleData = undefined;
            console.error('Error fetching sampling data:', error);
            window.setTimeout(() => { this.showLoading = false;}, 3000);
        });
    }
}