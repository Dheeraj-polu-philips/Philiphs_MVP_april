import { LightningElement, api, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import CASE_OBJECT from '@salesforce/schema/Case';
import customFieldApiNames from '@salesforce/apex/B2C_CaseDetailsServiceClass.getCaseFieldApiNames';
import {publish,MessageContext} from 'lightning/messageService';
import ACCOUNT_CHANGE_MESSAGE_CHANNEL from '@salesforce/messageChannel/AccountChangeMessageChannel__c';

export default class B2CCaseProductCmp extends NavigationMixin(LightningElement) {

    @api recordId;
    @api objectApiName; 
    @api recordTypeId;
    @track isreadonly =false;
    @track prodInfoAPIFields;
    @track prodFinicialAPIFields;
    @track supportAPIFields    
    @track isEditMode=false;
    @track showSpinner = true;
    @track showSpinneronedit = true;
    @track errorMessaage='';
    @track messageError = '';
    @track customIcon = false;
    @track showerrorMsgPopup = true;
    @track errorFields = [];    
    @track showFinancialDetails = false;
    activeSections = ['prodInfo','prodFinicialStructure', 'supDetails'];

    @wire(customFieldApiNames, {sObjectName: 'Case', currentPath: 'Product'})
    daysHours({ error, data }) {
        this.isLoaded = true;
        this.showFinancialDetails = false;
        if (error) {
            this.showSpinner = false;
            let message = "Unknown error";
            if (Array.isArray(error.body)) {
                message = error.body.map((e) => e.message).join(", ");
            } else if (typeof error.body.message === "string") {
                message = error.body.message;
            }
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Error loading in details",
                    message,
                    variant: "error",
                }),
            );
        } else if (data) {                        
            this.prodInfoAPIFields = data.prodInfoAPIFields;
            this.prodFinicialAPIFields = data.prodFinicialAPIFields;             
            this.showFinancialDetails = (this.prodFinicialAPIFields.length === 0) ? false:true;                        
            this.supportAPIFields = data.supportAPIFields;
            this.showSpinner = false;
        }
    }
    
    @wire(MessageContext)
    messageContext;

    handleEdit() {
        this.showSpinner = true;
        this.isEditMode = !this.isEditMode;          
        this.showSpinner = false;      
        this.showSpinneronedit = true;
        this.customIcon = false;
        // dispatch custom event to parent to check is it it edit mode
        const selectedEvent = new CustomEvent("showwarningonedit", {
            detail: { sectionname: "Product", isitEditMode: this.isEditMode }
        });                 
        this.dispatchEvent(selectedEvent);
    }

    handleLoad(event){                
        this.showSpinneronedit = false;
    }

    
    handleSubmit(event){
        this.showSpinneronedit = true;        
    }

    handleError(event) {                                                        
        this.errorFields = [];        
        if (Object.entries(event.detail.output.fieldErrors).length !== 0) {
            this.messageError = 'Review the following fields';
            for(let i=1; i<=Object.entries(event.detail.output.fieldErrors).length; i++){
                const getField = Object.keys(event.detail.output.fieldErrors)[i-1];                                        
                this.errorFields.push(
                    {"fieldLabel":event.detail.output.fieldErrors[getField][0].fieldLabel,
                     "fieldAPIName":getField}
                    );
            }                
        }
        else {
            this.messageError = event.detail.message + "\n" +event.detail.detail;            
        }        
        this.showSpinneronedit = false;
        this.customIcon = true;
        this.showerrorMsgPopup = true;

    }

    handleSucess(event){                        
        const payload = { recordId: this.recordId };
        publish(this.messageContext,ACCOUNT_CHANGE_MESSAGE_CHANNEL,payload);
        /*
        this.isEditMode = !this.isEditMode;        
        this.showSpinner = false;     
        this.showSpinneronedit = false;   
        // dispatch custom event to parent
        const selectedEvent = new CustomEvent("showwarningonedit", {
            detail: { sectionname: "Product", isitEditMode: this.isEditMode }
        });                 
        this.dispatchEvent(selectedEvent);
        
        */
        this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
                actionName: 'view',
                recordId: this.recordId
            }
        }, true);
    }

    hideerrorMsg(){
        this.showerrorMsgPopup = !this.showerrorMsgPopup;                
    }
   
     handlefocus(event){                
        let myFocussedLink  = event.target.name;        
        let elem = this.template.querySelector('[data-id="' +myFocussedLink+ '"]');        
        let elemtemp = elem;        
        if(elemtemp =!null && elemtemp !=undefined){            
            setTimeout(() => elem.focus());
        }        
        this.showerrorMsgPopup = !this.showerrorMsgPopup;        
     }

}