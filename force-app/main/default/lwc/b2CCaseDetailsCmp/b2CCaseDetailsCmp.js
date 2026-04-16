import { LightningElement, api, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import {publish,MessageContext} from 'lightning/messageService';
import ACCOUNT_CHANGE_MESSAGE_CHANNEL from '@salesforce/messageChannel/AccountChangeMessageChannel__c';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getRecord , getFieldValue } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import CASE_OBJECT from '@salesforce/schema/Case';
import customFieldApiNames from '@salesforce/apex/B2C_CaseDetailsServiceClass.getCaseFieldApiNames';
import ID_FIELD from '@salesforce/schema/Case.Id';
import CASEDOMAIN_FIELD from '@salesforce/schema/Case.Case_Domain__c';
import SYMPTOMCODEREQUIRED_FIELD from '@salesforce/schema/Case.Symptom_code_required__c';
import LightningConfirm from 'lightning/confirm';


const FIELDS = [ID_FIELD , CASEDOMAIN_FIELD , SYMPTOMCODEREQUIRED_FIELD ];    

export default class B2CCaseDetailsCmp extends NavigationMixin(LightningElement) {
    
    @api recordId;
    @api objectApiName; 
    @api recordTypeId;
    @api caseDomain;
    @api symptomCodeRequired;
    @track isreadonly =false;
    @track detailAPIFields;
    @track hybrisAPIFields;
    @track symptomAPIFields;
    @track ifuAPIFields;
    @track isEditMode=false;
    @track isnotEditMode=true;
    @track showSpinner = true;
    @track showSpinneronedit = true;
    @track errorMessaage='';
    @track messageError = '';
    @track showHybris = false;
    @track showsymptomCode = false;
    @track customIcon = false;
    @track showerrorMsgPopup = true;
    @track errorFields = [];    
    activeSections = ['CaseDeatails', 'symptomCode' , 'IFUDetails'];
    
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })                            
    wiredRecorddetails({ error, data }) {
        if (data) {
            this.record = data;
            this.error = undefined;            
            this.caseDomain = getFieldValue(data, CASEDOMAIN_FIELD); 
            this.symptomCodeRequired = getFieldValue(data, SYMPTOMCODEREQUIRED_FIELD);             
            if(this.symptomCodeRequired){
                this.showsymptomCode = true;                
            }else{                
                this.showsymptomCode = false;
            }            
        } else if (error) {
            this.error = error;
            this.record = undefined;
            console.log('error >>> ' + JSON.stringify(error));
            this.showSpinner = false;
        }
    } 

    @wire(customFieldApiNames, {sObjectName: 'Case', currentPath: 'Details'})
    daysHours({ error, data }) {
        this.isLoaded = true;
        if (error) {
            console.log('error while fetching fields--->');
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
            this.detailAPIFields = data.detailAPIFields;                        
            this.symptomAPIFields = data.symptomAPIFields;
            this.ifuAPIFields = data.ifuAPIFields;
            this.showSpinner = false;            
        }
    }
      
    handleEdit() {
        this.showSpinner = true;
        this.isEditMode = !this.isEditMode;          
        this.showSpinner = false;      
        this.showSpinneronedit = true;
        this.customIcon = false;                  
        // dispatch custom event to parent to check is it it edit mode
        const selectedEvent = new CustomEvent("showwarningonedit", {
            detail: { sectionname: "Details", isitEditMode: this.isEditMode }
        });                 
        this.dispatchEvent(selectedEvent);
                
    }

    // Publish message whenver there is Account changes so that Account inofrmation LWC component can be refreshed.

    @wire(MessageContext)
     messageContext;
    handleLoad(event){
        //publish(this.messageContext,ACCOUNT_CHANGE_MESSAGE_CHANNEL,{});         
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
        this.showSpinner = false;     
        this.showSpinneronedit = false;
        this.customIcon = true;
        this.showerrorMsgPopup = true;

    }
    
    handleSucess(event){    

        this.isEditMode = !this.isEditMode;
        const selectedEvent = new CustomEvent("showwarningonedit", {
            detail: { sectionname: "Details", isitEditMode: this.isEditMode }
        });                 
        this.dispatchEvent(selectedEvent); 
       
       /*
            const payload = { recordId: this.recordId };
            publish(this.messageContext,ACCOUNT_CHANGE_MESSAGE_CHANNEL,payload);
      */
       
        /*
        publish(this.messageContext,ACCOUNT_CHANGE_MESSAGE_CHANNEL,{}); 
        this.isEditMode = !this.isEditMode;        
        
        const message={
            lmsData:{
                value:this.recordId
            }
        };
        //publish event to refresh NBA component
        publish(this.messageContext, ACCOUNT_CHANGE_MESSAGE_CHANNEL, message);                

        this.showSpinner = false;     
        this.showSpinneronedit = false;           
        const selectedEvent = new CustomEvent("showwarningonedit", {
            detail: { sectionname: "Details", isitEditMode: this.isEditMode }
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

    get showIfuDetails(){
        return (this.caseDomain == 'IFU');
    }

    get showActiveSections(){
        if(this.caseDomain == 'IFU'){
            return ['IFUDetails'];
        }else{
            return ['CaseDeatails', 'symptomCode'];
        }
    }
}