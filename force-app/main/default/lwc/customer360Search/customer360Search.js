import { LightningElement, api, track, wire } from 'lwc';
// import getAccountEmail from '@salesforce/apex/B2C_AccountController.getAccountEmail';
import getProductRecord from '@salesforce/apex/B2C_AccountController.getProductRecord';
import getAccessToken from '@salesforce/apex/WC_ProofOfPurchaseCallout.getAccessToken';
import getRecordValue from '@salesforce/apex/WC_ProofOfPurchaseCallout.getRecordValue';
import getFieldLabel from '@salesforce/apex/WC_ProofOfPurchaseCallout.getFieldLabel';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import createJanrainAccount from '@salesforce/apex/B2C_MyPhilipsAssets.createJanrainAccount';
import checkEmail from '@salesforce/apex/B2C_Search_Hybris_Orders_Class.checkEmail';

const col = [
    {label: 'Source', fieldName: 'SourceJan' },
    {label: 'Name', fieldName: 'FullName360'}, 
    {label: 'Email', fieldName: 'email360'},
    {label: 'Country', fieldName: 'country360'},
    {label: 'Phone', fieldName: 'mobile360'},
    {label: 'Home Address', fieldName: 'Address', wrapText: true}
    ];  


export default class Customer360Search extends NavigationMixin(LightningElement) {
@api recordId;
@api accountId;
@api objectApiName;
@api phone;
@api email = "";
@track sfastlist;
@track janData = [];
@track data = [];
@track janrinProducts;
@track objectInfo;
@track janRainAccList = [];
@track visibleRecords = [];
@track error;
@track popLink = [];
@track activeSections = ['Search'];
@track accountEmail = "";
col = col;
consumerColumn;
consumerList;
showCreateNewAsset = false;
columns;
showProdDataTable = false;
createCase = false;
showSpinner = false;
searchPhilipsTab = false;
searchPhilipsModel = false;
showSelectOne = false;
showNoJanrainAccError = false;
noProductsError = false;
notRegisteredEmail = false;
showjanAccDataTable = false;
showJanAccButton = false;
isAvailable = false;
systemDown = false;
badRequest = false;
unauthorized = false;
janRainString;
emailValue;
country;
janUUID;
caseId;
janrinAccRec;
phoneValue;
uuid;
assetId;
errormessage;
accountRecord;
emailError;
validEmail;
messageText;
toastType;
astPurchaseDate;
astProdSerialNo;
prodRec;
productRecordTypeId;
pickOptions;
uuidAccount
caseMedReason;
sfAssetId;
assetSource;
token;
popResult;
SearchF;
Search;
RegistrationDate;
email1;
enterEmail;
SearchResults;
download;
ProductModel;
SerialNumber;
PurchaseDate;
ContractNumber;
Warrantyenddate;
ProofofPurchase;
NoProductsFound;
searchMyPhilipsAssets;
Name;
mail;
mPhone;
Addrss;
hPhone;
lang;
pGrnated;
Src;
CustInfo;
AstInfo;
nRE;
SysDown;
BadRequest;
Unauthorized;


/*    //for Xcellent Care
    connectedCallback (){

      console.log('in connect CB');
      getAccountEmail()
            .then(result => {
              console.log('result',result);
                this.accountEmail = result;
                this.email = this.accountEmail;
                this.emailValue = this.accountEmail;
                console.log('this.email',this.email); 
            })
            .catch(error => {
                this.error = error;
      });

    }    */

    /*This is used for handling the email value given by user*/
    handleEmailChange(event){
        let email = event.target.value;
        this.emailValue = email.trim();
    }
    
    /*This is used getting the response from ITAAP*/
    handleSearch(){
      this.consumerList = [];
      this.visibleRecords = [];
      this.isAvailable = false;
      this.showSpinner= true;
      this.showProdDataTable = false; 
        if(this.emailValue === null || this.emailValue === undefined || this.emailValue === ''){
            this.showSelectOne = true;
            this.showProdDataTable = false;
            this.showSpinner= false;
           this.emailError = 'Please enter a value'; 
        }
        else if(this.emailValue !== null && this.emailValue !== undefined && this.emailValue !== ''){
                    checkEmail({emailCheck:this.emailValue})
                    .then(result=>{
                      this.validEmail = result;
                        if(this.validEmail){   
                          this.showSelectOne = false;
                          getAccessToken({email: this.emailValue})
                          .then((result) => {
                              if(result == '500'){
                                this.showSpinner= false;
                                console.log('system Down'+JSON.stringify(error));
                                this.systemDown = true;
                              }else if(result == '400'){
                                this.showSpinner= false;
                                this.badRequest = true;
                              }else if(result == '401'){
                                this.showSpinner= false;
                                this.unauthorized = true;
                              }else{
                                  getRecordValue({email: this.emailValue, accessToken: result})
                                    .then((result) => {
                                      console.log('result======1',JSON.stringify(result));
                                      this.showProdDataTable = true;
                                      this.showSpinner= false;
                                      this.popResult = result['AssetDetails'];
                                      this.consumerList = result['Consumer'];
                                      this.visibleRecords = this.popResult;
                                      this.isAvailable = true;
                                      this.showSpinner= false;
                                      this.activeSections= ['SearchResults'];
                                      
                                })
                                .catch((error) =>{
                                    this.showSpinner= false;
                                    console.log('error while creating record in LWC-1'+JSON.stringify(error));
                                    this.notRegisteredEmail = true;
                                });
                              }
                        }) 
                        .catch((error) =>{
                          this.showSpinner= false;
                          console.log('system Down'+JSON.stringify(error));
                          this.systemDown = true;
                      });            
                        }
                        else{
                          this.showSpinner= false;
                          console.log('entering else');
                        }
                      })
          .catch((error) => {
            console.log('entering catch');
            this.showSpinner= false;
            console.log('error while validating email'+JSON.stringify(error));
          });
    }
  }

    /* This is used for searching the records present in table on UI */
    handleSearch2(event) {
      const searchKey = event.target.value.toLowerCase();
      if (searchKey) {
          this.visibleRecords = this.popResult;
          if (this.visibleRecords) {
              let searchRecords = [];
              for (let record of this.visibleRecords) {
                  let valuesArray = Object.values(record);
                  for (let val of valuesArray) {
                      let strVal = String(val);
                      if (!strVal.startsWith('https')) {
                          if (strVal.toLowerCase().includes(searchKey)) {
                              searchRecords.push(record);
                              break;
                          }
                      }
                  }
              }
              this.visibleRecords = searchRecords;
          }
      } else {
          this.visibleRecords = this.popResult;
      }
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
            this.SysDown = this.record.Sdown;
            this.BadRequest = this.record.BadRequest;
            this.Unauthorized = this.record.Unauthorized;

            this.consumerColumn = [
              { label: this.Name, fieldName: 'name', type:'text', hideDefaultActions: 'true' },
              { label: this.mail, fieldName: 'emailAdd', type:'text', wrapText: true, hideDefaultActions: 'true'},
              { label: this.mPhone, fieldName: 'mobilePh', type:'text', hideDefaultActions: 'true'},
              { label: this.Addrss, fieldName: 'address', type:'text', wrapText: true, typeAttributes: {rows:4, cols:30}, hideDefaultActions: 'true'},
              { label: this.hPhone, fieldName: 'homePh', type:'text', hideDefaultActions: 'true'},
              { label: this.lang, fieldName: 'language', type:'text', hideDefaultActions: 'true'},
              { label: this.pGrnated, fieldName: 'emailOPT', type:'text', hideDefaultActions: 'true'},
              { label: this.Src, fieldName: 'source', type:'text', hideDefaultActions: 'true'}
            ];

            this.columns = [
              { label: this.ProductModel, fieldName: 'productModelNumber', type:'text', hideDefaultActions: 'true' },
              { label: this.SerialNumber, fieldName: 'productSerialNumber', type:'text', hideDefaultActions: 'true'},
              { label: this.PurchaseDate, fieldName: 'purchaseDate', type:'text', hideDefaultActions: 'true'},
              { label: this.RegistrationDate, fieldName: 'registrationDate', type:'text', hideDefaultActions: 'true'},
              { label: this.ContractNumber, fieldName: 'contractNumber', type:'text', hideDefaultActions: 'true'},
              { label: this.Warrantyenddate, fieldName: 'lastSolicitDate', type:'text', hideDefaultActions: 'true'},
              { label: this.ProofofPurchase, fieldName: 'url', type:'url', typeAttributes: {label: this.download, fieldName:'Download' , target: '_blank'}, hideDefaultActions: 'true'}
            ];

        }
      }

      

    closeModal(){
      this.createCase = false;
      const selectedEvent = new CustomEvent("closewindow", { detail: false });
        // Dispatches the event.
        this.dispatchEvent(selectedEvent);
    }    

    // product selection from the rows
    handleProductRowSelection(event){
            const selectedProdRow = event.detail.selectedRows;
            this.selectedProduct = selectedProdRow;
            this.jsonOrderInfo = JSON.stringify(selectedProdRow);
            this.selectedProdCode = selectedProdRow[0].prodName;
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
    console.log('error is '+err);
    console.log('error is '+JSON.stringify(err));
    //this.erroMessage = err.body.fieldErrors.MDReason__c[0].message; 
    this.showError = true;
    })

  }

  handleAssetAssociate(){
    
    getProductRecord({productName:this.selectedProduct[0].productModelNumber})
        .then((result) => {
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

  // creating asset record
  handleCreateAsset(){
    //this.template.querySelector('.slds-modal__footer').classList.add('slds-hide');
    this.showCreateNewAsset = true;
  }
   
}