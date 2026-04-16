import { LightningElement, wire, api, track } from 'lwc';
import SoldToAccounts from "@salesforce/apex/WC_claimscreen_utlityClass.fetchSoldToAccountDetails";
import fetchClaimer1 from "@salesforce/apex/WC_claimscreen_utlityClass.fetchClaimer1";
import lookupError from '@salesforce/label/c.lookupError';
// import Business_Partner_Ship_to from '@salesforce/label/c.Business_Partner_Ship_to';
import CLAIM_OBJECT from '@salesforce/schema/WC_Claim__c';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';

export default class wcClaimBusinessPartner extends LightningElement {
  
  @api fetchSelectedValues;
  @api selectedAccount;
  @api recordType;
  @api editClaim;
  @api actWrapper;
  @api isCommunityUser;
  @api businessPartner;
  @api businessshiptolabel;
  @track isLoading;
  @track lookupError = false;


  singleRecord = true;
  multipleRecord;
  validShip;

  //Dealer Ship-To
  ShiptoObject = {};
  @track shipToAccounts = []; //options for combobox of ship to party
  @track selectedShipToAccount; // stores the name of ship to party 
  selectedShipAccount; //stores partner ship to party Id
  fetchShipclaimer; //stores claimerId
  singleShipto = true; // disable dealer ship to field
  dealerShipToName = '';
  dealerShipToCity = '';
  dealerShipToCountry = '';
  dealerShipToZipCode = '';
  dealerShipToAddress = '';
  claimercountry = '';
  //Dealer Sold-To
  selectedSoldToAccount = '';
  soldTo = true;
  disabledSoldTo = true;
  dealerSoldToName = '';
  dealerSoldToSAP = '';
  dealerSoldToCity = '';
  dealerSoldToCountry = '';
  dealerSoldToZipCode = '';
  dealerSoldToAddress = '';
  accountRecord;
  ShipToSAP;
  claimerName;
  claimerId;
  claimerAddress;
  label = {
    lookupError: '',
    // Business_Partner_Ship_to: '',
    Sold_to_Name: '',
    Sold_to_Identification: '',
    Sold_to_Address: '',
    Sold_to_City: '',
    Sold_to_Country: '',
    Sold_to_Zip_code: '',
    Ship_to_Name: '',
    Ship_to_Idenitification: '',
    Ship_to_Address: '',
    Ship_to_City: '',
    Ship_to_Country: '',
    Ship_to_Zip_code: ''
  };
   @wire(getObjectInfo, { objectApiName: CLAIM_OBJECT })
  claimInfo({ data, error }) {
      if (data){
       
        this.label = {
          lookupError: lookupError,
          // Business_Partner_Ship_to: Business_Partner_Ship_to,
          Sold_to_Name: data.fields.WC_Dealer_Sold_To_Name__c.label,
          Sold_to_Identification:  data.fields.WC_Dealer_Sold_To_Identification__c.label,
          Sold_to_Address: data.fields.WC_Dealer_Sold_to_Address__c.label,
          Sold_to_City: data.fields.WC_Dealer_Sold_to_City__c.label,
          Sold_to_Country: data.fields.WC_Dealer_Sold_to_Country__c.label,
          Sold_to_Zip_code: data.fields.WC_Dealer_Sold_To_Zip_Code__c.label,
          Ship_to_Name:  data.fields.WC_Dealer_ShipTo_Name__c.label,
          Ship_to_Idenitification:  data.fields.WC_Dealer_Ship_To_Identification__c.label,
          Ship_to_Address: data.fields.WC_Dealer_Ship_to_Address__c.label,
          Ship_to_City: data.fields.WC_Dealer_Ship_to_City__c.label,
          Ship_to_Country: data.fields.WC_Dealer_Shipto_Country__c.label,
          Ship_to_Zip_code: data.fields.WC_Dealer_Ship_To_Zip_Code__c.label
        };
      }
  }

  @api
  checkValidity() {
    const allInputs = this.template.querySelectorAll('lightning-input');

    let isValid = true;
    allInputs.forEach(input => {
        if (input.required && !input.reportValidity()) {
            isValid = false;
        }
    });
    if(this.selectedShipAccount == null){
      isValid = false;
    }
    return isValid;
  }

  connectedCallback() {
    
    if(!this.isCommunityUser){
      if (this.editClaim != null) {
        this.selectedShipAccount = this.editClaim.WC_Dealer_Ship_To_Identification__c;
        this.selectedShiptoAccountID = this.editClaim.WC_Dealer_Ship_To_Identification__c;
        if (this.actWrapper != null) {
          this.dealerSoldToName = this.actWrapper.SoldToAccount.Name;
          this.dealerSoldToSAP = this.actWrapper.SoldToAccount.WC_SAP_Identification__c;
          this.selectedSoldToAccount = this.actWrapper.SoldToAccount.Id;
          if (this.actWrapper.SoldToAccount.WC_Home_Address__c != ''
            && this.actWrapper.SoldToAccount.WC_Home_Address__c != null
            && this.actWrapper.SoldToAccount.WC_Home_Address__c != 'undefined') {
            this.dealerSoldToCity = this.actWrapper.SoldToAccount.WC_Home_Address__c.city;
            this.dealerSoldToCountry = this.actWrapper.SoldToAccount.WC_Home_Address__c.country;
            this.dealerSoldToZipCode = this.actWrapper.SoldToAccount.WC_Home_Address__c.postalCode;
            this.dealerSoldToAddress = this.actWrapper.SoldToAccount.WC_Home_Address__c.street;
          }

          if (this.actWrapper.ShiptoInfo != '' && this.actWrapper.ShiptoInfo != null && this.actWrapper.ShiptoInfo != 'undefined') {
            var ShiptoInfo = this.actWrapper.ShiptoInfo;
            this.ShiptoObject = ShiptoInfo;
            if (this.actWrapper.ShiptoInfo.length > 1) {
              this.multipleRecord = true;
              this.singleRecord = false;
              this.singleShipto = false;
              
              this.shipToAccounts = ShiptoInfo.map(account => {
                return { label: account.WC_Ship_To_Partner__r.Name, value: account.Id };
              })

              if (this.selectedShiptoAccountID != null) {
                for (let i = 0; i < this.ShiptoObject.length; i++) {
                  if (this.ShiptoObject[i].WC_Ship_To_Partner__r.Id == this.selectedShiptoAccountID) {
                    //this.selectedSoldToAccount = 
                    this.fetchShipclaimer = this.ShiptoObject[i].Id;
                    this.claimerName = this.ShiptoObject[i].Name;
                    this.claimerId =  this.ShiptoObject[i].WC_Claimer_Id__c ;
                    this.claimerAddress = this.ShiptoObject[i].WC_Home_Address__c;
                    this.selectedShipAccount = this.ShiptoObject[i].WC_Ship_To_Partner__c;
                    this.selectedShipToAccount = this.ShiptoObject[i].WC_Ship_To_Partner__r.Name;
                    this.dealerShipToCity = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.city;
                    this.dealerShipToCountry = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.country;
                    this.dealerShipToName = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_SAP_Identification__c;
                    this.dealerShipToZipCode = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.postalCode;
                    this.dealerShipToAddress = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.street;
                    this.claimercountry = this.ShiptoObject[i].WC_Country__c;
                    break;
                  }
                }
                const person = {
                  ClaimerId: this.fetchShipclaimer,
                  ClaimerName: this.claimerName,
                  ClaimantId: this.claimerId,
                  ClaimerAddress: this.claimerAddress,
                  soldtoName: this.dealerSoldToName,
                  SoldtoStreet: this.dealerSoldToAddress,
                  SoldtoCity: this.dealerSoldToCity,
                  SoldtoCountry: this.dealerSoldToCountry,
                  SoldtoZipCode: this.dealerSoldToZipCode,
                  multiplerec: this.multipleRecord,
                  ShiptoId: this.selectedShipAccount,
                  shiptoName: this.selectedShipToAccount,
                  ShiptoStreet: this.dealerShipToAddress,
                  ShiptoCity: this.dealerShipToCity,
                  ShiptoCountry: this.dealerShipToCountry,
                  ShiptoZipCode: this.dealerShipToZipCode,
                  SoldToId: this.selectedSoldToAccount,
                  claimercountry : this.claimercountry
                };
                this.callParent(person);
              }
              else {
                this.selectedShipToAccount = 'Select Ship to Accounts';
                this.dealerShipToCity = '';
                this.dealerShipToCountry = '';
                this.dealerShipToName = '';
                this.dealerShipToZipCode = '';
                this.dealerShipToAddress = '';
              }
            }
            else {
              //this.singleShipto = true;
              this.multipleRecord = false;
              this.singleRecord = true;
              this.selectedShipAccount = ShiptoInfo[0].WC_Ship_To_Partner__c;
              this.fetchShipclaimer = ShiptoInfo[0].Id;
              this.claimerName = ShiptoInfo[0].Name;
              this.claimerId =  ShiptoInfo[0].WC_Claimer_Id__c ;
              this.claimerAddress = ShiptoInfo[0].WC_Home_Address__c;
              this.claimercountry = ShiptoInfo[0].WC_Country__c;
              this.selectedShipToAccount = ShiptoInfo[0].WC_Ship_To_Partner__r.Name;
              this.dealerShipToCity = ShiptoInfo[0].WC_Ship_To_Partner__r.WC_Home_Address__c.city;
              this.dealerShipToCountry = ShiptoInfo[0].WC_Ship_To_Partner__r.WC_Home_Address__c.country;
              this.dealerShipToName = ShiptoInfo[0].WC_Ship_To_Partner__r.WC_SAP_Identification__c;
              this.dealerShipToZipCode = ShiptoInfo[0].WC_Ship_To_Partner__r.WC_Home_Address__c.postalCode;
              this.dealerShipToAddress = ShiptoInfo[0].WC_Ship_To_Partner__r.WC_Home_Address__c.street;

              const person = {
                ClaimerId: this.fetchShipclaimer,
                ClaimerName: this.claimerName,
                ClaimantId: this.claimerId,
                ClaimerAddress: this.claimerAddress,
                soldtoName: this.dealerSoldToName,
                SoldtoStreet: this.dealerSoldToAddress,
                SoldtoCity: this.dealerSoldToCity,
                SoldtoCountry: this.dealerSoldToCountry,
                SoldtoZipCode: this.dealerSoldToZipCode,
                multiplerec: this.multipleRecord,
                ShiptoId: this.selectedShipAccount,
                shiptoName: this.selectedShipToAccount,
                ShiptoStreet: this.dealerShipToAddress,
                ShiptoCity: this.dealerShipToCity,
                ShiptoCountry: this.dealerShipToCountry,
                ShiptoZipCode: this.dealerShipToZipCode,
                SoldToId: this.selectedSoldToAccount,
                claimercountry : this.claimercountry
              };
              this.callParent(person);

            }
          }

        }

      }
      else {
        this.accountRecord = this.selectedAccount;
        this.dealerSoldToName = this.selectedAccount.SoldToAccount.Name;
        this.dealerSoldToSAP = this.selectedAccount.SoldToAccount.WC_SAP_Identification__c;
        this.selectedSoldToAccount = this.selectedAccount.SoldToAccount.Id;
        if (this.selectedAccount.SoldToAccount.WC_Home_Address__c != ''
          && this.selectedAccount.SoldToAccount.WC_Home_Address__c != null
          && this.selectedAccount.SoldToAccount.WC_Home_Address__c != 'undefined') {
          this.dealerSoldToCity = this.selectedAccount.SoldToAccount.WC_Home_Address__c.city;
          this.dealerSoldToCountry = this.selectedAccount.SoldToAccount.WC_Home_Address__c.country;
          this.dealerSoldToZipCode = this.selectedAccount.SoldToAccount.WC_Home_Address__c.postalCode;
          this.dealerSoldToAddress = this.selectedAccount.SoldToAccount.WC_Home_Address__c.street;
        }
        if (this.selectedAccount.ShiptoInfo != '' && this.selectedAccount.ShiptoInfo != null && this.selectedAccount.ShiptoInfo != 'undefined') {
          
          var ShiptoInfo = this.selectedAccount.ShiptoInfo;
          this.ShiptoObject = ShiptoInfo;
          
          if (this.selectedAccount.ShiptoInfo.length > 1) {
            this.multipleRecord = true;
            this.singleRecord = false;
            this.singleShipto = false;
            
            this.shipToAccounts = ShiptoInfo.map(account => {
              return { label: account.WC_Ship_To_Partner__r.Name, value: account.Id };
            })

            if (this.selectedShiptoAccountID != null) {
              for (let i = 0; i < this.ShiptoObject.length; i++) {
                if (this.ShiptoObject[i].WC_Ship_To_Partner__r.Id == this.selectedShiptoAccountID) {
                  this.selectedShipAccount = this.ShiptoObject[i].WC_Ship_To_Partner__c;
                  this.selectedShipToAccount = this.ShiptoObject[i].WC_Ship_To_Partner__r.Name;
                  this.dealerShipToCity = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.city;
                  this.dealerShipToCountry = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.country;
                  this.dealerShipToName = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_SAP_Identification__c;
                  this.dealerShipToZipCode = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.postalCode;
                  this.dealerShipToAddress = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.street;
                  this.claimercountry = this.ShiptoObject[i].WC_Country__c;// added
                  const person = {
                    ClaimerId: this.ShiptoObject[i].Id,
                    ClaimerName: this.ShiptoObject[i].Name,
                    ClaimantId: this.ShiptoObject[i].WC_Claimer_Id__c ,
                    ClaimerAddress: this.ShiptoObject[i].WC_Home_Address__c,
                    soldtoName: this.dealerSoldToName,
                    SoldtoStreet: this.dealerSoldToAddress,
                    SoldtoCity: this.dealerSoldToCity,
                    SoldtoCountry: this.dealerSoldToCountry,
                    SoldtoZipCode: this.dealerSoldToZipCode,
                    multiplerec: false,
                    // ShiptoId: this.selectedAccount.ShiptoInfo[0].WC_Ship_To_Partner__c,
                    ShiptoId: this.selectedShipAccount,
                    shiptoName: this.selectedShipToAccount,
                    ShiptoStreet: this.dealerShipToAddress,
                    ShiptoCity: this.dealerShipToCity,
                    ShiptoCountry: this.dealerShipToCountry,
                    ShiptoZipCode: this.dealerShipToZipCode,
                    SoldToId: this.selectedAccount.SoldToAccount.Id,
                    claimercountry :this.claimercountry // added
                  };
                  this.callParent(person);
                  break;
                }
              }

            } else {
              this.selectedShipToAccount = 'Select Ship to Accounts';
              this.dealerShipToCity = '';
              this.dealerShipToCountry = '';
              this.dealerShipToName = '';
              this.dealerShipToZipCode = '';
              this.dealerShipToAddress = '';
              const person = {
                ClaimerId: '',
                ClaimerName: '',
                ClaimantId: '' ,
                ClaimerAddress: '',
                soldtoName: this.dealerSoldToName,
                SoldtoStreet: this.dealerSoldToAddress,
                SoldtoCity: this.dealerSoldToCity,
                SoldtoCountry: this.dealerSoldToCountry,
                SoldtoZipCode: this.dealerSoldToZipCode,
                multiplerec: false,
                // ShiptoId: this.selectedAccount.ShiptoInfo[0].WC_Ship_To_Partner__c,
                ShiptoId: '',
                shiptoName: '',
                ShiptoStreet: '',
                ShiptoCity: '',
                ShiptoCountry: '',
                ShiptoZipCode: '',
                SoldToId: this.selectedAccount.SoldToAccount.Id,
                claimercountry :this.claimercountry // added
              };
              this.callParent(person);
            }
            
          }
          else {
            //this.singleShipto = true;
            this.multipleRecord = false;
            this.singleRecord = true;
            this.selectedShipAccount = ShiptoInfo[0].WC_Ship_To_Partner__c;
            this.fetchShipclaimer = ShiptoInfo[0].Id;
            this.selectedShipToAccount = ShiptoInfo[0].WC_Ship_To_Partner__r.Name;
            this.dealerShipToCity = ShiptoInfo[0].WC_Ship_To_Partner__r.WC_Home_Address__c.city;
            this.dealerShipToCountry = ShiptoInfo[0].WC_Ship_To_Partner__r.WC_Home_Address__c.country;
            this.dealerShipToName = ShiptoInfo[0].WC_Ship_To_Partner__r.WC_SAP_Identification__c;
            this.dealerShipToZipCode = ShiptoInfo[0].WC_Ship_To_Partner__r.WC_Home_Address__c.postalCode;
            this.dealerShipToAddress = ShiptoInfo[0].WC_Ship_To_Partner__r.WC_Home_Address__c.street;
            this.claimercountry = ShiptoInfo[0].WC_Country__c; // added

            const person = {
              ClaimerId: ShiptoInfo[0].Id,
              ClaimerName: ShiptoInfo[0].Name,
              ClaimantId: ShiptoInfo[0].WC_Claimer_Id__c ,
              ClaimerAddress: ShiptoInfo[0].WC_Home_Address__c,
              soldtoName: this.dealerSoldToName,
              SoldtoStreet: this.dealerSoldToAddress,
              SoldtoCity: this.dealerSoldToCity,
              SoldtoCountry: this.dealerSoldToCountry,
              SoldtoZipCode: this.dealerSoldToZipCode,
              multiplerec: this.multipleRecord,
              // ShiptoId: this.selectedAccount.ShiptoInfo[0].WC_Ship_To_Partner__c,
              ShiptoId: this.selectedShipAccount,
              shiptoName: this.selectedShipToAccount,
              ShiptoStreet: this.dealerShipToAddress,
              ShiptoCity: this.dealerShipToCity,
              ShiptoCountry: this.dealerShipToCountry,
              ShiptoZipCode: this.dealerShipToZipCode,
              SoldToId: this.selectedAccount.SoldToAccount.Id,
              claimercountry :this.claimercountry // added
            };
            this.callParent(person);

          }
        }

      }
    }else{
      this.editClaimCommunity();
    }
  }
  editClaimCommunity(){
    if(this.editClaim != null && this.isCommunityUser){
        this.ShipToSAP = this.editClaim.WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c +' - '+this.editClaim.WC_Dealer_Ship_To_Identification__r.Name;
        this.selectedShipAccount = this.editClaim.WC_Dealer_Ship_To_Identification__c;
        this.selectedShipToAccount = this.editClaim.WC_Dealer_Ship_To_Identification__r.Name
        this.dealerShipToCity = this.editClaim.WC_Dealer_Ship_To_Identification__r.WC_Home_Address__c.city;
        this.dealerShipToCountry = this.editClaim.WC_Dealer_Ship_To_Identification__r.WC_Home_Address__c.country;
        this.dealerShipToName = this.editClaim.WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c;
        this.dealerShipToZipCode = this.editClaim.WC_Dealer_Ship_To_Identification__r.WC_Home_Address__c.postalCode;
        this.dealerShipToAddress =this.editClaim.WC_Dealer_Ship_To_Identification__r.WC_Home_Address__c.street;

        this.dealerSoldToName = this.editClaim.WC_Dealer_Sold_To_Identification__r.Name;
        this.dealerSoldToAddress = this.editClaim.WC_Dealer_Sold_To_Identification__r.WC_Home_Address__c.street;
        this.dealerSoldToZipCode = this.editClaim.WC_Dealer_Sold_To_Identification__r.WC_Home_Address__c.postalCode;
        this.dealerSoldToCity =this.editClaim.WC_Dealer_Sold_To_Identification__r.WC_Home_Address__c.city;
        this.dealerSoldToSAP = this.editClaim.WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c;
        this.dealerSoldToCountry = this.editClaim.WC_Dealer_Sold_To_Identification__r.WC_Home_Address__c.country;

      }
  }

    showDropDown = false;
    // shipToAccountList =[];
    
    // @api shipToAccountList;
    @track dropDownShipTo =[];
    

    fetchClaimer(input) {
        fetchClaimer1({ searchKey: input })
            .then(result => {
                this.dropDownShipTo = result;
            })
            .catch(error => {
                console.error('Error fetching data:', error);
            });

    }
    search(event) {
        const input = event.detail.value.toLowerCase();
         if(input.length > 0){
            this.fetchClaimer(input);
        }
        
        this.showDropDown = true;
        this.lookupError = input.length > 0 && this.selectedShipAccount == null;
    }
    handleMouseout(){
        this.showDropDown = false;
    }
    selectSearchResult(event) {
        const selectedValue = event.currentTarget.dataset.value;
        this.dealerShipToName ='';
        
        const selectedSearchResult = this.dropDownShipTo.find(
            (claimer) => claimer.Id == selectedValue || claimer.WC_Ship_To_Partner__r.Name == selectedValue
        );
        const person = {
              ClaimerId: '',
              ClaimerName: '',
              ClaimantId: '' ,
              ClaimerAddress: '',
              soldtoName: '',
              SoldtoStreet: '',
              SoldtoCity: '',
              SoldtoCountry: '',
              SoldtoZipCode: '',
              multiplerec: false,
              ShiptoId: '',
              shiptoName: '',
              ShiptoStreet: '',
              ShiptoCity: '',
              ShiptoCountry: '',
              ShiptoZipCode: '',
              SoldToId: '',
              claimercountry :'' // added
            };
            
        this.ShipToSAP = selectedSearchResult.WC_Ship_To_Partner__r.WC_SAP_Identification__c +' - '+selectedSearchResult.WC_Ship_To_Partner__r.Name;
        person.ShiptoId = selectedSearchResult.WC_Ship_To_Partner__c;
        person.ClaimerId = selectedSearchResult.Id;
        person.claimercountry = selectedSearchResult.WC_Country__c;
        this.selectedShipAccount = selectedSearchResult.WC_Ship_To_Partner__c;
        this.selectedShipToAccount = selectedSearchResult.WC_Ship_To_Partner__r.Name
        this.dealerShipToCity = selectedSearchResult.WC_Ship_To_Partner__r.WC_Home_Address__c.city;
        this.dealerShipToCountry = selectedSearchResult.WC_Ship_To_Partner__r.WC_Home_Address__c.country;
        this.dealerShipToName = selectedSearchResult.WC_Ship_To_Partner__r.WC_SAP_Identification__c;
        this.dealerShipToZipCode = selectedSearchResult.WC_Ship_To_Partner__r.WC_Home_Address__c.postalCode;
        this.dealerShipToAddress =selectedSearchResult.WC_Ship_To_Partner__r.WC_Home_Address__c.street;
        if(selectedSearchResult.WC_Customer__c !=null){
            person.soldtoName = selectedSearchResult.WC_Customer__r.Name;
            this.dealerSoldToName = selectedSearchResult.WC_Customer__r.Name;
            person.SoldtoStreet = selectedSearchResult.WC_Customer__r.WC_Home_Address__c.street;
            this.dealerSoldToAddress = selectedSearchResult.WC_Customer__r.WC_Home_Address__c.street;
            person.SoldtoZipCode = selectedSearchResult.WC_Customer__r.WC_Home_Address__c.postalCode;
            this.dealerSoldToZipCode = selectedSearchResult.WC_Customer__r.WC_Home_Address__c.postalCode;
            person.SoldtoCity =selectedSearchResult.WC_Customer__r.WC_Home_Address__c.city;
            this.dealerSoldToCity =selectedSearchResult.WC_Customer__r.WC_Home_Address__c.city;
            person.SoldtoCountry = selectedSearchResult.WC_Customer__r.WC_Home_Address__c.country;
            this.dealerSoldToSAP = selectedSearchResult.WC_Customer__r.WC_SAP_Identification__c;
            this.dealerSoldToCountry = selectedSearchResult.WC_Customer__r.WC_Home_Address__c.country;
            person.SoldToId = selectedSearchResult.WC_Customer__c;
            
            this.callParent(person);
            
        }
        this.lookupError = false;
        this.showDropDown = false;
        this.callParent(person);
        
    }
   

  callfetchAccounts() {

    if (this.accountRecord != null) {
      SoldToAccounts({
        acc: this.accountRecord
      })
        .then(result => {
          this.dealerSoldToName = result.SoldToAccount.Name;
          this.dealerSoldToSAP = result.SoldToAccount.WC_SAP_Identification__c;
          this.selectedSoldToAccount = result.SoldToAccount.Id;
          if (result.SoldToAccount.WC_Home_Address__c != ''
            && result.SoldToAccount.WC_Home_Address__c != null
            && result.SoldToAccount.WC_Home_Address__c != 'undefined') {
            this.dealerSoldToCity = result.SoldToAccount.WC_Home_Address__c.city;
            this.dealerSoldToCountry = result.SoldToAccount.WC_Home_Address__c.country;
            this.dealerSoldToZipCode = result.SoldToAccount.WC_Home_Address__c.postalCode;
            this.dealerSoldToAddress = result.SoldToAccount.WC_Home_Address__c.street;
          }
          if (result.ShiptoInfo != '' && result.ShiptoInfo != null && result.ShiptoInfo != 'undefined') {
            var ShiptoInfo = result.ShiptoInfo;
            this.ShiptoObject = ShiptoInfo;
            if (result.ShiptoInfo.length > 1) {

              this.multipleRecord = true;
              this.singleRecord = false;
              this.singleShipto = false;
              this.shipToAccounts = ShiptoInfo.map(account => {
                return { label: account.WC_Ship_To_Partner__r.Name, value: account.Id };
              })
              if (this.selectedShiptoAccountID != null) {
                for (let i = 0; i < this.ShiptoObject.length; i++) {
                  if (this.ShiptoObject[i].WC_Ship_To_Partner__r.Id == this.selectedShiptoAccountID) {
                    this.selectedShipAccount = this.ShiptoObject[i].WC_Ship_To_Partner__c;
                    this.selectedShipToAccount = this.ShiptoObject[i].WC_Ship_To_Partner__r.Name;
                    this.dealerShipToCity = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.city;
                    this.dealerShipToCountry = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.country;
                    this.dealerShipToName = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_SAP_Identification__c;
                    this.dealerShipToZipCode = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.postalCode;
                    this.dealerShipToAddress = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.street;
                    break;
                  }
                }
              } else {
                this.selectedShipToAccount = 'Select Ship to Accounts';
                this.dealerShipToCity = '';
                this.dealerShipToCountry = '';
                this.dealerShipToName = '';
                this.dealerShipToZipCode = '';
                this.dealerShipToAddress = '';
              }
            }
            else {
              //this.singleShipto = true;
              this.multipleRecord = false;
              this.singleRecord = true;
              this.selectedShipAccount = ShiptoInfo[0].WC_Ship_To_Partner__c;
              this.fetchShipclaimer = ShiptoInfo[0].Id;
              this.selectedShipToAccount = ShiptoInfo[0].WC_Ship_To_Partner__r.Name;
              this.dealerShipToCity = ShiptoInfo[0].WC_Ship_To_Partner__r.WC_Home_Address__c.city;
              this.dealerShipToCountry = ShiptoInfo[0].WC_Ship_To_Partner__r.WC_Home_Address__c.country;
              this.dealerShipToName = ShiptoInfo[0].WC_Ship_To_Partner__r.WC_SAP_Identification__c;
              this.dealerShipToZipCode = ShiptoInfo[0].WC_Ship_To_Partner__r.WC_Home_Address__c.postalCode;
              this.dealerShipToAddress = ShiptoInfo[0].WC_Ship_To_Partner__r.WC_Home_Address__c.street;

            }
          }
          const person = {
            ClaimerId: result.ShiptoInfo[0].Id,
            soldtoName: this.dealerSoldToName,
            SoldtoStreet: this.dealerSoldToAddress,
            SoldtoCity: this.dealerSoldToCity,
            SoldtoCountry: this.dealerSoldToCountry,
            SoldtoZipCode: this.dealerSoldToZipCode,
            multiplerec: this.multipleRecord,
            ShiptoId: result.ShiptoInfo[0].WC_Ship_To_Partner__c,
            shiptoName: this.selectedShipToAccount,
            ShiptoStreet: this.dealerShipToAddress,
            ShiptoCity: this.dealerShipToCity,
            ShiptoCountry: this.dealerShipToCountry,
            ShiptoZipCode: this.dealerShipToZipCode,

            SoldToId: result.SoldToAccount.Id
          };
          this.callParent(person);
        })
        .catch(error => {
          console.log('Error : ', JSON.stringify(error));
          this.error = error;
        })
    }
  }

  handleShiptoAccounts(event) {
    var claimerIdd = event.detail.value;
    var claimerId;
    var shipptoId = '';
    for (let i = 0; i < this.ShiptoObject.length; i++) {
      if (this.ShiptoObject[i].Id === claimerIdd) {
        this.selectedShipAccount = this.ShiptoObject[i].WC_Ship_To_Partner__c;
        claimerId = this.ShiptoObject[i].Id;
        this.selectedShipToAccount = this.ShiptoObject[i].WC_Ship_To_Partner__r.Name;
        this.claimerName = this.ShiptoObject[i].Name;
        this.claimerId = this.ShiptoObject[i].WC_Claimer_Id__c ;
        this.claimerAddress = this.ShiptoObject[i].WC_Home_Address__c;
        this.dealerShipToCity = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.city;
        this.dealerShipToCountry = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.country;
        this.dealerShipToName = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_SAP_Identification__c;
        this.dealerShipToZipCode = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.postalCode;
        this.dealerShipToAddress = this.ShiptoObject[i].WC_Ship_To_Partner__r.WC_Home_Address__c.street;
        break;
      }
    }
    const person = {
      ClaimerId: claimerId,
      ClaimerName: this.claimerName,
      ClaimantId: this.claimerId,
      ClaimerAddress: this.claimerAddress,
      ShiptoId: this.selectedShipAccount,
      SoldToId: this.selectedSoldToAccount,
      soldtoName: this.dealerSoldToName,
      SoldtoStreet: this.dealerSoldToAddress,
      SoldtoCity: this.dealerSoldToCity,
      SoldtoCountry: this.dealerSoldToCountry,
      SoldtoZipCode: this.dealerSoldToZipCode,
      shiptoName: this.selectedShipToAccount,
      ShiptoStreet: this.dealerShipToAddress,
      ShiptoCity: this.dealerShipToCity,
      ShiptoCountry: this.dealerShipToCountry,
      ShiptoZipCode: this.dealerShipToZipCode,
      multiplerec: undefined
    };
    this.callParent(person);

  }


  callParent(person) {
    const oEvent = new CustomEvent('businessinfo',
      {
        'detail': { Info: person }
      }
    );
    this.dispatchEvent(oEvent);
  }
}