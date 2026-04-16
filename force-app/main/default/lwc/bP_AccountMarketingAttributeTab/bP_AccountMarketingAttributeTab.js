import { LightningElement,api,track,wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
//import { updateRecord } from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';


export default class BP_AccountMarketingAttributeTab extends LightningElement {
    @api showEdit;
    @api recordId;
    @api isReadOnlyAccess;
    @api objectApiName;
    flowVariables = [];
    wiredRecordResult;

    takeHomeWhiteningStatus = '';
    showNotesField = false;

    activeSections = ['AccountOverview','MerchandiseMaterials','ZoomSection'];

    @wire(getRecord, { recordId: '$recordId', fields: ['Account.BP_Take_Home_Whitening_Status__c'] })
    wiredRecord(value) {
        this.wiredRecordResult = value;
        if (this.wiredRecordResult.data) {
            // set your values
            this.takeHomeWhiteningStatus = this.wiredRecordResult.data.fields.BP_Take_Home_Whitening_Status__c.value;
            let fieldValue = this.wiredRecordResult.data.fields.BP_Take_Home_Whitening_Status__c.value;
            if(fieldValue) this.showNotesField = fieldValue.split(';').includes('Other (specify in notes)');
            else this.showNotesField = false;
        }
    }

    
    handleEdit(event){
        this.flowVariables = [
            {
                name:"recordId",
                type:"String",
                value:this.recordId
            }
        ]
        this.showEdit = true;
    }

    handleStatusChange(event){
        if (event.detail.status === 'FINISHED') {
            refreshApex(this.wiredRecordResult);
            this.showEdit = false;
           // this.updateRecordView(this.recordId);
        }
    }
    // updateRecordView(recordId) {
    //     updateRecord({fields: { Id: recordId }});
    //     window.setTimeout(() => {
    //         this.showEdit = false;
    //       }, 2000);
    // }
}