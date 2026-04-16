import { LightningElement,track,wire } from 'lwc';
import getPicklistLabel from '@salesforce/apex/WC_ClaimSearchButtonController.getPicklistLabel';
export default class Wc_SparePartFlextronics extends LightningElement {
    @track url = 'https://www.issa.philips.com/issaorderportal/';
    @track issalabel;

    handleClick(){
        window.open(this.url);
    }

    @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Buttons__c', picklistValues: ['SPOISSA','ER'] })
        wiredSectionLabels({ error, data }) {
            if (data) {
                this.issalabel = data['SPOISSA'];
                console.log('flexlabel: ' + this.issalabel);
            } else if (error) {
                console.error('Error:', error);
            }
        }

}