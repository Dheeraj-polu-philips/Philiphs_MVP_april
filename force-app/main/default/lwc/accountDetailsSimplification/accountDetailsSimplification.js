/***************************************************************************************************************************
Name: AccountDetailsSimplification
Copyright © Philips
============================================================================================================================
Purpose: This component is used to display Account information on Case Page & Chat Transcript Page & Messaging Session Page
============================================================================================================================
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula       19/02/2024      Initial Creation (US-3008500)
 
***************************************************************************************************************************/

import { LightningElement, api, wire, track } from 'lwc';
import {subscribe,MessageContext} from 'lightning/messageService';
import ACCOUNT_CHANGE_MESSAGE_CHANNEL from '@salesforce/messageChannel/AccountChangeMessageChannel__c';
import { NavigationMixin } from 'lightning/navigation';
import { getRecordNotifyChange } from "lightning/uiRecordApi";
import { refreshApex } from '@salesforce/apex';
import getAccount from '@salesforce/apex/B2C_AccountController.getAccount';
import getAccountRecord from '@salesforce/apex/B2C_AccountController.getAccountRecord';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import PHONE_FIELD from '@salesforce/schema/Account.PersonMobilePhone';
import COUNTRY_FIELD from '@salesforce/schema/Account.PersonOtherCountry';
import EMAIL_FIELD from '@salesforce/schema/Account.PersonEmail';
import PER_FIELD from '@salesforce/schema/Account.Permission_Granted__c';
import LANGUAGE_FIELD from '@salesforce/schema/Account.Language__c';
import FRAUD_FIELD from '@salesforce/schema/Account.IsFraudConsumer__c';
import OTHEREMAIL_FIELD from '@salesforce/schema/Account.Other_Email__c';
import HOMEPHONE_FIELD from '@salesforce/schema/Account.PersonHomePhone';
import NPSSCORE_FIELD from '@salesforce/schema/Account.B2C_NPS_Score__c';
export default class AccountDetailsSimplification  extends NavigationMixin(LightningElement){
  fields = [PHONE_FIELD, HOMEPHONE_FIELD, COUNTRY_FIELD, PER_FIELD, EMAIL_FIELD,LANGUAGE_FIELD,OTHEREMAIL_FIELD, FRAUD_FIELD]; //added NPSSCORE_FIELD field as part of US-3182585
    @api recordId;
    @api objectApiName;
    accountRecord;
    showMyPhilipsAsset = false;
    data=[];
    @track openModall;
    @api accountId;
    caseId;
    @track fullName;
    createAccount = false;
    sal;
    country;
    language;
    fraudCust;
    phone;
    email;
    permissionGranted;
    gender
    @track isMale = true;
    showCreateAccount=false;
    showHybrisComponent = false;
    showCreateAsset = false;
    showCreateAssetButton = false;
    error;
    showSpinner = true;
    wiredAccountResults;
    openAccountScreen = false;
    showAccEditForm = false;
    @track showIcon = false;
    hideSearch_CreateAcc = false;
    showHybrisLink = false;
    showAssetLink = false;
    changeAccount = false;
    npsScore;
    accURL;
    accountCountry;
    inputString;
    showInputError = false;
    @api createaccTab='testtabjanrain';

    @wire(MessageContext)
    messageContext;

    connectedCallback() {
      this.subscribeToMessageChannel();
      console.log(' loading connected call back');
      this.showCreateAssetButton = (this.objectApiName == 'Case') ? true : false;
    }

    renderedCallback(){
      const linkElement = this.template.querySelector('.account-link');
      if(linkElement){
        linkElement.removeEventListener('click', this.navigateToViewAccountPage);
        linkElement.addEventListener('click', this.navigateToViewAccountPage);
      }
      
    }

  //Calling Apex method to get account Id based on object name & record id
  @wire(getAccount, {recordId: '$recordId', objectApiName:'$objectApiName'})
  wiredAccount(result) {
    this.wiredAccountResults = result;
    if (result.data) {
      this.data = result.data;
      this.accountId = this.data.accRecId;
      this.accURL = '/'+this.accountId;
      this.showCreateAccount=false;
      this.showSpinner = false;
      this.caseId = this.data.caseRecId;
      if(this.accountId === null || this.accountId === '' || this.accountId == undefined){
          this.showCreateAccount=true;
          this.openAccountScreen=false;
        }
        //Conditionally displaying Hybris Order & Asset Details links based on Case Domain (US-3126739)
        if(this.data.caseDomain === 'ONLINE SHOP' || this.data.caseDomain === 'Subscription' || this.data.caseDomain === 'MyShop' || this.data.caseDomain === 'Dealer'){
          this.showHybrisLink = true;
          this.showAssetLink = (this.accountId === null || this.accountId === '' || this.accountId == undefined)?false:true;
        }
        else if(this.data.caseDomain === 'CARE'){
          this.showAssetLink = (this.accountId === null || this.accountId === '' || this.accountId == undefined)?false:true;
          this.showHybrisLink = true;
        }
        else{
          this.showHybrisLink = false;
          this.showAssetLink = (this.accountId === null || this.accountId === '' || this.accountId == undefined)?false:true;
        }
      this.error = undefined;
    } else if (result.error) {
      this.error = result.error;
      this.data = undefined;
    }
  }

// Calling apex method to get the account information based on account Id
  @wire(getAccountRecord, {accId:'$accountId'})
  wiredAccountData(result){
    this.wiredUpdateAccResults = result;
    if(result.data){
      this.accountRecord = result.data;
        this.fullName = (typeof(this.accountRecord.Salutation) !== "undefined") ? (this.accountRecord.Salutation+' '+this.accountRecord.Name) : this.accountRecord.Name;
        this.phone = this.accountRecord.Phone;
        this.email = this.accountRecord.PersonEmail;
        this.permissionGranted = this.accountRecord.Permission_Granted__c;
        this.gender = this.accountRecord.Gender__c;
        this.country = this.accountRecord.PersonOtherCountry;
        this.language = this.accountRecord.Language__c;
        this.fraudCust = this.accountRecord.IsFraudConsumer__c;
        if(this.gender == 'Female'){
          this.isMale = false;
        }
        else{
          this.isMale = true;
        }
        this.showIcon = true;
        this.error = undefined;
    }
    else if (result.error) {
      this.error = error;
      this.data = undefined;
    }
    
  }
    //Subscribing to message channel to refresh account information
    subscribeToMessageChannel(){
      this.subscription=subscribe(
        this.messageContext,
        ACCOUNT_CHANGE_MESSAGE_CHANNEL,
        ()=>{
          this.handleMessage();
          this.handleAccUpdateClose();//added by nithin
        }
      );
    }
    //refreshing account information
    handleMessage(){
      setTimeout(()=>{
          return refreshApex(this.wiredAccountResults);
      },500)
    }

    handleHybrisClick(){
     
      this.showHybrisComponent = true;
    }
    handleAssetClick(){
      this.showMyPhilipsAsset = true;
    }
    
    handlerClose(event){
      this.showHybrisComponent = event.detail;
      getRecordNotifyChange([{ recordId: this.recordId }]);
      setTimeout(()=>{
          return refreshApex(this.wiredAccountResults);
      },500)
    }

    handleCloseAssetModel(event){
        this.showMyPhilipsAsset = event.detail;
        
        getRecordNotifyChange([{ recordId: this.recordId }]);
    }
   
    navigateToViewAccountPage = (event) =>{
      console.log('clicked on account Name');
      const accId = event.target.getAttribute('data-id');
      this[NavigationMixin.Navigate]({
          type: 'standard__recordPage',
          attributes: {
              recordId: accId,
              objectApiName: 'Account',
              actionName: 'view'
          },
      });
  }

  handleClose(event){
    this.createAccount = event.detail;
    getRecordNotifyChange([{ recordId: this.recordId }]);
  }

  openCreateAccount(){
    this.createAccount = true;
  } 
  
  openAccount(){
      this.openAccountScreen = true;
          
    }

  handleAccCreationClose(event){
      this.openAccountScreen = false;
      this.showAccEditForm = false;
      this.changeAccount = false;
      getRecordNotifyChange([{ recordId: this.recordId }]);
      setTimeout(()=>{
          return refreshApex(this.wiredAccountResults);
      },500)
    }

    handleEdit(event){
      this.showAccEditForm = true;
    }
    handleChangeAccount(){
      this.changeAccount = true;
    }

    handleAccUpdateClose(){
      this.showAccEditForm = false;
      getRecordNotifyChange([{recordId: this.accountId}]);
      return refreshApex(this.wiredUpdateAccResults);
     
    }

  // Created this method as part of US-3213798
  handleSubmit(event){
    
    event.preventDefault(); // stop the form from submitting
    const fields = event.detail.fields;
    this.accountCountry = (fields.PersonOtherCountry == '' )? null:fields.PersonOtherCountry;
    this.country = (typeof(this.country) !== "undefined") ? this.country:null;
      if(this.accountCountry !== this.country){
        const evt = new ShowToastEvent({
          title: 'Error',
          message: 'To update Home Country please use the address validation or edit Account.',
          variant: 'error',
      });
      this.dispatchEvent(evt);
    }
    else{
      this.template.querySelector('lightning-record-form').submit(fields);
    }
    
  }
  //added as part of US-3288244
  handleSearchInput(event){
    this.inputString = event.target.value;
  }
  handleEnter(event){
    if(event.key === 'Enter'){
      this.showAccount();
    }
  }
  showAccount(event){
    var phonePattern = '^[0-9+-]+$';
    var emailRegex = '^[a-zA-Z0-9._|\\\\%#~`=?&/$^*!}{+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}$';
    if(this.inputString === null || this.inputString === undefined || this.inputString === ''){
        this.showInputError = true;
    }
    else if(this.inputString.includes('@') ){
      if(this.inputString.match(emailRegex)) {
        this.showInputError = false;
        this.openAccountScreen = true;
      }
      else{
        this.showInputError = true;
        this.openAccountScreen = false;
      }
    }
    else if(this.inputString.match(phonePattern)){
      this.showInputError = false;
      this.openAccountScreen = true;
    }
    else{
      this.showInputError = true;
      this.openAccountScreen = false;
    }
  }
    
}