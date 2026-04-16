import { LightningElement,track } from 'lwc';
import fetchContactUsData from '@salesforce/apex/WC_claimscreen_utlityClass.fetchContactUsData';
import Contact_Us from '@salesforce/label/c.Contact_Us';
import Contact_Us_Text from '@salesforce/label/c.Contact_Us_Text';
export default class WC_Community_Contact_Us extends LightningElement {
    label ={
        Contact_Us : Contact_Us,
        Contact_Us_Text : Contact_Us_Text
    }
    @track contactList = [];
    connectedCallback() {
        fetchContactUsData({})
            .then((result) => {
                console.log('Contact US ', result.length);
                console.log(JSON.stringify(result));
                this.contactList = result;
            }).catch((err) => {
                console.log('Error : Contact US ');
            });
    }
}