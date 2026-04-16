import { LightningElement, api, track ,wire} from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import saveClaim from '@salesforce/apex/WC_claimscreen_utlityClass.saveClaim';
import UpdateClaim from '@salesforce/apex/WC_claimscreen_utlityClass.updateClaim';
import editClaim from "@salesforce/apex/WC_claimscreen_utlityClass.editClaim";
import saveCostCategories from "@salesforce/apex/WC_claimscreen_utlityClass.saveCostCategories";
import Claim_Entry from '@salesforce/label/c.Claim_Entry';
import Select_Claim_Type from '@salesforce/label/c.Select_Claim_Type';
import fetchAssProGrp from "@salesforce/apex/WC_claimscreen_utlityClass.fetchAssProGrp";
import fetchCountry from "@salesforce/apex/WC_claimscreen_utlityClass.fetchCountry";

import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import NEWS_OBJECT from '@salesforce/schema/WC_News__c';
import BUTTON_FIELD from '@salesforce/schema/WC_News__c.WC_Buttons__c';
import SECTION_FIELD from '@salesforce/schema/WC_News__c.WC_Section_Names__c';


export default class wcClaimAction extends NavigationMixin(LightningElement) {
    @api selectedClaimType;
    @api acctId;
    @api recordType;
    @api purchaseDate;
    @api productionDate;
    @api editClaimScreen;
    
    prdgpId;
    @api actInfo;
    @track optionsByKey = [];
    isRepair = false;
    isRefund = false;
    isCountryMand = false;
    showBusiness;
    showIris;
    isTransport;
    showExchangeModel = false;
    showVoucher = false;
    editclaimoptions;
    additionalcostcategories;
    claimentry = true;
    claimscreen = false;
    claimtypevalue;

    claimOptions = [];
    shipment = true;
    repairSparePart = true;
    businessPartner = true;
    consumer = true;
    claimSymptomCondition = true;
    claimSafetyIdentification = false;
    additionalCostCategory = true;
    @track modelNumber;
    @track modelName;
    showRow1 = true;
    isReturn = true;
    isSubmit = true;
    isSave = false;
    isCancel = false;
    removeSave = true;
    associatedgp = false;
    workspaceAPI;
    isReturnShipmentValid;
    @track claimID;
    claimercountry = '';
    @track isCommunityUser;
    @track isLoading;
    @track showSympCodes = false;
    @track isSymptomValid = true;
    @track IRISCodes = [];
    @track oldIRISCodes = [];


    shipToAccountList = [];

    claimeraddress;
    claimername;
    claimerid;
    claimerCountry;
    claimOriginCountry;
    loggedClaimerId;
    loggedShipTo;
    loggedSoldTo;
    loggedClaimerVendorSAP;
    userInfo;
    @track businessinfo = {
        "AccountId": "",
        "SoldToId": "",
        "ShipToId": ""
    };
    @track claimidentification = {
        "reference": '',
        "typeofClaim": '',
        "Withreturn": '',
        "consentsurvey": ''
    }
    @track claimproduct = {

    }

    @track consumer = {

    }

    @track claim = {};

    label = {
        claimEntry: Claim_Entry,
        SelectClaimType: Select_Claim_Type
    };

    @track businessPartner;
    @track sellingDealer;
    @track claimer;
    @track claimantIde;
    @track returnShipment;
    @track claimedProduct;
    @track consumerSection;
    @track irisCodeSection;
    @track repairSection;
    @track additionalSection;
    @track symptomLabel;
    @track create;
    @track cancel;
    @track save;
    @track submit;
    @track checkwarranty;
    @track claimtypeerror;
    @track fieldserror;
    @track shiptoerror;
    @track submittedsuccess;
    @track savesuccesful;
    @track clickCheck;
    @track claimerror;
    @track dateerror;
    @track shiptolabel;
    @track businessshiptolabel;
    @track claimEntryLabel;
    @track selectClaimTypeLabel;
    @track Proav;
    @track msppriceerror;
    @track maxCh;
    @track emailNotFound;
    @track productNotRegi;
    @track productReq;
    @track unableExten;
    @track wrongClaimType;
    @track noclaimer;
    @track accError;

    // @track SectionNames = [];
    @wire(getObjectInfo, { objectApiName: NEWS_OBJECT })
    newsMetadata;

    @wire(getPicklistValues, {
        recordTypeId: '$newsMetadata.data.defaultRecordTypeId',
        fieldApiName: SECTION_FIELD
    })
    picklistValues({ error, data }) {
        if (data) {
            const values = data.values;
            this.businessPartner = values.find(option => option.value == 'Business Partner').label;
            this.sellingDealer = values.find(option => option.value == 'Selling Dealer').label;
            this.claimer = values.find(option => option.value == 'Claimer').label;
            this.claimantIde = values.find(option => option.value == 'Claim Identification').label;
            this.returnShipment = values.find(option => option.value == 'Return Shipment').label;
            this.claimedProduct = values.find(option => option.value == 'Claimed Product').label;
            this.consumerSection = values.find(option => option.value == 'Consumer').label;
            this.irisCodeSection = values.find(option => option.value == 'IRIS Coding').label;
            this.repairSection = values.find(option => option.value == 'Repair Spare Part Details').label;
            this.additionalSection = values.find(option => option.value == 'Additional Cost Category').label;
            this.symptomLabel = values.find(option => option.value == 'Symptom').label;
            this.claimtypeerror = values.find(option => option.value == 'claimtypeerror').label;
            this.fieldserror = values.find(option => option.value == 'fieldserror').label;
            this.shiptoerror = values.find(option => option.value == 'shiptoerror').label;
            this.submittedsuccess = values.find(option => option.value == 'submittedsuccess').label;
            this.savesuccesful = values.find(option => option.value == 'savesuccesful').label;
            this.clickCheck = values.find(option => option.value == 'clickCheck').label;
            this.claimerror = values.find(option => option.value == 'claimerror').label;
            this.dateerror = values.find(option => option.value == 'dateerror').label;
            this.claimEntryLabel = values.find(option => option.value == 'ClaimEntry').label;
            this.selectClaimTypeLabel = values.find(option => option.value == 'SelectType').label;
            this.Proav = values.find(option => option.value == 'Proav').label;
            this.msppriceerror = values.find(option => option.value == 'MSPPriceError').label;
            this.msppriceerror = values.find(option => option.value == 'MSPPriceError').label;
            this.maxCh = values.find(option => option.value == 'maxCh').label;
            this.emailNotFound = values.find(option => option.value == 'EmailNotFound').label;
            this.productNotRegi = values.find(option => option.value == 'ProductNotRegi').label;
            this.unableExten = values.find(option => option.value == 'UnableExten').label;
            this.wrongClaimType = values.find(option => option.value == 'WrongClaimType').label;
            this.noclaimer = values.find(option => option.value == 'Noclaimer').label;
            this.accError = values.find(option => option.value == 'accError').label;
            
        } else if (error) {
            console.error('Error fetching picklist values: ', error);
        }
    }

    @wire(getPicklistValues, {
        recordTypeId: '$newsMetadata.data.defaultRecordTypeId',
        fieldApiName: BUTTON_FIELD
    })
    picklistValues1({ error, data }) {
        if (data) {
            const values = data.values;
            this.create = values.find(option => option.value == 'Create').label;
            this.cancel = values.find(option => option.value == 'Cancel').label;
            this.save = values.find(option => option.value == 'Save').label;
            this.submit = values.find(option => option.value == 'Submit').label;
            this.businessshiptolabel = values.find(option => option.value == 'Business Partner Ship-to').label;
            this.shiptolabel = values.find(option => option.value == 'Selling Dealer Ship-to').label;
            this.checkwarranty = values.find(option => option.value == 'Check Warranty Status').label;
        } else if (error) {
            console.error('Error fetching picklist values: ', error);
        }
    }

    fetchAssProGrp() {
        if(this.isCommunityUser){
            // if(this.editClaimScreen != null){
            //     this.claim.product = this.editClaimScreen.WC_Product_Model__c;
            // }
            this.associatedgp = false;
            this.claim.WC_Associated_Product_Group_id = null;
            this.claim.WC_Associated_Product_Group_Vendor = null;
            this.prdgpId = '';
            this.additionalcostcategories =[];
            const callAdd = this.template.querySelector('c-wc-additional-cost-category');
            if(callAdd){
                callAdd.fecthaddcostcategory(this.prdgpId);
            }
            
            // let shipto = this.claim.typeofClaim != 'E' && this.claim.typeofClaim != '1' && this.claim.typeofClaim != 'A' ? this.claim.SellingShipToCountry : this.claim.ShiptoId ;
            // let shipto = this.claimOriginCountry;
            // console.log('## this.claimOriginCountry==>'+this.claimOriginCountry);
            let shipto = this.claimerCountry;
            let businessClaimer = this.claim.typeofClaim != 'E' && this.claim.typeofClaim != '1' && this.claim.typeofClaim != 'A' ? this.claim.ClaimerId : this.claim.BusinessPartnerClaimerId ;
            
            if((this.claim.product != null && this.claim.product != 'undefined' && this.claim.product != '' && shipto != null && shipto != 'undefined' && shipto != '')){
                fetchAssProGrp({ businessClaimer: businessClaimer,claimerId: this.loggedClaimerId ,shipTo : shipto,claimType : this.claim.typeofClaim, productId : this.claim.product})
                .then(result => {
                    console.log('## called ass pr fetchAssProGrp Results:', JSON.stringify(result));
                    if (result != null && result != 'undefined' && this.isCommunityUser) {
                        this.associatedgp = true;
                        this.claim.WC_Associated_Product_Group_id = result[0]['ASP1'];
                        this.claim.WC_Associated_Product_Group_Vendor = result[0]['ASP2'];
                        this.prdgpId = result[0]['ASP2'];
                        if (this.prdgpId != null) {
                            const callAdd = this.template.querySelector('c-wc-additional-cost-category');
                            if(callAdd){
                                callAdd.fecthaddcostcategory(this.prdgpId);
                            }
                        }
                    } else {
                        this.claim.WC_Associated_Product_Group_id = null;
                        this.claim.WC_Associated_Product_Group_Vendor = null;
                        // this.associatedgp = false;
                    }
                })
                .catch(error => {
                    this.claim.WC_Associated_Product_Group_id = null;
                    this.claim.WC_Associated_Product_Group_Vendor = null;
                    this.associatedgp = false;
                    // this.claim.WC_Associated_Product_Group_id = null;
                    console.error('## Error in fetchAssProGrp:', error);
                });
            }
        }
    }
   

    
    getClaimantDetails(acctId){
        let claimerAddress ='';
        this.isCommunityUser = acctId.AYS;

        this.claim.isCommunityUser = this.isCommunityUser; // Community
        this.userInfo = acctId.LoggedUser;
        this.claimername = acctId.LoggedUser ? (acctId.LoggedUser.Contact ? (acctId.LoggedUser.Contact.Account ? acctId.LoggedUser.Contact.Account.Name : '') : '') : '';
        this.loggedClaimerId = acctId.LoggedUser ? (acctId.LoggedUser.Contact ? (acctId.LoggedUser.Contact.Account ? acctId.LoggedUser.Contact.AccountId : '') : '') : '';
        this.loggedShipTo = acctId.LoggedUser ? (acctId.LoggedUser.Contact ? (acctId.LoggedUser.Contact.Account ? acctId.LoggedUser.Contact.Account.WC_Ship_To_Partner__c ? acctId.LoggedUser.Contact.Account.WC_Ship_To_Partner__c: '' : '') : '') : '';
        this.loggedSoldTo = acctId.LoggedUser ? (acctId.LoggedUser.Contact ? (acctId.LoggedUser.Contact.Account ? acctId.LoggedUser.Contact.Account.WC_Customer__c ? acctId.LoggedUser.Contact.Account.WC_Customer__c: '' : '') : '') : '';
        claimerAddress = acctId.LoggedUser ? (acctId.LoggedUser.Contact ? (acctId.LoggedUser.Contact.Account ?(acctId.LoggedUser.Contact.Account.WC_Home_Address__c ? acctId.LoggedUser.Contact.Account.WC_Home_Address__c :'') : '') : '') : '';
        let street = claimerAddress ? (acctId.LoggedUser.Contact.Account.WC_Home_Address__c.street != null ? acctId.LoggedUser.Contact.Account.WC_Home_Address__c.street +', ': '') : '';
        let city = claimerAddress ? (acctId.LoggedUser.Contact.Account.WC_Home_Address__c.city ? acctId.LoggedUser.Contact.Account.WC_Home_Address__c.city +', ': '') : '';
        let country = claimerAddress ? (acctId.LoggedUser.Contact.Account.WC_Home_Address__c.country ? acctId.LoggedUser.Contact.Account.WC_Home_Address__c.country+', ' : '') : '';
        let postalCode = claimerAddress ? (acctId.LoggedUser.Contact.Account.WC_Home_Address__c.postalCode ? acctId.LoggedUser.Contact.Account.WC_Home_Address__c.postalCode : '') : '';
        this.claimeraddress = street+ city+ country+ postalCode;
        this.claimerid = acctId.LoggedUser ? (acctId.LoggedUser.Contact ? (acctId.LoggedUser.Contact.Account ? acctId.LoggedUser.Contact.Account.WC_Claimer_Id__c : '') : '') : '';
        this.claim.claimer_id = this.claimerid;
        this.claim.claimeraddress = this.claimeraddress;
        this.claimerCountry = acctId.LoggedUser ? (acctId.LoggedUser.Contact ? (acctId.LoggedUser.Contact.Account ? acctId.LoggedUser.Contact.Account.WC_Home_Address__c.countryCode : '') : '') : '';
        this.showIris = acctId.LoggedUser ? (acctId.LoggedUser.Contact ? (acctId.LoggedUser.Contact.Account ? acctId.LoggedUser.Contact.Account.WC_IRIS_Code_Mandatory__c : false) : false) : false;
        this.loggedClaimerVendorSAP = acctId.LoggedUser ? (acctId.LoggedUser.Contact ? (acctId.LoggedUser.Contact.Account ?
         (acctId.LoggedUser.Contact.Account.WC_Vendor_SAP_Id__c ? acctId.LoggedUser.Contact.Account.WC_Vendor_SAP_Id__c : null): null) : null) : null;
        this.claimOriginCountry = this.getClaimOriginCountry();
    }
    @track countryOptions =[];
    fetchCountry() {
        fetchCountry()
            .then(result => {
                let options = result.map(option => ({
                    label: option.label,
                    value: option.value
                }));
                this.countryOptions = options;
            })

    }
 
    

    connectedCallback() {

        this.fetchCountry();

        if (this.editClaimScreen == null) {
            this.getClaimantDetails(this.acctId);
            const singleKey = Object.keys(this.acctId.ClaimTypeOptions)[0];
            const values = this.acctId.ClaimTypeOptions[singleKey];
           
            this.claimOptions = Array.from(values)
                                    .map(code => {
                                        return { label: code, value: code };
                                    })
                                    .sort((a, b) => {
                                        if (a.label < b.label) { return -1; }
                                        if (a.label > b.label) { return 1; }
                                        return 0;
                                    });
            this.showSympCodes = this.acctId.SoldToRecordType == 'Business Account';

        }
        else {
            const singleKey = Object.keys(this.actInfo.ClaimTypeOptions)[0];

            this.showSympCodes = this.actInfo.SoldToRecordType == 'Business Account';
            const values = this.actInfo.ClaimTypeOptions[singleKey];
            this.claimOptions = Array.from(values)
                                    .map(code => {
                                        return { label: code, value: code };
                                    })
                                    .sort((a, b) => {
                                        if (a.label < b.label) { return -1; }
                                        if (a.label > b.label) { return 1; }
                                        return 0;
                                    });
            if (this.editClaimScreen.wc_With_Return__c == true) {
                if (this.editClaimScreen.WC_ClaimType__c == 'E') {
                    this.claimtypevalue = 'Physical Exchange with return';
                }
                else {
                    this.claimtypevalue = 'Credit Exchange with return';
                }
            }
            else {
                if (this.editClaimScreen.WC_ClaimType__c == 'E') {
                    this.claimtypevalue = 'Physical Exchange without return';
                } else if (this.editClaimScreen.WC_ClaimType__c == 'R') {
                    this.isRepair = true;
                }
                else {
                    this.claimtypevalue = 'Credit Exchange without return';
                }
            }

        }
        if (this.claimtypevalue == 'Physical Exchange with return' ||
            this.claimtypevalue == 'Credit Exchange with return') {
            this.isReturn = true;
        }
        if (this.editClaimScreen != null) {
            this.getClaimantDetails(this.actInfo);
            this.claimentry = false;
            this.claimscreen = true;
            this.claimID = this.editClaimScreen.Id;
            this.removeSave = true;
            this.isSubmit = true;
            this.isSave = false;
            this.clmid = this.editClaimScreen.Id;
            this.claim.serialNumber = this.editClaimScreen.WC_Production_number__c;
            this.claim.productionDate = this.editClaimScreen.WC_Production_Date__c;
            this.claim.purchaseDate = this.editClaimScreen.WC_Purchase_Date__c;
            this.claim.DOAConsumer = this.editClaimScreen.WC_Date_Received_From_Consumer__c;
            this.claim.DOAServiceDesk = this.editClaimScreen.WC_Date_Received_by_repairer__c;
            this.claim.WC_Return_Domain = this.editClaimScreen.WC_Return_Domain__c;
            this.claim.WC_Credit_Domain = this.editClaimScreen.WC_Credit_Domain__c;
            this.claim.WC_Product_Net_Price = this.editClaimScreen.WC_Product_Net_Price;
            this.claim.WC_FCP_Plus_Price = this.editClaimScreen.WC_FCP_Plus_Price__c;
            this.claim.WC_Availability_Date = this.editClaimScreen.WC_Availability_Date__c;
            this.claim.WC_Availability_Quantity = this.editClaimScreen.WC_Availability_Quantity__c;
            this.claim.WC_12_CN_Number = this.editClaimScreen.WC_12_CN_Number__c;
            this.claim.WC_MSP_Response = this.editClaimScreen.WC_MSP_Response__c;
            this.claim.WC_CoNQ_Margin_Correction_EUR = this.editClaimScreen.WC_CoNQ_Margin_Correction_EUR; // Added for the Story 3949777
            this.claim.spareParts = this.editClaimScreen.Claim_Repair_Data__r;
            this.claim.addCostCat = this.editClaimScreen.ClaimAddCostCategory__r;
            this.claim.typeofClaim = this.editClaimScreen.WC_ClaimType__c;
            this.claim.product = this.editClaimScreen.WC_Product_Model__c;
            this.claim.SellingShipToCountry = this.editClaimScreen.WC_Selling_Dealer_Ship_To_Country__c;
            this.claim.ShiptoId = this.editClaimScreen.WC_Dealer_Ship_To_Identification__c;
            this.claim.exbyproduct = this.editClaimScreen.WC_Exchange_by_Product__c;
            this.claim.WC_Associated_Product_Group_id = this.editClaimScreen.WC_Associated_Product_Group_id__c;
            this.claim.BusinessPartnerClaimerId = this.editClaimScreen.WC_Internal_Claimer_Acc__c;
            this.claim.ClaimerId = this.editClaimScreen.Account__c;

            this.getSpareParts(this.clmid);

            if (this.editClaimScreen.wc_With_Return__c === true) {
                this.isReturn = true;
            } else {
                this.isReturn = false;
            }
        }
    }
   

    @api
    loadspinner(event) {
        this.isLoading = event.detail.value;
    }

    showClaimSelectionType() {
        //window.close();
        const oEvent = new CustomEvent('showclaimselectiontype',
            {
                'detail': { msg: 'close' }
            }
        );
        this.dispatchEvent(oEvent);
        this.callNavigatetoAccount();
    }
    handleModelNumberChange(event) {
        this.modelNumber = event.detail.modelNumber;
        this.modelName = event.detail.name;
    }

    handleClaimType(event) {
        this.claimtypevalue = event.detail.value;
        if (this.claimtypevalue == 'Physical Exchange with return' ||
            this.claimtypevalue == 'Credit Exchange with return') {
            this.isReturn = true;
        }
    }
    handleCreate(event) {
        if (this.claimtypevalue == null || this.claimtypevalue == 'undefined') {
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: this.claimtypeerror,
                variant: 'Error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
        } else if (this.claimtypevalue != 'Physical Exchange without return'
            && this.claimtypevalue != 'Physical Exchange with return' && this.claimtypevalue != 'Credit Exchange without return'
            && this.claimtypevalue != 'Credit Exchange with return' && !this.acctId.AYS) {
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: this.wrongClaimType,
                mode: 'pester',
                duration: '5000',
                key: 'info_alt',
                variant: 'Error'
            });
            this.dispatchEvent(evt);
            this.claimentry = true;
            this.claimscreen = false;
        } else {
            if (this.claimtypevalue == 'Repair Request') {
                this.isRepair = true;
            }
            else {
                this.isRepair = false;
            }
            this.claimentry = false;
            this.claimscreen = true;

        }
    }

    handleCancel(event) {
        if(!this.isCommunityUser){
            this.callNavigatetoAccount();
            this.closeComponent();
        }else{
            const oEvent = new CustomEvent('cancel',
                {
                    'detail': { canceled: true }
                }
            );
            this.dispatchEvent(oEvent);
        }
    }

    handleClaimCancel(event) {

        if (this.editClaimScreen != null) {
            this.callNavigatetoAccount();
            this.closeComponent();
        } else {
            this.claimentry = true;
            this.claimscreen = false;
            
        }

    }

    /***********Save Functionality***********/
    callSave(event) {
        
        this.isLoading = true;
        this.isReturnShipmentValid = true;
        let isClaimSparePartsValid = true;
        let isBusinessPartnerValid = true;
        let isIrisValid = true;
        if (this.showBusiness) {
            const businessPartner = this.template.querySelector('c-wc-claim-business-partner-2');
            isBusinessPartnerValid = businessPartner.checkValidity();
        }

        const claimProduct = this.template.querySelector('c-wc-claim-claimed-product-2');
        const isclaimProductValid = claimProduct.checkValidity();

        const claimAdditional = this.template.querySelector('c-wc-additional-cost-category');
        const isAdditionalValid = claimAdditional.checkValidity();

        const consumer = this.template.querySelector('c-wc-claim-consumer-2');
        const isConsumerValid = consumer.checkValidity();

        if (!this.isCommunityUser) {
            const symptom = this.template.querySelector('c-wc-claim-symptom-code');
            this.isSymptomValid = symptom.checkValidity();
        }

        const claimIdentification = this.template.querySelector('c-wc-claim-claim-identification-2');
        const isclaimIdentificationValid = claimIdentification.checkValidity();

        const irisCoding = this.template.querySelector('c-wc_-i-r-i-s-coding-cmp');
        if(irisCoding){
            isIrisValid = irisCoding.checkValidity();
        }

        if (this.claim.typeofClaim == 'R' && this.isCommunityUser) {
            const claimSpareParts = this.template.querySelector('c-wc-claim-repair-spare-part-details-2');
            isClaimSparePartsValid = claimSpareParts.checkValidity();
        }
        if (this.claim.Withreturn == true) {
            const returnShipment = this.template.querySelector('c-wc-Return-Shipment');
            const isReturnShipmentValid = returnShipment.checkValidity();
            this.isReturnShipmentValid = !isReturnShipmentValid ? false : true;
            
        }

        if (!isclaimProductValid || !isConsumerValid || !isClaimSparePartsValid || !this.isSymptomValid || !isIrisValid
            // if (!isclaimProductValid || !isConsumerValid 
            || !isclaimIdentificationValid || !this.isReturnShipmentValid) {
                
            this.isLoading = false;
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: this.fieldserror,
                variant: 'Error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
            return;
        }

        if (isclaimProductValid != null && isclaimProductValid != true && isclaimProductValid != false) {
            this.isLoading = false;
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: isclaimProductValid,
                variant: 'Error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
            return;
        }
        if (isAdditionalValid != null && isAdditionalValid == false) {
            this.isLoading = false;
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: this.dateerror,
                variant: 'Error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
            return;
        }

        
        if (isConsumerValid != null && isConsumerValid != true && isConsumerValid != false) {
            this.isLoading = false;
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: isConsumerValid,
                variant: 'Error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
            return;
        }
        if (this.claim.Withreturn == true) {
            const returnShipment = this.template.querySelector('c-wc-Return-Shipment');
            const isReturnShipmentValid = returnShipment.checkValidity();
            if (isReturnShipmentValid != null && isReturnShipmentValid != true && isReturnShipmentValid != false) {
                this.isReturnShipmentValid = false;
                this.isLoading = false;
                const evt = new ShowToastEvent({
                    title: 'Error!',
                    message: isReturnShipmentValid,
                    variant: 'Error',
                    mode: 'dismissable'
                });
                this.dispatchEvent(evt);
                return;
            }
        }
        
        
        if(!isBusinessPartnerValid) {
            this.isLoading = false;
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: this.shiptoerror,
                variant: 'Error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
            return;
        }

        else {
            if (this.claimID != null && this.claimID != '' && this.claimID != undefined) {
                var str = 'Savecalled';
                this.updateClaimFunction(str);
            }
            else if (isBusinessPartnerValid == true && isclaimProductValid == true && isClaimSparePartsValid == true && isAdditionalValid == true
                // else if (isBusinessPartnerValid == true && isclaimProductValid == true  
                && isConsumerValid == true && isclaimIdentificationValid == true && this.isReturnShipmentValid == true) {
                
                if (this.editClaimScreen != null) {
                    this.updateClaimFunction('Savecalled');
                } else {
                    saveClaim({
                        cl: this.claim
                    })
                        .then(result => {
                            this.clmid = result.Id;
                            this.claimID = result.Id;
                            this.isLoading = false;
                            this.isSubmit = false;
                            this.isSave = true;
                            this.isCancel = true;
                        

                            console.log('this.claim ==>' + JSON.stringify(this.claim));
                           
                            const evt = new ShowToastEvent({
                                title: 'Success!',
                                message: this.savesuccesful,
                                variant: 'success',
                                mode: 'dismissable'
                            });
                            this.dispatchEvent(evt);
                           

                        })
                        .catch(error => {
                            console.log('#error : ', error);
                            this.isLoading = false;
                            const evt = new ShowToastEvent({
                                title: 'Error!',
                                message: this.claimerror,
                                variant: 'error',
                                mode: 'dismissable' // Other options: 'sticky', 'pester'
                            });
                            this.dispatchEvent(evt);
                        });
                }

            }
        }


    }

    /***********Update Functionality***********/
    updateClaimFunction(str) {
        
        this.isLoading = true;
        this.isReturnShipmentValid = true;
        let isClaimSparePartsValid = true;
        let isBusinessPartnerValid = true;
        let isIrisValid = true;

        if (this.showBusiness) {
            const businessPartner = this.template.querySelector('c-wc-claim-business-partner-2');
            isBusinessPartnerValid = businessPartner.checkValidity();
        }
        if (!this.isCommunityUser) {
            const symptom = this.template.querySelector('c-wc-claim-symptom-code');
            this.isSymptomValid = symptom.checkValidity();
        }
        const irisCoding = this.template.querySelector('c-wc_-i-r-i-s-coding-cmp');
        if(irisCoding){
            isIrisValid = irisCoding.checkValidity();
        }

        const claimProduct = this.template.querySelector('c-wc-claim-claimed-product-2');
        const isclaimProductValid = claimProduct.checkValidity();

        const consumer = this.template.querySelector('c-wc-claim-consumer-2');
        const isConsumerValid = consumer.checkValidity();

        const claimIdentification = this.template.querySelector('c-wc-claim-claim-identification-2');
        const isclaimIdentificationValid = claimIdentification.checkValidity();

        const claimAdditional = this.template.querySelector('c-wc-additional-cost-category');
        const isAdditionalValid = claimAdditional.checkValidity();

        if (this.claim.typeofClaim == 'R' && this.isCommunityUser) {
            const claimSpareParts = this.template.querySelector('c-wc-claim-repair-spare-part-details-2');
            isClaimSparePartsValid = claimSpareParts.checkValidity();
        }

        if (this.isReturn) {
            const returnShipment = this.template.querySelector('c-wc-Return-Shipment');
            const isReturnShipmentValid = returnShipment.checkValidity();
            if (isReturnShipmentValid != null && isReturnShipmentValid != true && isReturnShipmentValid != false) {
                this.isReturnShipmentValid = false;
                this.isLoading = false;
                const evt = new ShowToastEvent({
                    title: 'Error!',
                    message: isReturnShipmentValid,
                    variant: 'Error',
                    mode: 'dismissable'
                });
                this.dispatchEvent(evt);
                return;
            }
        }

        if (!isclaimProductValid || !isConsumerValid || !isClaimSparePartsValid || !isAdditionalValid || !isIrisValid
            // if (!isclaimProductValid || !isConsumerValid 
            || !isclaimIdentificationValid || !this.isReturnShipmentValid || !this.isSymptomValid ) {
            this.isLoading = false;
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: this.fieldserror,
                variant: 'Error',
                mode: 'dismissable' // Other options: 'sticky', 'pester'
            });
            this.dispatchEvent(evt);
            return;


        }
        else if (isclaimProductValid && isConsumerValid && isclaimIdentificationValid &&
            this.isReturnShipmentValid && !isBusinessPartnerValid) {
            this.isLoading = false;
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: this.shiptoerror,
                variant: 'Error',
                mode: 'dismissable' // Other options: 'sticky', 'pester'
            });
            this.dispatchEvent(evt);
            return;
        }
        else if (isAdditionalValid != null && isAdditionalValid == false) {
            this.isLoading = false;
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: this.dateerror,
                variant: 'Error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
            return;
        }

        else if (isclaimProductValid != null && isclaimProductValid != true && isclaimProductValid != false) {
            this.isLoading = false;
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: isclaimProductValid,
                variant: 'Error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
            return;
        }

        else if (isConsumerValid != null && isConsumerValid != true && isConsumerValid != false) {
            this.isLoading = false;
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: isConsumerValid,
                variant: 'Error',
                mode: 'dismissable' // Other options: 'sticky', 'pester'
            });
            this.dispatchEvent(evt);
            return;
        }

        if (this.editClaimScreen && this.editClaimScreen.wc_With_Return__c != null && (this.claim.Withreturn == undefined || this.claim.Withreturn == '')) {
            this.claim.Withreturn = this.editClaimScreen.wc_With_Return__c;
        }

        if (isBusinessPartnerValid == true && isclaimProductValid == true && isClaimSparePartsValid == true
            // if (isBusinessPartnerValid == true && isclaimProductValid == true  
            && isConsumerValid == true && isclaimIdentificationValid == true &&
            ((this.claim.Withreturn == true && this.isReturnShipmentValid != undefined && this.isReturnShipmentValid != false)
                || (this.claim.Withreturn == false))) {


            this.clmid = this.claimID;

            UpdateClaim({
                cl: this.claim,
                claimID: this.clmid,
                claimstatus: str
            })
                .then(result => {
                    if (result) {
                        
                        this.isLoading = false;
                            
                        if (str == 'Savecalled') {
                             if (this.claim.typeofClaim == 'R' && this.isCommunityUser) {
                                const repairSpareParts = this.template.querySelector('c-wc-claim-repair-spare-part-details-2');
                                repairSpareParts.getUpdatedRecords(this.clmid);
                                // repairSpareParts.deleteClaimRepairData(this.clmid);

                                this.getSpareParts(this.clmid);
                            }
                            const evt = new ShowToastEvent({
                                title: 'Success!',
                                message: this.savesuccesful,
                                variant: 'success',
                                mode: 'dismissable'
                            });
                            this.dispatchEvent(evt);
                            this.isSave = true;
                            this.isCancel = false;
                            this.isSubmit = false;
                        } else {
                            const evt = new ShowToastEvent({
                                title: 'Success!',
                                message: this.submittedsuccess,
                                variant: 'success',
                                mode: 'dismissable'
                            });
                            this.dispatchEvent(evt);
                            this.closeComponent();
                            this.callNavigatetoClaim();
                            this.isSave = true;
                            this.isCancel = true;
                            this.isSubmit = true;
                            //  this.DMLcostcategories(this.additionalcostcategories, 'Save');
                            
                            this.DMLcostcategories(this.additionalcostcategories, 'Update');
                        }
                        

                    }
                    else {
                        this.isLoading = false;
                        this.isCancel = false;
                        this.isSubmit = false;
                        const evt = new ShowToastEvent({
                            title: 'Error!',
                            message: result,
                            variant: 'Error',
                            mode: 'dismissable' // Other options: 'sticky', 'pester'
                        });
                        this.dispatchEvent(evt);
                    }
                    //this.closeComponent();
                })
                .catch(error => {
                    console.log('#error : ', JSON.stringify(error.message));
                    this.isLoading = false;
                    const evt = new ShowToastEvent({
                        title: 'Error!',
                        message: this.claimerror,
                        variant: 'error',
                        mode: 'dismissable' // Other options: 'sticky', 'pester'
                    });
                    this.dispatchEvent(evt);
                });
        }

    }

    DMLcostcategories(additionalcostcategorylst, operation) {
        console.log('## additionalcostcategorylst==>'+JSON.stringify(additionalcostcategorylst));
        if (additionalcostcategorylst) {
            try {
                saveCostCategories({
                    acclst: additionalcostcategorylst,
                    claimid: this.clmid,
                    mthd: operation
                })
                    .then(result => {
                        if (result != null) {
                            if (result != null) {
                                // console.log('## additional cost == after save ' + callAdd);
                            }
                        }
                    })
            }
            catch (error) {
                console.log('E rro r  ', JSON.stringify(error.message));
            }

        }
    }
    handleSubmit() {
       
        this.updateClaimFunction();
    }


    /************** Receiving values from different sections *******************/
    handlebusiness(event) {
        
        let oldShipTo = this.claim.BusinessPartnerClaimerId;
       
        this.businessinfo = JSON.stringify(event.detail.Info);
        this.claim.SoldToId = event.detail.Info.SoldToId;
        this.claim.soldtoName = event.detail.Info.soldtoName;
        this.claim.SoldtoStreet = event.detail.Info.SoldtoStreet;
        this.claim.SoldtoCity = event.detail.Info.SoldtoCity;
        this.claim.SoldtoCountry = event.detail.Info.SoldtoCountry;
        this.claim.SoldtoZipCode = event.detail.Info.SoldtoZipCode;
        this.claim.ShiptoId = event.detail.Info.ShiptoId;
        this.claim.shiptoName = event.detail.Info.shiptoName;
        this.claim.ShiptoStreet = event.detail.Info.ShiptoStreet;
        this.claim.ShiptoCity = event.detail.Info.ShiptoCity;
        this.claim.ShiptoCountry = event.detail.Info.ShiptoCountry;
        this.claim.ShiptoZipCode = event.detail.Info.ShiptoZipCode;
        this.claim.BusinessPartnerClaimerId = event.detail.Info.ClaimerId;
        this.claim.BusinessClaimerCountry = event.detail.Info.claimercountry;

        // this.claim.ClaimerId = this.isCommunityUser ? this.loggedClaimerId : event.detail.Info.ClaimerId;
        if(this.isCommunityUser){
            this.claim.ClaimerId = this.loggedClaimerId;
            this.claim.VendorSAP = this.loggedClaimerVendorSAP;
        }else{
            this.claim.ClaimerId =event.detail.Info.ClaimerId;
            this.claim.claimer_id = event.detail.Info.ClaimantId;
        }
        this.claimercountry = event.detail.Info.claimercountry;

        this.claim.isCommunityUser = this.isCommunityUser;

        if (event.detail.Info.ClaimerId == null || event.detail.Info.ClaimerId == undefined) {
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: this.noclaimer,
                mode: 'pester',
                duration: '5000',
                key: 'info_alt',
                type: 'warning'
            });
            this.dispatchEvent(evt);
            this.closeComponent();
            this.callNavigatetoAccount();
        }

        const claimprd = this.template.querySelector('c-wc-claim-claimed-product-2');
        if (claimprd) {
            claimprd.productenablement(event.detail.Info.multiplerec);
            if (oldShipTo != this.claim.BusinessPartnerClaimerId) {
                if((this.claim.typeofClaim == 'E' || this.claim.typeofClaim == '1' || this.claim.typeofClaim == 'A')){
                    // claimprd.updatevalidations(this.claim.typeofClaim);
                    claimprd.updatevalidations();
                }
                this.fetchAssProGrp();
            }
        }
        if (this.isSave && ((this.claimID != null && this.claimID != undefined) || (this.editClaimScreen != null))) {
            this.isSave = false;
            this.isSubmit = true;
        }
    }
    handleCI(event) {
        if(this.isCommunityUser){
            this.associatedgp = this.claim.WC_Associated_Product_Group_id != null;
        }

        let oldClaimType = this.claim.typeofClaim;

        this.claimidentification = JSON.stringify(event.detail.ci);
        this.claim.typeofClaim = event.detail.ci.typeofClaimCode ? event.detail.ci.typeofClaimCode : this.claim.typeofClaim;

        this.isRepair = this.claim.typeofClaim == 'R';
        this.isRefund = this.claim.typeofClaim == 'F';
        this.isCountryMand = this.claim.typeofClaim == 'F' || (this.claim.ConName != null && (this.claim.ConPhone || this.claim.ConEmail));
        this.showBusiness = this.claim.typeofClaim == 'E' || this.claim.typeofClaim == '1' ||this.claim.typeofClaim == 'A' ;
        this.isTransport = this.claim.typeofClaim == 'T';

        this.showExchangeModel = this.isCommunityUser ? (this.claim.typeofClaim == 'E' || this.claim.typeofClaim == '1' || this.claim.typeofClaim == 'A') : true;
        this.showVoucher = this.isCommunityUser && this.claim.typeofClaim == 'A';
        this.claim.Withreturn = event.detail.ci.Withreturn;
        if(!this.claim.Withreturn){
            this.claim.weight = null;
        }
        this.isReturn = this.claim.Withreturn;
        this.claim.BatchIdentification = event.detail.ci.BatchIdentification;
        this.claim.ClaimIdentification = event.detail.ci.ClaimIdentification;
        this.claim.isCommunityUser = this.isCommunityUser;
        this.claim.reference = event.detail.ci.reference;
        this.claim.consentsurvey = event.detail.ci.consentsurvey;
       
        if(this.isCommunityUser){
            this.claim.ClaimerId = this.loggedClaimerId;
            this.claim.VendorSAP = this.loggedClaimerVendorSAP;
            if(this.claim.typeofClaim != 'E' && this.claim.typeofClaim!='1' && this.claim.typeofClaim!='A' ){
                this.claim.BusinessPartnerClaimerId = this.loggedClaimerId;
            }
        }
        else{
            this.claim.ClaimerId = this.claim.BusinessPartnerClaimerId;
        }

        if (event.detail.ci.Withreturn != null) {
            const cnsmr = this.template.querySelector('c-wc-claim-consumer-2');
            if (cnsmr) {
                cnsmr.updatecss(event.detail.ci.Withreturn);
            }
        }


        if (event.detail.ci.Withreturn == true && (this.claim.typeofClaim == 'E' || this.claim.typeofClaim == '1')) {
            this.claim.typeofClaim == 'E' ? this.claimtypevalue = 'Physical Exchange with return' : this.claimtypevalue = 'Credit Exchange with return';
        }
        else if (event.detail.ci.Withreturn == false && (this.claim.typeofClaim == 'E' || this.claim.typeofClaim == '1')) {
            this.claim.typeofClaim == 'E' ? this.claimtypevalue = 'Physical Exchange without return' : this.claimtypevalue = 'Credit Exchange without return';
        }
        else if (this.claim.typeofClaim == 'A') {
            this.claimtypevalue = 'Voucher Request';
        }
        else if (this.claim.typeofClaim == 'R') {
            this.claimtypevalue = 'Repair Request';
        }
        else if (this.claim.typeofClaim == 'C') {
            this.claimtypevalue = 'Collection Point';
        }
        else if (this.claim.typeofClaim == 'T') {
            this.claimtypevalue = 'Transport';
        }
        else if (this.claim.typeofClaim == 'F') {
            this.claimtypevalue = 'Refund';
        }
        if (this.claim.typeofClaim != 'R') {
            this.claim.spareParts = [];
        }
        if (!this.showBusiness) {
            this.claim.SoldToId = null;
            this.claim.soldtoName = null;
            this.claim.SoldtoStreet = null;
            this.claim.SoldtoCity = null;
            this.claim.SoldtoCountry = null;
            this.claim.SoldtoZipCode = null;
            this.claim.ShiptoId = null;
            this.claim.shiptoName = null;
            this.claim.ShiptoStreet = null;
            this.claim.ShiptoCity = null;
            this.claim.ShiptoCountry = null;
            this.claim.ShiptoZipCode = null;
        }
        if(!this.showVoucher){
            this.claim.VoucherNumber = null;
        }
        if (this.claim.typeofClaim == 'R' || this.claim.typeofClaim == 'T' || this.claim.typeofClaim == 'C' || this.claim.typeofClaim == 'F') {
            this.claim.MSPCalloutResponse = null;
            this.claim.MSPCalloutError = null;
            this.claim.WC_12_CN_Number = null;
            this.claim.WC_Availability_Quantity = null;
            this.claim.WC_Availability_Date = null;
            this.claim.WC_FCP_Plus_Price = 0;
            this.claim.WC_Product_Net_Price = 0;
            this.claim.WC_Credit_Domain = null;
            this.claim.WC_Return_Domain = null;
            this.claim.WC_Total_Credit_Amount_Cur = 0;
            this.claim.WC_MSP_Response = null;
            this.claim.WC_CoNQ_Margin_Correction_EUR = 0; // Added for the Story 3949777
        }

        if ((event.detail.ci.typeofClaim != null || event.detail.ci.typeofClaim != undefined) 
        && (event.detail.ci.typeofClaimCode != oldClaimType) ) {
            if(this.claim.typeofClaim == 'E' || this.claim.typeofClaim == '1' || this.claim.typeofClaim == 'A'){
                const claimprd = this.template.querySelector('c-wc-claim-claimed-product-2');
                if (claimprd) {
                    claimprd.updatevalidations();
                    if (this.isSave && ((this.claimID != null && this.claimID != undefined) || (this.editClaimScreen != null))) {
                        this.isSave = false;
                        this.isSubmit = true;
                    }
                }
            }
            this.fetchAssProGrp();
            
        }
        if (this.isSave && ((this.claimID != null && this.claimID != undefined) || (this.editClaimScreen != null))) {
            this.isSave = false;
            this.isSubmit = true;
        }

        
    }

    handleClaimproduct(event) {
        let oldPrd = this.claim.product;
        this.claimproduct = JSON.stringify(event.detail.cp);
        this.claim.product = event.detail.cp.product;
        this.claim.serialNumber = event.detail.cp.serialNumber;
        this.claim.serialNum = event.detail.cp.serialNum;
        this.claim.productionDate = event.detail.cp.productionDate;
        this.claim.purchaseDate = event.detail.cp.purchaseDate;
        this.claim.repairtype = event.detail.cp.repairtype;
        this.claim.ServiceLocation = event.detail.cp.ServiceLocation;
        this.claim.DOAConsumer = event.detail.cp.DOAConsumer;
        this.claim.DOAServiceDesk = event.detail.cp.DOAServiceDesk;
        this.claim.RepairCompDt = event.detail.cp.RepairCompDt;
        this.claim.exbyproduct = event.detail.cp.exbyproduct;
        this.claim.MSPCalloutResponse = event.detail.cp.MSPCalloutresponse;
        this.claim.MSPCalloutError = event.detail.cp.ErrorMsg;
        this.claim.WC_12_CN_Number = event.detail.cp.WC_12_CN_Number;
        this.claim.WC_Availability_Quantity = event.detail.cp.WC_Availability_Quantity;
        this.claim.WC_Availability_Date = event.detail.cp.WC_Availability_Date;
        this.claim.WC_FCP_Plus_Price = event.detail.cp.WC_FCP_Plus_Price;
        this.claim.WC_Product_Net_Price = event.detail.cp.WC_Product_Net_Price;
        this.claim.WC_Credit_Domain = event.detail.cp.WC_Credit_Domain;
        this.claim.WC_Return_Domain = event.detail.cp.WC_Return_Domain;
        this.claim.WC_Total_Credit_Amount_Cur = event.detail.cp.WC_Total_Credit_Amount_Cur;
        this.claim.WC_MSP_Response = event.detail.cp.WC_MSP_Response;
        this.claim.VoucherNumber = event.detail.cp.VoucherNumber;
        this.claim.WC_CoNQ_Margin_Correction_EUR = event.detail.cp.WC_CoNQ_Margin_Correction_EUR; // Added for the Story 3949777
        this.claim.isCommunityUser = this.isCommunityUser;
        
        if(!this.isCommunityUser){
            this.claim.WC_Associated_Product_Group_id = event.detail.cp.WC_Associated_Product_Group_id;
            this.prdgpId = event.detail.cp.WC_Associated_Product_Group_id;
            if (event.detail.cp.WC_Associated_Product_Group_id != null &&
                event.detail.cp.WC_Associated_Product_Group_id != undefined) {
                this.associatedgp = true;
                if (this.prdgpId != null) {
                    const callAdd = this.template.querySelector('c-wc-additional-cost-category');
                    callAdd.fecthaddcostcategory(this.prdgpId);
                }
            } else {
                this.associatedgp = false;
            }
            if (event.detail.cp.ErrorMsg != null) {
                this.associatedgp = false;
            }
        }else{
            if(this.claim.product != oldPrd && this.isCommunityUser){
                this.fetchAssProGrp();
            }
        }
        if (this.claim.product != null) {
            const callsymptom = this.template.querySelector('c-wc-claim-consumer-2');
            callsymptom.updatewarranty();
        }
        if (this.isSave && (this.claimID != null && this.claimID != undefined)) {
            this.isSave = false;
            this.isSubmit = true;
        }
    }

    handleconsumer(event) {
        let oldclaimOriginCountry = this.claimOriginCountry;
        this.consumer = JSON.stringify(event.detail.con);
        this.claim.emailadd = event.detail.con.emailadd;
        this.claim.yinRainAPICallout = event.detail.con.yinRainAPICallout;
        this.claim.exIdentification = event.detail.con.exIdentification;
        this.claim.extendedWarranty = event.detail.con.extendedWarranty;
        // this.claim.qrsymptomId = event.detail.con.qrsymptomId;
        // this.claim.symptomCoding1 = event.detail.con.symptomCoding1;
        // this.claim.symptomCoding2 = event.detail.con.symptomCoding2;
        // this.claim.symptomCoding3 = event.detail.con.symptomCoding3;
        this.claim.summary = event.detail.con.summarydetails;
        this.claim.warrantyEndDate = event.detail.con.warrantyEndDate;
        this.claim.invalidExtended = event.detail.con.invalidExtended;
        this.claim.janrainCalloutResponse = event.detail.con.janrainCalloutresponse;
        this.claim.janrainCalloutError = event.detail.con.ErrorMsg;

        this.claim.ConsumerType = event.detail.con.ConsumerType;
        this.claim.ConName = event.detail.con.ConName;
        this.claim.ConAddress = event.detail.con.ConAddress;
        this.claim.ConPincode = event.detail.con.ConPincode;
        this.claim.ConCountry = event.detail.con.ConCountry;
        this.claim.ConCity = event.detail.con.ConCity;
        this.claim.ConPhone = event.detail.con.ConPhone;
        this.claim.ConExtended = event.detail.con.ConExtended;
        this.claim.ConEmail = event.detail.con.emailadd;
        this.claim.isCommunityUser = this.isCommunityUser;
        this.claimOriginCountry = this.getClaimOriginCountry();
        
        this.isCountryMand = this.claim.typeofClaim == 'F' || (this.claim.ConName != null && (this.claim.ConPhone || this.claim.ConEmail));
        if((oldclaimOriginCountry != this.claimOriginCountry)){
            this.fetchAssProGrp();
            const repairCmp = this.template.querySelector('c-wc-claim-repair-spare-part-details-2');
            if (repairCmp) {
                repairCmp.getPriceSalesAreasOnchange(this.claimOriginCountry,'');
            }
            
        }


        if (this.isSave && this.claimID != null && this.claimID != undefined) {
            this.isSave = false;
            this.isSubmit = true;
        }
    }
    getClaimOriginCountry(){
        let country ='';
        if((this.claim.ConCountry != null && this.claim.ConCountry != undefined && this.claim.ConCountry != '' && this.claim.ConCountry != 'undefined')){
            country = this.claim.ConCountry;
        }else if((this.claim.SellingShipToCountry != null && this.claim.SellingShipToCountry != undefined && this.claim.SellingShipToCountry != '' && this.claim.SellingShipToCountry != 'undefined')){
            country =  this.claim.SellingShipToCountry;
        }else{
            country = this.claimerCountry;
        }
        return country;
    }
    handlesymptom(event) {
        // this.consumer = JSON.stringify(event.detail.con);
        this.claim.qrsymptomId = event.detail.con.qrsymptomId;
        this.claim.symptomCoding1 = event.detail.con.symptomCoding1;
        this.claim.symptomCoding2 = event.detail.con.symptomCoding2;
        this.claim.symptomCoding3 = event.detail.con.symptomCoding3;

        this.claim.isCommunityUser = this.isCommunityUser;
        if (this.isSave && this.claimID != null && this.claimID != undefined) {
            this.isSave = false;
            this.isSubmit = true;
        }
    }


    handleReturnShipment(event) {
        this.claim.returnType = event.detail.rs.returnType == 'pickup' ? 'pickup' : 'Dropoff';
        if (event.detail.rs.retype == 'pickup') {
            this.claim.pickupDate = event.detail.rs.pickupDate;
            this.claim.pickupTime = event.detail.rs.pickupTime;
        }
        this.claim.weight = event.detail.rs.weight;
        this.claim.valueUSD = event.detail.rs.valueUSD;
        this.claim.unit = event.detail.rs.unit;
        this.claim.packageType = event.detail.rs.packageType;
        if (this.isSave && (this.claimID != null && this.claimID != undefined)) {
            this.isSave = false;
            this.isSubmit = true;
        }
    }

    handlespareparts(event) {
        const partsArray = event.detail.sp;
        this.claim.priceSalesAreaList = event.detail.priceSalesAreaList;
        if (Array.isArray(partsArray)) {
            this.claim.spareParts = partsArray;
        }
        if (this.isSave && (this.claimID != null && this.claimID != undefined)) {
            this.isSave = false;
            this.isSubmit = true;
        }
    }

    handlesellingdealer(event) {
        let oldclaimOriginCountry = this.claimOriginCountry;
        let oldSellingCountry = this.claim.SellingShipToCountry;
        
        this.claim.SellingSoldToName = event.detail.Info.SoldToName;
        this.claim.SellingSoldToSAP = event.detail.Info.SoldToSAP;
        this.claim.SellingSoldToAddress = event.detail.Info.SoldToAddress;
        this.claim.SellingSoldToZipCode = event.detail.Info.SoldToZipCode;
        this.claim.SellingSoldToCity = event.detail.Info.SoldToCity;
        this.claim.SellingSoldToCountry = event.detail.Info.SoldToCountry;

        this.claim.SellingShipToName = event.detail.Info.ShipToName;
        this.claim.SellingShipToSAP = event.detail.Info.ShipToSAP1;
        this.claim.SellingShipToAddress = event.detail.Info.ShipToAddress;
        this.claim.SellingShipToZipCode = event.detail.Info.ShipToZipCode;
        this.claim.SellingShipToCity = event.detail.Info.ShipToCity;
        this.claim.SellingShipToCountry = event.detail.Info.ShipToCountry;

        
        this.claimOriginCountry = this.getClaimOriginCountry();

        if((oldclaimOriginCountry != this.claimOriginCountry)){
            this.fetchAssProGrp();
            const repairCmp = this.template.querySelector('c-wc-claim-repair-spare-part-details-2');
            if (repairCmp) {
                repairCmp.getPriceSalesAreasOnchange(this.claimOriginCountry,'');
            }
            
        }

        if (this.isSave && (this.claimID != null && this.claimID != undefined)) {
            this.isSave = false;
            this.isSubmit = true;
        }
    }

    getSpareParts(claimId) {
        editClaim({
            cid: claimId
        }).then((result) => {
            if (result.Claim_Repair_Data__r != null) {
                // const listOfSpareParts;
                this.claim.spareParts = result.Claim_Repair_Data__r.map(record => ({
                    ClaimRepairId: record.Id,
                    PartNumber: record.WC_Spare_Part__r?.Name || '',
                    PartNumberAPI: record.WC_Spare_Part__c || '',
                    Quantity: record.WC_Quantity__c || 0,
                    Position: record.WC_Position_Identification__c || '',
                    Section: record.WC_Section__c || '',
                    Defect: record.WC_Defect__c || '',
                    Repair: record.WC_Repair__c || '',
                }));
            }
        })
    }

    handlecostcategory(event) {
        this.additionalcostcategories = event.detail.acc;
         if (this.isSave && ((this.claimID != null && this.claimID != undefined) || (this.editClaimScreen != null))) {
            this.isSave = false;
            this.isSubmit = true;
        }
    }

    callNavigatetoAccount() {
        document.body.style.position = ''; 
        document.body.style.overflow = '';
        if (this.claim.SoldToId != null && this.claim.SoldToId != undefined) {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.claim.SoldToId,
                    objectApiName: 'Account',
                    actionName: 'view'
                }
            });
        }

    }

    callNavigatetoClaim() {
        document.body.style.position = ''; 
        document.body.style.overflow = '';
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.clmid,
                objectApiName: 'Claim',
                actionName: 'view'
            }
        });
    }




    closeComponent() {
        this.claimentry = false;
        this.claimscreen = false;
        const oEvent = new CustomEvent('closeeditcomponent',
            {
                'detail': true
            }
        );
        this.dispatchEvent(oEvent);
        this.showClaimSelectionType();
    }


    showClaimSelectionType() {
        const oEvent = new CustomEvent('showclaimselectiontype',
            {
                'detail': { msg: 'close' }
            }
        );
        this.dispatchEvent(oEvent);
    }
    handleGetIRISCode(event) {
        this.claim.symptomCode = event.detail.code.symptomCode;
        this.claim.sectionCode = event.detail.code.sectionCode;
        this.claim.defectCode = event.detail.code.defectCode;
        this.claim.repairCode = event.detail.code.repairCode;
        this.claim.conditionCode = event.detail.code.conditionCode;
        if (this.isSave && (this.claimID != null && this.claimID != undefined)) {
            this.isSave = false;
            this.isSubmit = true;
        }
    }

}