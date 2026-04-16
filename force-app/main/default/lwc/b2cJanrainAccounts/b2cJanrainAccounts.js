/***************************************************************************************************************************
Name: B2cJanrainAccounts
Copyright © Philips
============================================================================================================================
Purpose: This component is used to display JainRain Accounts and thier products
============================================================================================================================
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula       25/02/2024          Initial Creation 
1.2         Nithin Vemula       05/08/2024          Added email and phone check as part of US-3288244 
1.3         Nithin Vemula       20/08/2024          Added Permission Granted column in account search results (US-3329154)
1.4         Nithin Vemula       11/07/2025          Added logic to take janrain data using ITAAP endpoint. (US-3827844)
***************************************************************************************************************************/

import { LightningElement, wire, track, api } from 'lwc';
import getAccounts from '@salesforce/apex/B2C_AccountSearchControllerLtngNew1.getAccounts';
import createJanrainAccount from '@salesforce/apex/B2C_MyPhilipsAssets.createJanrainAccount';
import createJanrainAccountItaap from '@salesforce/apex/B2C_MyPhilipsAssetsITAAP.createJanrainAccount';
import updateSFAccountItapp from '@salesforce/apex/B2C_MyPhilipsAssetsITAAP.updateSFAccount';
import updateSFAccount from '@salesforce/apex/B2C_MyPhilipsAssets.updateSFAccount';
import assignAccountId from '@salesforce/apex/B2C_AccountController.assignAccountId';
import getSFAccountWithPhone from '@salesforce/apex/B2C_AccountController.getSFAccountWithPhone';
import checkEmail from '@salesforce/apex/B2C_Search_Hybris_Orders_Class.checkEmail';
import checkPhoneFormat from '@salesforce/apex/B2C_AccountController.checkPhoneFormat';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import getFieldLabel from '@salesforce/apex/WC_ProofOfPurchaseCallout.getFieldLabel';
import B2C_Run_Old_Janrain from '@salesforce/label/c.B2C_Run_Old_Janrain'; //Added Newlyly
import getAccessToken from '@salesforce/apex/WC_ProofOfPurchaseCallout.getAccessToken';
import getRecordValue from '@salesforce/apex/WC_ProofOfPurchaseCallout.getRecordValue';

const columns = [
    { label: 'Source', fieldName: 'Source' },
    { label: 'Name', fieldName: 'Name' },
    { label: 'Email', fieldName: 'PersonEmail' },
    { label: 'Country', fieldName: 'PersonOtherCountry' },
    { label: 'Phone', fieldName: 'PersonMobilePhone' },
    { label: 'Permission Granted', fieldName: 'Permission_Granted__c' },
    { label: 'Home Address', fieldName: 'PersonOtherAddress', wrapText: true},
];

const col = [
    { label: 'Source', fieldName: 'SourceJan' },
    {label: 'Name', fieldName: 'FullName360'}, 
    {label: 'Email', fieldName: 'email360'},
    {label: 'Country', fieldName: 'country360'},
    {label: 'Phone', fieldName: 'mobile360'},
    { label: 'Permission Granted', fieldName: 'PermissionGranted' },
    { label: 'Home Address', fieldName: 'Address', wrapText: true},
    
    ];

export default class B2cJanrainAccounts extends LightningElement {
    @track columns=columns;
    //@track col = col;
    @api recordId;
    @api objectApiName;
    @api wrapperData;
    janrainAccountData;
    @track janRainAccList = [];
    accountId;
    country;
    homeAddress2;
    assetId;
    homeAddress;
    sfAddress;
    caseId;
    casePhone = '';
    caseEmail = '';
    showAccButton = false;
    showAccountCreation = false;
    janPerGranted;
    error;
    @track preSelectedRows = [];
    @track preJanSelectedRows = [];
    @track activeSections = [];
    @track salesforceAccount = [];
    @track janrainAccount;
    showAccDataTable = false;
    showjanAccDataTable = false;
    showSpinner = false;
    showNoAccountError;
    @track janrinProducts;
    @track janData = [];
    @track data = [];
    showProdDataTable = false;
    //janUUID;
    showError = false;
    @track errorMessage;
    @track selectedSFAccount;
    showJanAccButton = false;
    emailValue;
    janEmail;
    validEmail = false;
    janPhone;
    showSelectOne = false;
    emailError;
    janRainString;
    showAccountDataTable = false;
    messageText;
    phoneValue;
    validPhone;
    urlId;
    @track consumerList = [];
    visibleRecords;
    isAvailable;
    SysDown = 'System is down. Please try later.';
    systemDown;
    @track consumerColumn = col;
    consumerAddress;
    consumer;
    janUUID;
    currentPageReference = null; 
    @api inputString;
    connectedCallback() {
        setTimeout(()=>{
            if(this.recordId && this.wrapperData){
                this.showSpinner = true;
                    this.accountId = this.wrapperData.accRecId;
                    this.caseId = this.wrapperData.caseRecId;
                    this.caseEmail =this.wrapperData.caseEmail;
                    this.casePhone = this.wrapperData.casePhone;
                    this.showSpinner =false;
                    this.activeSections = ['Search'];
                    this.phoneValue = this.casePhone;
                    // Added as part of US-3288244
                    if(this.inputString!=null && this.inputString !='' && this.inputString!=undefined){
                        if(this.inputString.includes('@')){
                            this.emailValue = this.inputString.trim();
                            this.casePhone = '';
                        }else{
                            this.casePhone = '';
                            this.phoneValue = this.inputString.trim();
                        }
                        this.handleSearch();
                    }
            }
        },1000)
    }

    /*This is used for getting the labels for translation*/
    @wire(getFieldLabel)
    wiredFieldlabel({
        error,
        data
    }) {
        
        if (data) {
            this.record = data;
            this.SearchF = this.record.SF;
            this.Search = this.record.Search;
            this.RegistrationDate = this.record.RD;
            this.email1 = this.record.Email;
            this.enterEmail = this.record.EE;
            this.SearchResults = this.record.SR;
            this.download = this.record.Download;
            this.ProductModel = this.record.PM;
            this.SerialNumber = this.record.SN;
            this.PurchaseDate = this.record.PD;
            this.ContractNumber = this.record.CN;
            this.Warrantyenddate = this.record.WED;
            this.ProofofPurchase = this.record.POP;
            this.NoProductsFound = this.record.NPF;
            this.searchMyPhilipsAssets = this.record.ESPA;
            this.Name = this.record.Name;
            this.mail = this.record.Email;
            this.mPhone = this.record['Mobile phone'];
            this.Addrss = this.record.Address;
            this.hPhone = this.record['Home phone'];
            this.lang = this.record.Language;
            this.pGrnated = this.record['Permission granted'];
            this.Src = this.record.Source;
            this.CustInfo = this.record.CInfo;
            this.AstInfo = this.record.AInfo;
            this.nRE = this.record.NonRegisteredEmail;
            //this.SysDown = this.Sdown;

            //using for new ITAAP endpoint
            if (B2C_Run_Old_Janrain && B2C_Run_Old_Janrain.toLowerCase() === 'yes') {
                this.consumerColumn = [
                  { label: this.Src, fieldName: 'source', type:'text', hideDefaultActions: 'true'},
                  { label: this.Name, fieldName: 'name', type:'text', hideDefaultActions: 'true' },
                  { label: this.mail, fieldName: 'emailAdd', type:'text', wrapText: true, hideDefaultActions: 'true'},
                  { label: 'Country', fieldName: 'country', type:'text', hideDefaultActions: 'true' },
                  { label: this.hPhone, fieldName: 'homePh', type:'text', hideDefaultActions: 'true'},
                  { label: this.pGrnated, fieldName: 'PermissionGranted', type:'text', hideDefaultActions: 'true'},
                  { label: this.Addrss, fieldName: 'FullAddress', type:'text', wrapText: true, typeAttributes: {rows:4, cols:30}, hideDefaultActions: 'true'}
                ];

            }
        }
      }


    handleEmailChange(event){
        let mail = event.target.value;
        this.emailValue = mail.trim();
    }

    handlePhoneChange(event){
        let phone = event.target.value;
        this.phoneValue = phone.trim();
    }

    //We need to update this method with ITAAP endpoint
    handleSearch(){
        this.showSpinner = true;
        if((this.emailValue === null || this.emailValue === undefined || this.emailValue === '') && 
        (this.phoneValue === null || this.phoneValue === undefined || this.phoneValue === '')){
            this.showSelectOne = true;
            this.emailError = 'Please enter email or phone';
            this.showSpinner = false;
        }
       
        else if(this.emailValue !== null && this.emailValue !== undefined && this.emailValue !== '') {
            checkEmail({emailCheck:this.emailValue})
            .then(result=>{
            this.validEmail = result;
            if(this.validEmail){
                this.showProdDataTable = false;
                this.showJanAccButton = false;
                this.showAccountCreation = false;
                //Searching Account In Janrain using ITAAP
                if (B2C_Run_Old_Janrain && B2C_Run_Old_Janrain.toLowerCase() === 'yes') {
                    console.log('calling ITAAP ACC | B2C_Run_Old_Janrain -> '+B2C_Run_Old_Janrain);
                    this.getItaapAccount(this.emailValue); 
                }
                //Searching Account In Janrain using old endpoint
                else{
                    console.log('calling old janrain ACC | B2C_Run_Old_Janrain -> '+B2C_Run_Old_Janrain);
                    this.getJanarinAccount(this.emailValue, '', 'false');
                }
            }
            else{
                this.showSpinner = false;
                this.showAccountDataTable = false;
                this.showProdDataTable = false;
                this.showAccountCreation = false;
                this.showjanAccDataTable = false;
                this.showSelectOne = true;
                this.emailError = 'Please enter valid email';
            }
            })
            .catch(error=>{
            this.showSpinner = false;
            console.error(error);
            })
        }
        else if(this.phoneValue !== null && this.phoneValue !== undefined && this.phoneValue !== ''){

            checkPhoneFormat({accphone:this.phoneValue})
            .then(result=>{
            this.validPhone = result;
            if(this.validPhone){
                this.showProdDataTable = false;
                this.showJanAccButton = false;
                this.showAccountCreation = false;
                this.searchSalesforceAcc(this.phoneValue,'');    
            }
            else{
                this.showSpinner = false;
                this.showAccountDataTable = false;
                this.showProdDataTable = false;
                this.showAccountCreation = false;
                this.showjanAccDataTable = false;
                this.showSelectOne = true;
                this.emailError = 'Please enter valid Phone';
            }
            })
            .catch(error=>{
            this.showSpinner = false;
            console.error(error);
            })
        }
    }

    // Searching salesforce account
    searchSalesforceAcc(phone, email){
        getSFAccountWithPhone({phone:phone, email:email})
        .then(result=>{
            this.salesforceAccount = result;
            
             if(this.salesforceAccount === undefined || this.salesforceAccount.length === 0 || this.salesforceAccount === null){
                if(email!=='' && email !== null){
                    this.showAccDataTable =false;
                    //Commenting calling JanRain Account Method
                    //this.getJanarinAccount(email, '', false);
                    this.showSpinner = false;
                    this.showProdDataTable = false;
                    //we need to Search account in Salesforce here
                    this.showAccountCreation = true;
                    this.activeSections = [];
                }
                else{
                    this.showSpinner = false;
                    this.showProdDataTable = false;
                    this.showAccountCreation = true;
                    this.activeSections = [];
                }
            }
           
            else{
                if(result[0].PersonOtherAddress === undefined){
                    this.sfAddress = '';
                }
                else{
                    this.sfAddress = (undefined!=result[0].PersonOtherAddress.street ? result[0].PersonOtherAddress.street : '') +(undefined!=result[0].PersonOtherAddress.city ? '\n'+result[0].PersonOtherAddress.city : '')+(undefined!=result[0].PersonOtherAddress.state ? '\n'+result[0].PersonOtherAddress.state : '') 
                                    + (undefined!=result[0].PersonOtherAddress.country ? '\n'+result[0].PersonOtherAddress.country : '') + 
                                    (undefined!=result[0].PersonOtherAddress.postalCode ? '\n'+result[0].PersonOtherAddress.postalCode : '');
                }
                
                this.salesforceAccount = result.map(record=>({
                ...record,
                Source: "Salesforce",
                PersonOtherAddress:`${this.sfAddress}`
                }));
                this.showjanAccDataTable = false;
                this.showAccountDataTable = true;
                this.activeSections = ['SearchResults'];
                this.showAccDataTable= true;
                this.showSpinner = false;
                let my_ids = [];
                my_ids.push(this.salesforceAccount[0].Id);
                this.preSelectedRows = my_ids;
                
            }
            
        })
        .catch(error=>{
            this.showSpinner = false;
            console.error(error);
        })
    }
   //Search account in salesforce if not found search in jainrain
    handleAssociate(){
        if(this.showAccountDataTable){
            this.showSpinner = true;
            assignAccountId({recordId:this.recordId, accountId:this.salesforceAccount[0].Id, objectApiName:this.objectApiName})
            .then(result=>{
                console.log(result);
                this.showSpinner = false;
                this.closeModal();
            })
            .catch(error=>{
            console.error(error);
            })
        }
    }

    closeModal(){
        const selectedEvent = new CustomEvent("closewindow", { detail: false });
        this.dispatchEvent(selectedEvent);
    }

    //calling ITAAP endpoint to fetch the account from Janrain
    getItaapAccount(email){
        getAccessToken()
        .then((result) => {
          getRecordValue({email: email, accessToken: result})
            .then((res) => { 
              
              this.showAccountCreation = false;
              this.showSpinner= false;
              //Address format
                this.consumerList = res.Consumer; 
                const consumer = Array.isArray(res.Consumer) ? res.Consumer[0] : res.consumer;
                const janPerGranted = (consumer.emailOPT == true)?'Opt In':(consumer.emailOPT == false)?'Opt Out':'Not Asked';
                this.janUUID = consumer.uuid;
                this.janrainAccount = res.Consumer;
                
                const addressParts = [];
                if (consumer.houseNo && consumer.houseNo.trim() !== "") {
                  addressParts.push(consumer.houseNo.trim());
                }
                if (consumer.streetAdressLine1 && consumer.streetAdressLine1.trim() !== "") {
                  addressParts.push(consumer.streetAdressLine1.trim());
                }
                if (consumer.streetAdressLine2 && consumer.streetAdressLine2.trim() !== "") {
                  addressParts.push(consumer.streetAdressLine2.trim());
                }
                if (consumer.streetAdressLine3 && consumer.streetAdressLine3.trim() !== "") {
                  addressParts.push(consumer.streetAdressLine3.trim());
                }
                if (consumer.city && consumer.city.trim() !== "") {
                  addressParts.push(consumer.city.trim());
                }
                if (consumer.region && consumer.region.trim() !== "") {
                  addressParts.push(consumer.region.trim());
                }
                if (consumer.poBox && consumer.poBox.trim() !== "") {
                  addressParts.push(consumer.poBox.trim());
                }
                if (consumer.country && consumer.country.trim() !== "") {
                  addressParts.push(consumer.country.trim());
                }
                const fullAddress = addressParts.join(", ");
                this.consumerList = this.consumerList.map(acc=>({
                                    ...acc,
                                    FullAddress: `${fullAddress}`,
                                    PermissionGranted: `${janPerGranted}`,
                                    }));
                
                let my_ids = [];
                my_ids.push(consumer.uuid);
                this.preSelectedRows = my_ids;
                this.showAccButton = true;
                this.showjanAccDataTable = true;
                this.showAccDataTable = true;
                this.showAccountDataTable = false;
                this.showSpinner = false;
                this.activeSections= ['SearchResults'];
              
            })
            .catch((error) =>{
                this.showSpinner= false;
                console.log('error while creating record in LWC-1 -> '+JSON.stringify(error));
                if (error.body && error.body.message && error.body.message.includes('503 Service Temporarily Unavailable')) {
                        this.systemDown = true;
                }
                else if(JSON.stringify(error).includes('Read timed out')){
                    this.systemDown = true;
                }
                else{
                     this.searchSalesforceAcc('',email);
                }
            });
        }) 
        .catch((error) =>{
          this.showSpinner= false;
          console.log('system Down'+JSON.stringify(error));
          this.systemDown = true;
        });
    }

    getJanarinAccount(email, phone, match){
        getAccounts({accemail: email,accphone: phone, matchletters:match })
        .then((result) => {
        this.janrinAccRec = result;
        console.log('Jan data --> '+this.janrinAccRec);
        this.showAccountCreation = false;
        let janrinObj = JSON.parse(this.janrinAccRec);
        this.janRainAccList = janrinObj.janRainList;

        if(this.janRainAccList.length === 0){
          //this.showSpinner = false;
          this.showProdDataTable = false;
          //this.showNoJanrainAccError = true;
          //we need to Search account in Salesforce here
          //this.showAccountCreation = true;
          //this.activeSections = [];
          this.searchSalesforceAcc('',email);
        }else{
            this.showAccButton = true;
            this.country = janrinObj.janRainList[0].country360;
                this.janEmail = janrinObj.janRainList.email360;
                this.janPhone = janrinObj.janRainList[0].mobile360;
                this.janPerGranted = (janrinObj.janRainList[0].receiveMarketingEmailStatus360 == true)?'Opt In':(janrinObj.janRainList[0].receiveMarketingEmailStatus360 == false)?'Opt Out':'Not Asked';
                for (let index in janrinObj.janRainList) {
                    let homeAddress2 = (undefined!=janrinObj.janRainList[index].primaryAddress1360 ? janrinObj.janRainList[index].primaryAddress1360 : '') +(undefined!=janrinObj.janRainList[index].primaryAddress2360 ? ','+janrinObj.janRainList[index].primaryAddress2360 : '')+(undefined!=janrinObj.janRainList[index].primaryAddress3360 ? ','+janrinObj.janRainList[index].primaryAddress3360 : '') 
                                    + (undefined!=janrinObj.janRainList[index].state360 ? '\n'+janrinObj.janRainList[index].state360 : '') 
                                    + (undefined!=janrinObj.janRainList[index].zip360 ? '\n'+janrinObj.janRainList[index].zip360 : '') 
                                    + (undefined!=janrinObj.janRainList[index].country360 ? '\n'+janrinObj.janRainList[index].country360 : '');
                    janrinObj.janRainList[index].homeAddress = homeAddress2;
                    
                    this.homeAddress2 = homeAddress2;
                    
                }
            this.janRainAccList = janrinObj.janRainList.map(acc=>({
            ...acc,
            SourceJan: "Janrain",
            Address: `${this.homeAddress2}`,
            PermissionGranted: `${this.janPerGranted}`,
            }));
            this.consumerList  = [...this.janRainAccList];
            
            let my_ids = [];
            my_ids.push(this.janRainAccList[0].uuid360);
            this.preSelectedRows = my_ids;

            this.janUUID = this.janRainAccList[0].uuid360;
            this.showProdDataTable = true;
            this.showjanAccDataTable = true;
            this.showAccDataTable = true;
            this.showAccountDataTable = false;
            this.showSpinner = false;
            this.janRainString = JSON.stringify(this.janRainAccList);
            this.activeSections = ['SearchResults'];
          
        }
        
      }).catch((err) => {
        console.error(err);
      });

    }

    formattedDate(date){
      let finalDate="";
      let str; 
      let arr = date.split(" ");
      if(arr[1].includes(".")){
        let indexDot = arr[1].indexOf('.');
        str = arr[1].slice(0, indexDot);
      }
      else{
         str = arr[1];
      }
      finalDate = finalDate+arr[0] + " "+str;
      return finalDate;
    }

  //Check Account is present in SF
  handleJanAccAssociateNew(){
    this.showSpinner = true; 
    //ITAAP calling
    if (B2C_Run_Old_Janrain && B2C_Run_Old_Janrain.toLowerCase() === 'yes') {
         updateSFAccountItapp({janAccList:this.janrainAccount,uuidAccount:this.janUUID, sfAccid : null , recordId:this.recordId, objectName:this.objectApiName})
        .then(result=>{
            if(result !==null && result !== ''){
                this.messageText = `Account is update successfully Id: ${result}`;
                this.showSpinner = false;
                this.showNotification();
                this.closeModal();
            }
            else{
                this.handleJanAccAssociate();
            }
        }) 
        .catch(err=>{
            this.showSpinner = false;
            if (err.body && err.body.message) {
                this.errorMessage = err.body.message;
            }
            else{
                this.errorMessage = JSON.stringify(err);
            }
             //JSON.stringify(err);
            console.log(this.errorMessage);
            this.showError = true;
        })    
    } 
    //Old Janrain - Existing code
    else{
        this.updateSFAccountOldJanrain();
    }
          
  }

  //Method to Create Account in Salesforce if Account is not present
  handleJanAccAssociate(){   
    createJanrainAccountItaap({search360List:this.janrainAccount,uuidAccount:this.janUUID, sfAccid : null , recordId:this.recordId, objectName:this.objectApiName})        
    .then(result =>{
        if(result !==null && result !== ''){
                this.accountId = result;
                this.messageText = `Account was created Successfully Id: ${this.accountId}`;
                this.showSpinner = false;
                this.showNotification();
                this.closeModal();
        }
        else{
            this.showSpinner = false;
            this.showErrorNotification();
            this.closeModal();
        }
                
    })
    .catch(err=>{
        this.showSpinner = false;
        if (err.body && err.body.message) {
            this.errorMessage = err.body.message;
        }
        else{
            this.errorMessage = JSON.stringify(err);
        }
        console.log(this.errorMessage);
        this.showError = true;
    })
    }

    //old Janrain - myPhilipsAssets
    updateSFAccountOldJanrain(){
        //this.showSpinner = true;  
        updateSFAccount({search360List:this.janRainAccList,uuidAccount:this.janRainAccList[0].uuid360, selectedproductInfo : this.jsonOrderInfo , sfAccid : null , recordId:this.recordId, objectName:this.objectApiName})
        .then(result=>{
            if(result !==null && result !== ''){
                console.log('Executed update sfAccount method');
                this.messageText = `Account is update successfully Id: ${result}`;
                this.showSpinner = false;
                this.showNotification();
                this.closeModal();
            }
            else{
                this.createJanrainAccountOldJanrain();
            }
        }) 
        .catch(err=>{
            this.showSpinner = false;
            this.errorMessage = JSON.stringify(err);
            console.log(this.errorMessage);
            this.showError = true;
        })   
    }
    //old - My philips assets
    createJanrainAccountOldJanrain(){    
        createJanrainAccount({search360List:this.janRainAccList,uuidAccount:this.janRainAccList[0].uuid360, selectedproductInfo : this.jsonOrderInfo , sfAccid : null , recordId:this.recordId, objectName:this.objectApiName})        
        .then(result =>{
            if(result !==null && result !== ''){
                console.log('Executed update createJanrainAccount method');
                    this.accountId = result;
                    this.messageText = `Account was created Successfully Id: ${this.accountId}`;
                    this.showSpinner = false;
                    this.showNotification();
                    this.closeModal();
            }
            else{
                this.showSpinner = false;
                this.showErrorNotification();
                this.closeModal();
            }

        })
        .catch(err=>{
            this.showSpinner = false;
            this.errorMessage = JSON.stringify(err);
            console.log(this.errorMessage);
            this.showError = true;
        })
    }

    showNotification() {
        const evt = new ShowToastEvent({
          title: 'Success',
          message: this.messageText,
          variant: 'Success',
        });
        this.dispatchEvent(evt);
      }

      handleEnter(event){
        if(event.key === 'Enter'){
          this.handleSearch();
        }
      }

      showErrorNotification(){
        const evt = new ShowToastEvent({
            title: 'Error',
            message: 'Error Occured while creating account. Please contact your Admin',
            variant: 'Error',
          });
          this.dispatchEvent(evt);
      }
    
}