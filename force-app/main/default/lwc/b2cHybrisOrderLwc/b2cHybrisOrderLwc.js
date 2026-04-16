/***************************************************************************************************************************
Name: B2cHybrisOrderLwc
Copyright © Philips
============================================================================================================================
Purpose: This component is used to display Hybris Order information on Case Page & Account page
============================================================================================================================
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula       19/02/2024          Initial Creation 
 
***************************************************************************************************************************/

import { LightningElement, api, wire, track } from 'lwc';
import { NavigationMixin } from "lightning/navigation";
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import PER_EMAIL from "@salesforce/schema/Account.PersonEmail";
import getProductRecord from '@salesforce/apex/B2C_AccountController.getProductRecord';

const fields = [PER_EMAIL];



export default class B2cHybrisOrderLwc extends NavigationMixin(LightningElement) {
    @api recordId;
    @api email;
    @api phone;
    @api objectApiName;
    @api caseId;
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
          
    connectedCallback() {
        setTimeout(() => { 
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


    @wire(getRecord, { recordId: "$recordId", fields })
    account;

    get emailValue() {
    return getFieldValue(this.account.data, PER_EMAIL);
    
    }

    //getting product data when user click on Create case and associate button
    createCaseMethod(event) {
        this.selectedProduct = event.detail.product;
        this.country = event.detail.country;
        this.hybrisOrderInfo = {Order_Number1__c: event.detail.ordernumber, Detailed_Order_Status__c:event.detail.orderstatus, Delivery_Address__c:event.detail.hybrisAddress, Site__c:event.detail.site, Store__c:event.detail.store, Tracking_Ids__c:event.detail.prodTrack};
        this.selectedProdName = this.selectedProduct[0].prodName;
        this.getProductData(this.selectedProdName);
        
    }

// fetching product information based on country and name
    getProductData(name){
        getProductRecord({productName:name})
        .then((result) => {
            this.prodRec = result;
            console.log('Product Rec - '+JSON.stringify(this.prodRec));
            //this.headerVal = 'Create Case';
            //this.createCase = true;
            //this.showHybrisOrder = false;
        })
        .catch((error) => {
            this.error = error;
            this.prodRec = undefined;
        }).finally(() => {
            this.navigateToCreateCase();
        });
    }

    navigateToCreateCase(){
        let componentDef = {
            componentDef: "c:b2cCreateForm",
            attributes: {
                productDetail: this.prodRec,
                hybrisCase : true,
                pageRefId : this.recordId,
                hybrisOrderInfo : this.hybrisOrderInfo
            }
        };
        // Encode the componentDefinition JS object to Base64 format to make it url addressable
        let encodedComponentDef = btoa(JSON.stringify(componentDef));
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/one/one.app#' + encodedComponentDef
            }
        });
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
  
}