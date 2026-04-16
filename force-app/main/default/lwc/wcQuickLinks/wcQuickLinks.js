import { LightningElement,wire } from 'lwc';
import getUserInfo  from '@salesforce/apex/WC_ServiceNetworkSupport.getProfileName';
import getMD5Hash from '@salesforce/apex/WC_ServiceNetworkSupport.getMD5Hash';
import getPicklistLabel from '@salesforce/apex/WC_ClaimSearchButtonController.getPicklistLabel';

export default class QuickLinks extends LightningElement {
    hashKey;
    // userTechProfileNameBoolean;
    error;
    servnDocLabel;

    connectedCallback(){
            this.fetchMD5Hash();
            //this.fetchUserProfileName(); 
    }

    // to get the label value for translation
    @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Buttons__c', picklistValues: ['SMD','ER'] })
    wiredSectionLabels({ error, data }) {
        if (data) {
            this.servnDocLabel = data['SMD'];
            console.log('servnDocLabel: ' + this.servnDocLabel);
        } else if (error) {
            console.error('Error:', error);
        }
    }

    // for navigating to URL
    handleClick(){
        window.open('https://www.p4c.philips.com/cgi-bin/set_scookie?h='+this.hashKey+'&link=https://www.p4c.philips.com/cgi-bin/cpproduct_selector.pl?slg=ENG');
    }
    // fetchUserProfileName(){
    //     getUserInfo().then(data => {
    //         this.userTechProfileNameBoolean = data; 
    //     });
    // }
    
    // // Define quick links with labels and URLs
    // links = [
    //     { id: '1', label: 'Spare Part Ordering - Flextronics', url: 'https://www.philipsservicepartseurope.com/PhilipsEsales/ccrz__CCSiteLogin?startURL=%2fPhilipsEsales%2fccrz__HomePage?isCSRFlow%3Dtrue%26portalUser%3D%26store%3DPhilipsEsales' },
    //     { id: '2', label: 'Spare Part Ordering - ISSA', url: 'https://www.issa.philips.com/issaorderportal/' }
    //     // Add more links as necessary
    // ];

    fetchMD5Hash(){
        getMD5Hash().then(data => {
            this.hashKey=data;
            console.log('hashKey --> '+this.hashKey); 
        });
    }

    // get p4SURL(){
    //     return 'https://www.p4c.philips.com/cgi-bin/set_scookie?h='+this.hashKey+'&link=https://www.p4c.philips.com/cgi-bin/cpproduct_selector.pl?slg=ENG';
    // }
}