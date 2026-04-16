import { LightningElement,api,wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import userId from '@salesforce/user/Id';
import PROFILE_NAME_FIELD from '@salesforce/schema/User.Profile.Name';
import readOnlyProfile from '@salesforce/label/c.BP_ReadOnly_Profiles';

export default class Bp_AccountAdditionalInformation extends LightningElement {
    @api recordId;
    showEdit=false;
    isReadOnlyAccess = false;
    @api objectApiName = 'Account';
    
    //to display additional information for Account other than NAM market
    @api showMarketingAttribute = false;
    @api showVisitingHours = false;
    @api errorErrorContent = false;
    
    @api open;
    @api label;

    activeSections = [];

    get sectionClass() {
        return this.open ? 'slds-section slds-is-open' : 'slds-section';
    }

    connectedCallback() {
        if (typeof this.open === 'undefined') this.open = true;
        console.log('showEdit---',this.showEdit);
        console.log('objectApiName---',this.objectApiName);
    }

    handleClick() {
        this.open = !this.open;
    }

    @wire(getRecord, { recordId: userId, fields:[PROFILE_NAME_FIELD]})
    currentUserinfo({ error, data }){
        if (data) {            
            let currUserProfileName = getFieldValue(data,PROFILE_NAME_FIELD);
            console.log(currUserProfileName);
            this.isReadOnlyAccess = readOnlyProfile.includes(currUserProfileName);
            console.log('isReadOnlyAccess1' +this.isReadOnlyAccess);            
        } else if (error) {
            this.error = error ;
        }
    }

        // get the AccountId for the current record
        @wire(getRecord, { recordId: "$recordId", fields: 'Account.BP_Market__c' })
        wiredRecord({ error, data }) {
            if (data) {
                let marketValue = data.fields.BP_Market__c.value;
                console.log('this.marketValue--',marketValue);
                if( marketValue =='DACH' ){
                    this.errorErrorContent = false;
                    this.showMarketingAttribute=true;
                    this.showVisitingHours=true;
                }else if(marketValue !='NAM'){
                    this.errorErrorContent = false;
                    this.showMarketingAttribute=false;
                    this.showVisitingHours=true;
                }else{
                    this.errorErrorContent = true;
                    this.showMarketingAttribute=false;
                    this.showVisitingHours=false;
                }
            } else if (error) {
                console.log(JSON.stringify(error));
                this.showContent = false;
            }
        }
}