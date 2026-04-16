import { LightningElement,api,wire } from 'lwc';
import CLAIM_OBJECT from '@salesforce/schema/WC_Claim__c';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';

export default class WcClaimClaimantIdentification extends LightningElement {
    @api claimername;
    @api claimerid;
    @api claimeraddress;
    @api claimer;

    label={
        Name:'',
        ClaimerId:'',
        Address:'',
    }
    @wire(getObjectInfo, { objectApiName: CLAIM_OBJECT })
    claimInfo({ data, error }) {
        if (data){
            this.label = {
                Name:data.fields.WC_Claimant_Name__c.label,
                ClaimerId:data.fields.WC_Claimer_Id__c.label,
                Address:data.fields.WC_Claimant_Address__c.label,
                
            };
            console.log(' consumer label==> ', JSON.stringify(this.label));
        }
    }
    
}