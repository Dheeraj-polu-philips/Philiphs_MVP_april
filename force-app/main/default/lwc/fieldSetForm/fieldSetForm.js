/**
 * Created by jevgenisa on 23.07.2021.
 */

import { LightningElement, wire, track, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import {refreshApex} from '@salesforce/apex';
import { FieldSetFormBase } from 'c/fieldSetFormBase';

import cancel from '@salesforce/label/c.CASE_ACCOUNT_FORM_CANCEL';
import save from '@salesforce/label/c.CASE_ACCOUNT_FORM_SAVE';

export default class FieldSetForm extends FieldSetFormBase{
    @api defaultFields={};

    setDefaultFields(){
        if (!this.defaultFields)
            return;
        Object.keys(this.defaultFields).forEach(k=>{
           const field =this.template.querySelector('[data-id="'+k+'"]');
           if (field)
                field.value=this.defaultFields[k];
        });
    }

    label = {
        cancel,
        save,
    };

    @api
    cancelSubmission(){
        this.showLoading=false;
    }

    @api
    showLoading=false;

    cancel(event){
        event.preventDefault();
        this.dispatchEvent(new CustomEvent('formclose'));
    }

    handleSuccess(event){
        event.preventDefault();
        this.dispatchEvent(new CustomEvent('formclose', { detail: event.detail }));
    }

    handleError(event){
        this.showLoading=false;
    }

    handleSubmit(event){
        event.preventDefault();
        this.showLoading=true;
        this.dispatchEvent(new CustomEvent('formsubmit', { detail: {
            fields: event.detail.fields,
            form: this.template.querySelector('lightning-record-edit-form')
        } }));
    }

    handleFieldOnChange(event){
        /* Might be added in future
        this.dispatchEvent(new CustomEvent('field-change', { detail: {
            field: event.detail.value
        } }));
        */
    }
}