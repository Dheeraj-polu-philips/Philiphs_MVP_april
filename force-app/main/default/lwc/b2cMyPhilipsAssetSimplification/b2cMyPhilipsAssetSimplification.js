/***************************************************************************************************************************
Name: B2cMyPhilipsAssetSimplification
Copyright © Philips
============================================================================================================================
Purpose: This component is used to display JainRain Accounts and thier products
============================================================================================================================
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula       25/02/2024          Initial Creation 
2.0         Nithin Vemula       26/06/2025          Using ITAAP endpoint for fetching Janrain account & Assets details and
                                                    calling B2C_MyPhilipsAssetsITAAP apex class for creating Account & asset(US-3827844)
***************************************************************************************************************************/

import { LightningElement, api, track, wire } from 'lwc';
import getAccountRecord from '@salesforce/apex/B2C_AccountController.getAccountRecord';
import getSFAssets from '@salesforce/apex/B2C_MyPhilipsAssetsITAAP.getSFAssets';
import getAccounts from '@salesforce/apex/B2C_AccountSearchControllerLtngNew1.getAccounts';
import getJanrainProducts from '@salesforce/apex/B2C_MyPhilipsAssets.getJanrainProducts';
import createJanrainAccount from '@salesforce/apex/B2C_MyPhilipsAssets.createJanrainAccount';
import createAssetInSF from '@salesforce/apex/B2C_MyPhilipsAssetsITAAP.createAssetInSF';
import getFieldLabel from '@salesforce/apex/WC_ProofOfPurchaseCallout.getFieldLabel';
import getAccessToken from '@salesforce/apex/WC_ProofOfPurchaseCallout.getAccessToken';
import getRecordValue from '@salesforce/apex/WC_ProofOfPurchaseCallout.getRecordValue';
import getProductRecord from '@salesforce/apex/B2C_AccountController.getProductRecord';
import checkEmail from '@salesforce/apex/B2C_Search_Hybris_Orders_Class.checkEmail';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import B2C_Run_Old_Janrain from '@salesforce/label/c.B2C_Run_Old_Janrain'; //Added Newlyly

const col = [
            { label: 'Model', fieldName: 'productModelNumber' },
            { label: 'Serial Number', fieldName: 'productSerialNumber' },
            { label: 'Purchase Date', fieldName: 'purchaseDate' },
            { label: 'Registration Date', fieldName: 'RegDate', type:'text'},
            { label: 'Contract Number', fieldName: 'contractNumber'},
            { label: 'Warranty End Date', fieldName: 'lastSolicitDate'},
            { label: 'Source', fieldName: 'Source'}
        ];
export default class B2cMyPhilipsAssetSimplification extends NavigationMixin(LightningElement) {

showCreateNewAsset = false;
showProdDataTable = false;
createCase = false;
showSpinner = true;
@api recordId;
@api accountId;
@api objectApiName;
searchPhilipsTab = false;
searchPhilipsModel = false;
@track activeSections = [];
showSelectOne = false;
showNoJanrainAccError = false;
noProductsError = false;
janRainString;
emailValue;
country;
janUUID;
caseId;
janrinAccRec;
phoneValue;
uuid;
assetId;
errormessage
showSelectOne = false;
@track salesforceAssets = [];
@track totalAssets = [];
@track sfastlist;
@api phone;
@api email;
@track janData = [];
@track data = [];
@track janrinProducts;
@track janRainAccList = [];
accountRecord;
showjanAccDataTable = false;
showJanAccButton = false;
emailError;
validEmail;
messageText;
toastType;
astPurchaseDate;
astProdSerialNo;
prodRec;
@track objectInfo;
productRecordTypeId;
pickOptions;
uuidAccount;
columns = col;
caseMedReason;
sfAssetId;
@track assetList = [];
assetSource;


    connectedCallback() {
        setTimeout(() => { 
                if(this.recordId){
                    if(this.objectApiName == 'Account'){
                      this.searchPhilipsTab = true;
                      this.showSpinner = true;
                      this.getAccountData(this.recordId);
                }
                else{
                    this.showSpinner = true;
                    this.searchPhilipsModel = true;
                    
                    if(this.accountId !== null && this.accountId !== undefined){
                      if(this.email !== null && this.email !== undefined) {
                        //calling ITAAP endpoint to get the assets.
                          if (B2C_Run_Old_Janrain && B2C_Run_Old_Janrain.toLowerCase() === 'yes') {
                            console.log('calling ITAAP asset method | B2C_Run_Old_Janrain -> '+B2C_Run_Old_Janrain);
                              this.getItaapAsserts(this.email);
                          }else{
                            //calling old janrain end-point
                            console.log('calling old janrain asset method | B2C_Run_Old_Janrain -> '+B2C_Run_Old_Janrain);
                              this.getJanarinAccount(this.email, '', 'false');
                          }
                        
                      } else{
                        this.showProdDataTable = true;
                        this.activeSections = ['JanAccount','SearchResults'];
                        this.noProductsError = true;
                        this.showSpinner = false;
                      }
                    }
                    }
                }
                
          }, 1000);  
        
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
            this.SysDown = this.Sdown;
            //columns for new ITAAP
            if (B2C_Run_Old_Janrain && B2C_Run_Old_Janrain.toLowerCase() === 'yes') {
                this.columns = [
                    { label: this.ProductModel, fieldName: 'productModelNumber', type:'text', hideDefaultActions: 'true' },
                    { label: this.SerialNumber, fieldName: 'productSerialNumber', type:'text', hideDefaultActions: 'true'},
                    { label: this.PurchaseDate, fieldName: 'purchaseDate', type:'text', hideDefaultActions: 'true'},
                    { label: this.RegistrationDate, fieldName: 'registrationDate', type:'text', hideDefaultActions: 'true'},
                    { label: this.ContractNumber, fieldName: 'contractNumber', type:'text', hideDefaultActions: 'true'},
                    { label: this.Warrantyenddate, fieldName: 'lastSolicitDate', type:'text', hideDefaultActions: 'true'},
                    { label: this.ProofofPurchase, fieldName: 'url', type:'url', typeAttributes: {label: this.download, fieldName:'Download' , target: '_blank'}, hideDefaultActions: 'true'},
                    { label: 'Source', fieldName: 'Source'}
                  ];
            }
        }
      }

    handleEmailChange(event){
        let mail = event.target.value;
        this.emailValue = mail.trim();
    }
    
    handleSearch(){
      this.showSpinner= true;
      this.showProdDataTable = false;
        if((this.emailValue === null || this.emailValue === undefined || this.emailValue === '') && 
        (this.phoneValue === null || this.phoneValue === undefined || this.phoneValue === '')){
            this.showSelectOne = true;
            this.janData = [];
            this.data = [];
            this.showProdDataTable = false;
            this.activeSections = ['Search'];
            this.emailError = 'Please enter a value';
            
        }
        else if(this.emailValue !== null && this.emailValue !== undefined && this.emailValue !== ''){
            checkEmail({emailCheck:this.emailValue})
            .then(result=>{
              this.validEmail = result;
                if(this.validEmail){
                    this.showSelectOne = false;
                    //calling new ITAAP end-point
                    if (B2C_Run_Old_Janrain && B2C_Run_Old_Janrain.toLowerCase() === 'yes') {
                      console.log('calling ITAAP assets | B2C_Run_Old_Janrain ---> '+B2C_Run_Old_Janrain);
                        this.getItaapAsserts(this.emailValue);
                    }
                    else{
                        //calling old janrain end-point
                        console.log('calling old janrain assets | B2C_Run_Old_Janrain---> '+B2C_Run_Old_Janrain);
                        this.getJanarinAccount(this.emailValue, '', 'false');
                    }
                    
                }
                else{
                  this.activeSections = ['Search'];
                  this.showSpinner = false;
                }
            })
            .catch(err=>{
                console.log('error while validating email'+JSON.stringify(err));
            })
            
        }
        else if(this.phoneValue !== null && this.phoneValue !== undefined && this.phoneValue !== ''){
            this.showSelectOne = false;
            if (B2C_Run_Old_Janrain && B2C_Run_Old_Janrain.toLowerCase() === 'no'){
              console.log('calling old janrain assets');
                this.getJanarinAccount('', this.phoneValue, 'false');
            }
        }
    }

  //fetching account data
    getAccountData(accRecId){
    getAccountRecord({accId: accRecId})
      .then((result) => {
        this.accountRecord = result;
        this.phone = this.accountRecord.Phone;
        this.email = this.accountRecord.PersonEmail;
        this.uuid = this.accountRecord.UUID__c;
        this.emailValue = this.email;
        this.activeSections = ['Search'];
        this.showSpinner = false;
       
      }).catch((err) => {
        console.error(err);
      });
    }

    //ITAPP Code
    getItaapAsserts(email){
        getAccessToken()
        .then((result) => {
          getRecordValue({email: email, accessToken: result})
            .then((res) => { 
              this.showSpinner= false;
              //Address format
                this.assetList = res.AssetDetails; 
                this.assetList = this.assetList.map(prd=>({
                              ...prd,
                              Source: "Janrain",
                            }));
                this.janData = [...this.assetList];
                if(this.objectApiName === 'Account'){
                    this.fetchSFAssets(this.recordId);
                }
                else{
                  this.fetchSFAssets(this.accountId);
                }
                setTimeout(() => {
                  this.showProdDataTable = true;
                  this.activeSections = ['JanAccount','SearchResults'];
                  this.showSpinner = false;
                  this.noProductsError = (this.janData.length === 0) ? true:false;
                }, 1000);
                
            })
            .catch((error) =>{
                this.showSpinner= true;
                 const messageString = error.body.message;
                const jsonStart = messageString.indexOf('{');
                const jsonPart = messageString.substring(jsonStart);
                let errorDesc = "";
                try {
                    const parsedError = JSON.parse(jsonPart);
                    errorDesc = parsedError.errorDesc;
                    if(errorDesc == 'Requested resource is not available'){
                        if(this.objectApiName === 'Account'){
                            this.fetchSFAssets(this.recordId);
                        }
                        else{
                          this.fetchSFAssets(this.accountId);
                        }
                        setTimeout(() => {
                          this.showProdDataTable = true;
                          this.activeSections = ['JanAccount','SearchResults'];
                          this.showSpinner = false;
                          this.noProductsError = (this.janData.length === 0) ? true:false;
                        }, 1000);
                        
                    }
                } catch (e) {
                  this.showSpinner = false;
                    console.error("Failed to parse embedded JSON:", e);
                }
            });
        }) 
        .catch((error) =>{
          this.showSpinner= false;
          console.log('system Down'+JSON.stringify(error));
        });
    }

    //Fetching Salesforce assets related to Account.
    fetchSFAssets(accountSFDCId){
      this.showSpinner= true;
      getSFAssets({accountSFDCId: accountSFDCId})
      .then((result) => {
        this.sfastlist = result;
        if(this.sfastlist.length !== 0){
            this.salesforceAssets = result.map(ast=>({
                 ...ast,
                 Source: "Salesforce",
            }));
            this.janData = [...this.assetList, ...this.salesforceAssets]; //Modified to fix Jan asset issue
            console.log('fetchSFAssets || this.janData ---> '+JSON.stringify(this.janData));
        }
        
      })
      .catch((error) => {
        this.showSpinner= false;
        console.log('error while Salesforce assets'+JSON.stringify(error));
      })
    }

    //fetching jainrain account and related products
    getJanarinAccount(email, phone, match){
        getAccounts({accemail: email,accphone: phone, matchletters:match })
        .then((result) => {
        this.janrinAccRec = result;
        let janrinObj = JSON.parse(this.janrinAccRec);
        if(janrinObj.janRainList === undefined || janrinObj.janRainList.length === 0 || janrinObj.janRainList === null){
          this.showSpinner = false;
          this.showProdDataTable = false;
        }
        else{
        this.country = janrinObj.janRainList[0].country360;
        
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
            Address: `${this.homeAddress2}`
        }));
        
        }
        
        if(this.janRainAccList.length === 0 && this.objectApiName === 'Account'){
          this.showSpinner = false;
          this.showProdDataTable = false;
          this.showNoJanrainAccError = true;                
          this.getJanrinProductData(null,this.recordId, this.recordId, null);
          
        }else if(this.janRainAccList.length === 0 && this.objectApiName !== 'Account'){
          this.showProdDataTable = true;
          this.showSpinner = true;
          this.getJanrinProductData(null,this.accountId, this.recordId, null);
          
        }else if(this.janRainAccList.length !== 0 && this.objectApiName === 'Account'){
          this.janUUID = this.janRainAccList[0].uuid360;
          this.showjanAccDataTable = true;
          this.showProdDataTable = true;
          this.showSpinner = true;
          this.janRainString = JSON.stringify(this.janRainAccList);
          this.getJanrinProductData(this.janUUID,this.recordId, this.recordId, this.janRainString);
        }else{
          this.janUUID = this.janRainAccList[0].uuid360;
          this.showjanAccDataTable = true;
          this.showProdDataTable = true;
          this.showSpinner = true;
          this.janRainString = JSON.stringify(this.janRainAccList);
          this.getJanrinProductData(this.janUUID,this.accountId, this.recordId, this.janRainString);
          
        }
        
      }).catch((err) => {
        console.error(err);
      });

    }

    getJanrinProductData(uuid, accId, recId, janString){
      getJanrainProducts({uuidAccount: uuid,accountSFDCId: accId, recordId: recId, jainRainList: janString})
      .then((result) => {
      this.janrinProducts = result.janProd;
      this.sfastlist = result.astList;  
      this.showProdDataTable = true;
      this.activeSections = ['JanAccount','SearchResults'];
      this.showSpinner = false;
      this.data = JSON.parse(this.janrinProducts);
      
      this.janData = this.data.results.map(prd=>({
          ...prd,
          RegDate: `${this.formattedDate(prd.registrationDate)}` , Source: "Janrain",
      }));

      this.sfastlist = this.sfastlist.map(ast=>({
        ...ast,
        RegDate: ast.registrationDate,
        Source: "Salesforce",
    }));

      this.janData = [...this.janData, ...this.sfastlist];
      this.noProductsError = (this.janData.length === 0) ? true:false;
      
      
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


    closeModal(){
      this.createCase = false;
      const selectedEvent = new CustomEvent("closewindow", { detail: false });
        // Dispatches the event.
        this.dispatchEvent(selectedEvent);
    }

    handleProductRowSelection(event){
            const selectedProdRow = event.detail.selectedRows;
            this.selectedProduct = selectedProdRow;
            this.jsonOrderInfo = JSON.stringify(selectedProdRow);
            this.selectedProdCode = selectedProdRow[0].productModelNumber;
            this.astPurchaseDate = selectedProdRow[0].purchaseDate;
            this.astProdSerialNo = selectedProdRow[0].productSerialNumber;
            this.showJanAccButton = true;
            this.sfAssetId = selectedProdRow[0].sfAssetId;
            this.assetSource = selectedProdRow[0].Source;
            
            setTimeout( ()=>{
              const topDiv = this.template.querySelector('[data-id="redDiv"]');
              topDiv.scrollIntoView({behavior: "smooth", block: "center", inline: "nearest"});
          }, 500)            

    }

  //creating asset and attaching to case
  handleAssociate(){
    if (B2C_Run_Old_Janrain && B2C_Run_Old_Janrain.toLowerCase() === 'yes') {
      console.log('calling ITAAP associate method');
        this.associateITAAP();
    }else{
      console.log('calling old janrain associate method');
        this.associateOldJanrain();
    }
  }

  associateITAAP(){
      this.showSpinner = true;
      if(this.objectApiName === 'Account'){
          this.accountId = this.recordId;
      }
      createAssetInSF({selectedproductInfo:this.selectedProduct,accountId:this.accountId,recordId:this.recordId, objectName:this.objectApiName} )
      .then(result=>{
        console.log(result);               
        this.showSpinner = false;
        this.toastType = 'Success';
        this.messageText = 'Asset Was Associated to Case Successfully!';
        this.showSuccessNotification();
        this.closeModal();
      })
      .catch(err=>{
      this.showSpinner = false;
      console.log('error is '+JSON.stringify(err));
      this.showError = true;
      })
  }

  associateOldJanrain(){
      this.showSpinner = true;
    if(this.janRainAccList.length === 0 ){
      this.uuidAccount = null;
    }else{
      this.uuidAccount = this.janRainAccList[0].uuid360;
    }
    createJanrainAccount({search360List:this.janRainAccList,uuidAccount:this.uuidAccount , selectedproductInfo : this.jsonOrderInfo , sfAccid : this.accountId, recordId:this.recordId, objectName:this.objectApiName})
    .then(result=>{
      console.log(result);               
      this.showSpinner = false;
      this.toastType = 'Success';
      this.messageText = 'Asset Was Associated to Case Successfully!';
      this.showSuccessNotification();
      this.closeModal();
    })
    .catch(err=>{
    this.showSpinner = false;
    console.log('error is '+JSON.stringify(err));
    //this.erroMessage = err.body.fieldErrors.MDReason__c[0].message; 
    this.showError = true;
    })
  }

  handleAssetAssociate(){
    getProductRecord({productName:this.selectedProduct[0].productModelNumber})
        .then((result) => {
            debugger;
            console.log('result->',result);
            this.prodRec = result;
            if(this.prodRec == null){
              this.astPurchaseDate = null;
              this.astProdSerialNo = null;
            }
            //this.headerVal = 'Create Case';
            //this.createCase = true;
        })
      .catch((error) => {
            this.error = error;
            this.prodRec = undefined;
      }).finally(() => {
        this.navigateToCreateCase();
      });
  }

  navigateToCreateCase(){
      let pageRefStr = (this.assetSource == 'Janrain') ? this.recordId : this.sfAssetId;
      let componentDef = {
          componentDef: "c:b2cCreateForm",
          attributes: {
              productDetail: this.prodRec,
              myPhilipsCase : true,
              pageRefId : pageRefStr,
              hybrisOrderInfo : this.hybrisOrderInfo,
              serialNumberVal : this.astProdSerialNo,
              purchaseDateValue : this.astPurchaseDate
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

    showSuccessNotification() {
    const evt = new ShowToastEvent({
      title: this.toastType,
      message: this.messageText,
      variant: this.toastType,
    });
    this.dispatchEvent(evt);
  }

  handleCreateAsset(){
    //this.template.querySelector('.slds-modal__footer').classList.add('slds-hide');
    this.showCreateNewAsset = true;
  }

}