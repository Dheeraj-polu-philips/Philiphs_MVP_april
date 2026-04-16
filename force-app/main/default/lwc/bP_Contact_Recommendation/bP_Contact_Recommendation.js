import { LightningElement,track, api,wire } from 'lwc';
import { updateRecord } from 'lightning/uiRecordApi';
import Contact_OBJECT from '@salesforce/schema/Contact';
import Sonicar_FIELD from '@salesforce/schema/Contact.BP_Sonicare__c';
import Oral_FIELD from '@salesforce/schema/Contact.BP_Oral_B__c';
import Others_FIELD from '@salesforce/schema/Contact.BP_Others__c';
import REC_FIELD from '@salesforce/schema/Contact.BP_Recommendation_Date__c';

 import Sonicare_FIELD from '@salesforce/schema/Contact.BP_SonyCare__c';  //number
 import Orale_FIELD from '@salesforce/schema/Contact.BP_Oral__c';
 import Otherse_FIELD from '@salesforce/schema/Contact.BP_Other__c';

import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import {CurrentPageReference} from 'lightning/navigation';
import { NavigationMixin } from 'lightning/navigation';
import { notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';

export default class DP_Contact_Recommendation extends NavigationMixin(LightningElement) {
    @api recordId ;
    @track products = [
        { id: 1, name: 'Sonicare', recommendation: '0'},
        { id: 2, name: 'Oral-B', recommendation: '0' },
        { id: 3, name: 'Others', recommendation: '0' },
    ];

    recommendationOptions = [
        { label: '0', value: '0' },
        { label: '1', value: '1' },
        { label: '2', value: '2' },
        { label: '3', value: '3' },
        { label: '4', value: '4' },
        { label: '5', value: '5' },
        { label: '6', value: '6' },
        { label: '7', value: '7' },    
        { label: '8', value: '8' },
        { label: '9', value: '9' },
        { label: '10', value: '10' },
        { label: 'More than 10', value: '11' },
    ];
    @wire(CurrentPageReference)
getStateParameters(currentPageReference) {
    if (currentPageReference) {
        this.recordId = currentPageReference.state.recordId;
    }
}

    handleRecommendationChange(event) {
        console.log('++');
        const recordId = event.target.dataset.id;
        const value = event.target.value;
        console.log(recordId,'+',value);
        this.products = this.products.map(product => {
            console.log(recordId,product.id);
            if (product.id == recordId) {
                return { ...product, recommendation: value };
            }
            return product;
        });
    }

    handleSave() {

        console.log('this.products',this.products);
        
        const today = new Date(); 
        const day = String(today.getDate()).padStart(2, '0'); 
        const month = String(today.getMonth() + 1).padStart(2, '0');
        const year = today.getFullYear(); 
        let currentDate = `${year}-${month}-${day}`;

            const fields = {};
            fields[Sonicar_FIELD.fieldApiName] = this.getRecommendationLevel(this.products[0].recommendation);
            fields[Oral_FIELD.fieldApiName] =  this.getRecommendationLevel(this.products[1].recommendation);
            fields[Others_FIELD.fieldApiName] = this.getRecommendationLevel(this.products[2].recommendation);
             fields[Sonicare_FIELD.fieldApiName] = this.products[0].recommendation;
            fields[Orale_FIELD.fieldApiName] =this.products[1].recommendation;
            fields[Otherse_FIELD.fieldApiName] =this.products[2].recommendation;

            fields[REC_FIELD.fieldApiName] = currentDate;

            fields.Id = this.recordId;

            const recordInput = { fields };
            updateRecord(recordInput)
                .then((result) => {
                    console.log('result',result);
                    const evt = new ShowToastEvent({
                        title: 'Toast Success',
                        message: ' sucessfully updated records',
                        variant: 'success',
                        mode: 'dismissable'
                    });
                     notifyRecordUpdateAvailable([{recordId: this.recordId}]);
                    this.dispatchEvent(evt)
                    this.dispatchEvent(new CloseActionScreenEvent());
                })

                .catch(error => {
                    console.log('error',error);
                });
    }
    getRecommendationLevel(value) {
        if (value < 1) {
            return 'Not Recommended'; // (0)
        }
        // alert(value)
        if (value >= 1 && value < 6) {
            return 'Low'; //(1 to 2)
        } else if (value >= 6 && value <= 10) {
            return 'Medium'; // (3 to 5)
        } else {
            return 'High';// (above 5)
        }
    }

}