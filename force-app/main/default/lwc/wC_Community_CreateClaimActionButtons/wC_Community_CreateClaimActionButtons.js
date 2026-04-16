import { LightningElement, api,wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import actId from "@salesforce/apex/WC_claimscreen_utlityClass.fetchActId";
import wraprInfo from "@salesforce/apex/WC_claimscreen_utlityClass.fetchSoldToAccountDetails";
import getPicklistLabel from '@salesforce/apex/WC_ClaimSearchButtonController.getPicklistLabel';

export default class WC_Community_CreateClaimActionButtons extends LightningElement {
    @api
    myRecordId;
    action2 = false;
    wrapper = [];
    isModalOpenAction = false;
    isLoading = false;
    isLabelLoaded = false;
    createClaim;

    buttonLabelValues = ['Create Claim'];

    @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Buttons__c', picklistValues: '$buttonLabelValues' })
    wiredButtonLabel({ error, data }) {
        if (data) {
            this.createClaim = data['Create Claim'];
            this.isLabelLoaded = true;

        } else if (error) {
            console.error('Error in getting button label translations:', error);
            this.isLabelLoaded = false;
        }
    }
    
    connectedCallback() {
        actId({})
            .then((result) => {
                this.myRecordId = result;
            }).catch((err) => {
                console.log('error in fetching account ID ');
            });
    }

    handleCancel(event) {
        if (event.detail.canceled) {
            this.action2 = false;
            this.isModalOpenAction = false;
            document.body.style.position = '';
            document.body.style.overflow = '';
        }
    }

    handleClick() {
        this.isLoading = true;
        wraprInfo({
            "actId": this.myRecordId
        })
            .then((result) => {
                console.log('wrpper info : ', JSON.stringify(result));
                this.wrapper = result;
                this.action2 = true;
                this.isModalOpenAction = true;
                // document.body.style.position = 'fixed';
                document.body.style.overflow = 'hidden';
                this.isLoading = false;
            }).catch((error) => {
                console.log('Error in Wrapper : ', error.message);
            });

        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/newclaim'
            }
        });
    }

    closeActionModal() {
        this.isModalOpenAction = false;
        this.action2 = false;
        document.body.style.position = '';
        document.body.style.overflow = '';
    }    
}