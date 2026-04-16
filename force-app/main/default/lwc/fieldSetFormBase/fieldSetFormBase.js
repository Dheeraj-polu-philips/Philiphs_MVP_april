/**
 * Created by jevgenisa on 23.07.2021.
 */
import { LightningElement, wire, track, api } from 'lwc';
import getFieldsLayout from '@salesforce/apex/AuraCustomFormController.getFieldsLayout';
import formFactorPropertyName from '@salesforce/client/formFactor';

class FieldSetFormBase extends LightningElement{
    @api
    objectApiName;

    @api
    recordId;

    @track sectionDefinitions;
    @track activeSections=[];

    get isCreateForm(){
        return !this.recordId;
    }

    @wire(getFieldsLayout, {objType: '$objectApiName', isCreate: '$isCreateForm'})
    setSectionDefinitions({data, error}){
        if(data){
            const dataCopy=JSON.parse(JSON.stringify(data));
            this.activeSections=dataCopy.map(sd=>sd.name);
            this.sectionDefinitions=dataCopy.sort((a, b) => a.orderNumber - b.orderNumber);
        }
        else
            console.log(error);
    }

    get columnStyle(){
        return (formFactorPropertyName==='Small') ? "slds-col--padded slds-size_1-of-1" : "slds-col--padded slds-size_1-of-2";
    }

    get columnsNumber(){
        return (formFactorPropertyName==='Small') ? 1 : 2;
    }
    get formReady(){
        return this.sectionDefinitions;
    }
}

export { FieldSetFormBase }