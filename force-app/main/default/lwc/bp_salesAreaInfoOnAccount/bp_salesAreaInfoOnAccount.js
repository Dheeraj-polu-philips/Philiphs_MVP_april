import { LightningElement, wire, api, track } from 'lwc';
import { getRelatedListRecords } from 'lightning/uiRelatedListApi';

export default class Bp_salesAreaInfoOnAccount extends LightningElement {
    @api recordId;
    @track recordDetails = {};
    hasRecordDetails = false;
       

     @wire(getRelatedListRecords, {
        parentRecordId: '$recordId',   // Account Id
        relatedListId: 'Account__r',     // child relationship API name
        fields: ['WC_Sales_Area__c.WC_Distribution_Channel__c','WC_Sales_Area__c.WC_Sales_Organization__c','WC_Sales_Area__c.WC_Division__c', 
        'WC_Sales_Area__c.WC_Customer_Id__r.BP_is_OHC_Account__c', 'WC_Sales_Area__c.WC_Customer_Id__r.BillingCountryCode'],
    })
    wiredSalesAreaInfo({data, error}){
        console.log('inside wire method');
        if(data){
            if(!(data && data.records && data.records.length!=0)) return;
            let results = data.records.filter(x => (x.fields.WC_Customer_Id__r.value.fields.BP_is_OHC_Account__c.value) && ['US', 'CA'].includes((x.fields.WC_Customer_Id__r.value.fields.BillingCountryCode.value)));

            console.log('inside data'+JSON.stringify(data));
            if(results.length==0) return;
            
            this.hasRecordDetails = true;
            this.recordDetails.WC_Distribution_Channel__c = results[0].fields.WC_Distribution_Channel__c.value;
            this.recordDetails.WC_Sales_Organization__c = results[0].fields.WC_Sales_Organization__c.value;
            this.recordDetails.WC_Division__c = results[0].fields.WC_Division__c.value;
        }
        else if(error){
            console.log('error '+JSON.stringify(error));
        }
    }
}