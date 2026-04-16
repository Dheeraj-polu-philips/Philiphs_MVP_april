import { LightningElement,track,wire } from 'lwc';
import getPicklistLabel from '@salesforce/apex/WC_ClaimSearchButtonController.getPicklistLabel';
export default class Wc_SparePartFlextronics extends LightningElement {
    @track url = 'https://www.philipsservicepartseurope.com/PhilipsEsales/ccrz__CCSiteLogin?startURL=%2fPhilipsEsales%2fccrz__HomePage?isCSRFlow%3Dtrue%26portalUser%3D%26store%3DPhilipsEsales';
    @track flexlabel;

    handleClick(){
        window.open(this.url);
    }

    @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Buttons__c', picklistValues: ['SPOFlex','ER'] })
        wiredSectionLabels({ error, data }) {
            if (data) {
                this.flexlabel = data['SPOFlex'];
                console.log('flexlabel: ' + this.flexlabel);
            } else if (error) {
                console.error('Error:', error);
            }
        }

}