/****************************************************************************************************************************
Name: B2cPhilipsOrderLwc
Copyright © Philips
============================================================================================================================
Purpose: This component is used to display Asset details information on Case Page & Account page
============================================================================================================================
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Naresh                  11/03/2024          Initial Creation 
 
****************************************************************************************************************************/

import { LightningElement, api, wire, track } from 'lwc';
import { NavigationMixin } from "lightning/navigation";
import { getRecord, getFieldValue , getRecordNotifyChange } from "lightning/uiRecordApi";
import PER_EMAIL from "@salesforce/schema/Account.PersonEmail";
import getProductRecord from '@salesforce/apex/B2C_AccountController.getProductRecord';
import { refreshApex } from '@salesforce/apex';

export default class B2cPhilipsOrderLwc extends LightningElement {
    @api recordId;
    @api email;
    @api phone;
    @api objectApiName;
    @api caseId;    
    @api accountId; 
    @api wrapperData = [];
    @api actionName;
    @api showCreateAccount;
    @api searchHybrisTab = false;
    showHybrisOrder = false;
    @api searchHybrisModel = false;
    @track completedLoading = false;
    standardQuickAction = false;
    @track headerVal='Hybris Order';
    createCase = false;
    prodRec;
    showModel= false;
    country;
    @api selectedProduct = [];
    @track hybrisOrderInfo = {Order_Number1__c: null, Detailed_Order_Status__c:null, Delivery_Address__c:null, Site__c:null, Store__c:null, Tracking_Ids__c:null};
    @api showPopup = false;
    isitJanrain =false;
    isitAccount =false;
    isitAssert  = false;
    @api editAccount;
    header= '';
    @api inputString;
    connectedCallback() {
        setTimeout(() => { 
            console.log('Wrapper Data - '+this.wrapperData);
                if(this.actionName == 'Asset'){
                    this.isitAssert = true;
                    this.isitJanrain = false;
                    this.isitAccount = false;
                    this.header = 'Asset Details'
                } else if(this.actionName == 'Janrain' ){
                    this.isitAssert = false;
                    this.isitJanrain = true;
                    this.isitAccount = false;
                    this.header = 'Search & Create Account';
                }else if(this.actionName == 'Account'){
                    this.isitAssert = false;
                    this.isitJanrain = false;
                    this.isitAccount = true;
                    this.header = 'Search & Create Account';
                }
                else if(this.actionName == 'EditAccount'){
                    console.log('Account Id in Philips Order LWC @@@ '+this.accountId);
                    this.isitAssert = false;
                    this.isitJanrain = false;
                    this.isitAccount = false;
                    this.editAccount =  true;
                    this.header = 'Edit Account';
                }


                if(this.recordId){
                    if(this.objectApiName == 'Account'){
                    this.searchHybrisTab = true;
                    this.showHybrisOrder = true;
                    
                }
                else{
                    this.searchHybrisModel = true;
                    this.showPopup = true;
                }
                }
                else{
                    this.searchHybrisModel = true;
                    this.showPopup = true;
                }
          }, 1000);  
        
    }

    handlerClose(event){
      const selectedEvent = new CustomEvent("closewindow", { detail: event.detail });
        // Dispatches the event.
        this.dispatchEvent(selectedEvent);
        this.showPopup = false;
    }
    closeModal(){
        this.showPopup = false;
        this.createCase = false;
        this.showHybrisOrder = true;
        console.log('Close Model Called @@@ '+this.showModel);
       const selectedEvent = new CustomEvent("closewindow", { detail: false });
        // Dispatches the event.
        this.dispatchEvent(selectedEvent);        
   }
    
    handleraccountClose(event){
      this.showHybrisComponent = event.detail;
      getRecordNotifyChange([{ recordId: this.recordId }]);
      setTimeout(()=>{
          return refreshApex(this.wiredAccountResults);
      },500)
      const selectedEvent = new CustomEvent("closewindow", { detail: false });
        // Dispatches the event.
        this.dispatchEvent(selectedEvent); 
    }
    
   
}