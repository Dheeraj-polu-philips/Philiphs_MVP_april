import { LightningElement, api, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getRecord } from 'lightning/uiRecordApi';
import CASE_OBJECT from '@salesforce/schema/Case';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import customFieldApiNames from '@salesforce/apex/B2C_CaseDetailsServiceClass.getCaseFieldApiNames';
import {publish,MessageContext} from 'lightning/messageService';
import ACCOUNT_CHANGE_MESSAGE_CHANNEL from '@salesforce/messageChannel/AccountChangeMessageChannel__c';

const FIELDS = ['Case.Account.RecordType.Name','Case.Account.PersonOtherPostalCode','Case.Account.BillingPostalCode','Case.Product__c','Case.Product__r.Name'];

export default class B2CCaseWOCmp extends NavigationMixin(LightningElement) {

    @api recordId;
    @api objectApiName; 
    @api recordTypeId;
    @api showPinCodeMatcher;
    @api magCode;
    @api pinCode;
    @track isreadonly =false;
    @track woInfoAPIFields;
    @track woSettlementAPIFields;    
    @track replaceAPIFields;
    @track isEditMode=false;
    @track showSpinner = true;
    @track showSpinneronedit = true;
    @track errorMessaage='';
    @track messageError = ''; 
    @track customIcon = false;
    @track showerrorMsgPopup = true;
    @track errorFields = [];   
    activeSections = ['woInfo','woSettlement', 'ROInfo'];
    caseProductVal;
    accountRecTypeName;
    personOtherPostalCodeVal;
    billingPostalCodeVal;

    @wire(customFieldApiNames, {sObjectName: 'Case', currentPath: 'WO'})
    daysHours({ error, data }) {
        this.isLoaded = true;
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
            this.woInfoAPIFields = data.woInfoAPIFields;
            this.woSettlementAPIFields = data.woSettlementAPIFields;  
            this.replaceAPIFields = data.replaceAPIFields;          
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
            detail: { sectionname: "WO", isitEditMode: this.isEditMode }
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
            detail: { sectionname: "WO", isitEditMode: this.isEditMode }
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
        this.showerrorMsgPopup = !this.showerrorMsgPopup;        
     }

    get pinCodeMatcherNavigate() {
        let modelStr = 'model=';
        let pincodeStr = 'pincode=';
        let urlVal = 'https://www.atyourservice.philips.com/Pages/AYSRMS/PostalCodeMapping/?';
        //model=&pincode=
        if(this.caseProductVal){
            const encodedProdString = encodeURIComponent(this.caseProductVal);
            modelStr = modelStr+encodedProdString;
        }
        if(this.accountRecTypeName == 'Person Account'){
            if(this.personOtherPostalCodeVal){
                pincodeStr = pincodeStr+this.personOtherPostalCodeVal;
            }
        }else if(this.billingPostalCodeVal){
            pincodeStr = pincodeStr+this.billingPostalCodeVal;
        }
        urlVal = urlVal+modelStr+'&'+pincodeStr;
        return urlVal;
        
      }

     @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
     wiredCaseData({ error, data }) {
         if (error) {
            this.caseProductVal = null;
            this.accountRecTypeName = null;
            this.personOtherPostalCodeVal = null;
            this.billingPostalCodeVal = null;
            console.log('Error-->',error);
         } else if (data) {            
            if(data.fields?.Product__r?.displayValue){
                this.caseProductVal = data.fields.Product__r.displayValue;
            }else{
                this.caseProductVal = null;
            }

            if(data.fields?.Account?.value?.fields){
                let objValFields = data.fields.Account.value.fields;
                if(objValFields.RecordType.displayValue){
                    this.accountRecTypeName = objValFields.RecordType.displayValue;
                }
                if(objValFields.PersonOtherPostalCode.value){
                    this.personOtherPostalCodeVal = objValFields.PersonOtherPostalCode.value;
                }
                if(objValFields.BillingPostalCode.value){
                    this.billingPostalCodeVal = objValFields.BillingPostalCode.value;
                }
            }else{
                this.accountRecTypeName = null;
                this.personOtherPostalCodeVal = null;
                this.billingPostalCodeVal = null;
            }
 
         }
     }
}