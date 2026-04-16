import { LightningElement, api, track, wire } from 'lwc';

import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import CLAIM_OBJECT from '@salesforce/schema/WC_Claim__c';
import WC_REPAIR_TYPE_FIELD from '@salesforce/schema/WC_Claim__c.WC_Stock_Repair__c';
import WC_SERVICE_LOCATION_FIELD from '@salesforce/schema/WC_Claim__c.WC_Repair_Location__c';
import fetchModelDetails from '@salesforce/apex/WC_claimscreen_utlityClass.msterproductDetails';
import fetchProducts from '@salesforce/apex/WC_claimscreen_utlityClass.fetchProducts';
import fetchProductsExch from '@salesforce/apex/WC_claimscreen_utlityClass.fetchProductsExch';
import fetchVoucher from '@salesforce/apex/WC_claimscreen_utlityClass.fetchVoucher';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getProductKey from "@salesforce/apex/WC_Utilities.getProductKey";
import MSPCallOut from "@salesforce/apex/WC_MSPCalloutClass.invokeMSPFromUI";
import ErrorSerialNumber from '@salesforce/label/c.ErrorSerialNumber';
import PurchaseDateError from '@salesforce/label/c.PurchaseDateError';
import PastPurchaseDate from '@salesforce/label/c.PastPurchaseDate';
import ConDateError from '@salesforce/label/c.ConDateError';
import PastConError from '@salesforce/label/c.PastConError';
import RepairPurError from '@salesforce/label/c.RepairPurError';
import LessRepairPur from '@salesforce/label/c.LessRepairPur';
import PastRepairer from '@salesforce/label/c.PastRepairer';
import InStock from '@salesforce/label/c.InStock';
import NoStock from '@salesforce/label/c.NoStock';
import StockError from '@salesforce/label/c.StockError';
import FutureRepairCompDt from '@salesforce/label/c.FutureRepairCompDt';
import RepairCompDtError from '@salesforce/label/c.RepairCompDtError';
import lookupError from '@salesforce/label/c.lookupError';


export default class ClaimForm extends LightningElement {
    label={
        Product_Model:'',
        Serial_Number:'',
        Purchase_Date:'',
        Repair_Type:'',
        Date_Received_from_Consumer :'',
        Date_Received_by_Service_Desk:'',
        Exchange_by_Product:'',
        Repair_Completed_date:'',
        Service_Location:'',
        VoucherIdentification:'',
        ErrorSerialNumber:ErrorSerialNumber,
        PurchaseDateError:PurchaseDateError,
        PastPurchaseDate:PastPurchaseDate,
        ConDateError:ConDateError,
        PastConError:PastConError,
        RepairPurError:RepairPurError,
        LessRepairPur:LessRepairPur,
        PastRepairer:PastRepairer,
        InStock:InStock,
        NoStock:NoStock,
        StockError:StockError,
        RepairCompDtError : RepairCompDtError,
        FutureRepairCompDt : FutureRepairCompDt,
        lookupError : lookupError,
        // BusinessPartnerError : BusinessPartnerError,
    }
    @wire(getObjectInfo, { objectApiName: CLAIM_OBJECT })
    claimInfo({ data, error }) {
        if (data){
            this.label = {
                Product_Model:data.fields.WC_Product_Model__c.label,
                Serial_Number:data.fields.WC_Production_number__c.label,
                Purchase_Date:data.fields.WC_Purchase_Date__c.label,
                Repair_Type:data.fields.WC_Stock_Repair__c.label,
                Date_Received_from_Consumer :data.fields.WC_Date_Received_From_Consumer__c.label,
                Date_Received_by_Service_Desk:data.fields.WC_Date_Received_by_repairer__c.label,
                Exchange_by_Product:data.fields.WC_Exchange_by_Product__c.label,
                Repair_Completed_date:data.fields.WC_Repair_Completed_date__c.label,
                Service_Location:data.fields.WC_Repair_Location__c.label,
                VoucherIdentification:data.fields.WC_Voucher_Identification__c.label,
                ErrorSerialNumber:ErrorSerialNumber,
                PurchaseDateError:PurchaseDateError,
                PastPurchaseDate:PastPurchaseDate,
                ConDateError:ConDateError,
                PastConError:PastConError,
                RepairPurError:RepairPurError,
                LessRepairPur:LessRepairPur,
                PastRepairer:PastRepairer,
                InStock:InStock,
                NoStock:NoStock,
                StockError:StockError,
                RepairCompDtError : RepairCompDtError,
                FutureRepairCompDt : FutureRepairCompDt,
                lookupError : lookupError,
            };
        }
    }
    @api fetchSelectedValues;
    @api editClaim;
    @api businessInfo;
    @api claimedProduct;
    @track isLoading;
    @api claimType;
    disProd = false;
    @wire(getObjectInfo, { objectApiName: CLAIM_OBJECT })
    claimItemMetadata;
    @api isCommunityUser;
    @api loggedInUser;
    @api showExchangeModel;
    @api showVoucher;
    @api shiptoerror;
    @api dateerror;
    @api proav;
    @api msppriceerror;



    @track StockRepairOptions = [];
    @wire(getPicklistValues, {
        recordTypeId: '$claimItemMetadata.data.defaultRecordTypeId',
        fieldApiName: WC_REPAIR_TYPE_FIELD
    })
    picklistValues({ error, data }) {
        if (data) {
            this.StockRepairOptions = data.values.map(option => ({
                label: option.label,
                value: option.value
            }));
        } else if (error) {
            console.error('Error fetching picklist values: ', error);
        }
    }

    @track ServiceLocationOptions = [];
    @wire(getPicklistValues, {
        recordTypeId: '$claimItemMetadata.data.defaultRecordTypeId',
        fieldApiName: WC_SERVICE_LOCATION_FIELD
    })
    picklistValues1({ error, data }) {
        if (data) {
            this.ServiceLocationOptions = data.values.map(option => ({
                label: option.label,
                value: option.value
            }));
        } else if (error) {
            console.error('Error fetching picklist ServiceLocationOptions values: ', error);
        }
    }


    @track selectedValue = '';

    @api
    checkValidity() {
        const allInputs = this.template.querySelectorAll('lightning-input');
        const allRecordPickers = this.template.querySelectorAll('lightning-record-picker');
        const allComboBox = this.template.querySelectorAll('lightning-combobox');

        let isValid = true;
        allInputs.forEach(input => {
            if (input.required && !input.reportValidity()) {
                isValid = false;
            }
        });
        allComboBox.forEach(input => {
            if (input.required && !input.reportValidity()) {
                isValid = false;
            }
        });
        allRecordPickers.forEach(input => {
            if (input.required && !input.reportValidity()) {
                isValid = false;
            }
        });
        if (this.unPrd || this.prodValidation || this.consumervalidation || this.repairervalidation || this.futurecon
            || this.futurepur || this.futurerep || this.repairCompDtError || this.futureRepairCompDt) {
            isValid = this.dateerror;
        }
        if(this.ModelNumber == null || (this.ExchangeProductID == null && this.showExchangeModel) ){
            isValid = false;
        }
        if(this.showVoucher && (this.VoucherNumber == null || this.VoucherNumber =='')){
            isValid = false;
        }
        return isValid;
    }

    @track selectedRecord = [];
    exRequire;
    todayDate;
    requiredValue = true;
    DealerDOA = true;
    ConsumerDOA = true;
    consumerDOAdate;
    dealerDOAdate;
    exchangeProduct = true;
    stockReturn;
    selectedRecordId;
    ExchangeProductID;
    ModelNumber = null;
    nocheckStock = true;
    productGroupID;
    businessGroup;
    dateReceivedFromConsumer = true;
    dateReceivedByRepairer = true;
    repairTypeSt = false;
    repairtypevalue;
    repairervalidationPur = false;

    productName; //Storing the data at the time of fetching all product details
    exchangeProductName; //Storing the data at the time of fetching all product details

    Productstock = true; //product stock check 
    stockquantity; //stock availabilty
    checkonDate; //last stock check date
    prdAvail; //product availability text
    prdUnavail; // product unavailabilty text
    repairCompDtError = false;
    exStock = false; //exchange stock check
    exStockquanity; //stock unavailable 
    exCheckDate; // last stock check
    unavailable = false;
    available = false;
    MSPError = false;
    unPrd = false;
    modelfilter;
    matchingInfo;
    productiondate;
    VoucherNumber;

    prodValidation = false;

    futurepur = false;
    futurecon = false;
    futurerep = false;
    futureRepairCompDt = false;

    selectedDateDOAC;
    selectedDateDOAR;
    selectedDateRCD;
    @track selectedDate;
    selectedServiceLocation;

    showDropDown = false;
    searchResults = false;
    showDropDown1 = false;
    searchResults1 = false;
    lookupError = false;
    // businessError = false;
    // productModelList =[];
    // unusedVoucherList;
    dropDownProductModel =[];

    mspmsg;
    @track accdetails = {

        dt: '',
        Name: '',
        SubI: '',
        PurchaseDate: '',
        ExtWarrantyIden: '',
        ProdNo: '',
        RepairTyp: '',
        HasSub: '',
        ExtWarranty: '',
        qntt: '',

    };
    filter = {
        criteria: [
            {
                fieldPath: 'WC_Product_Group__c',
                operator: 'like',
                value: 'a9e%',
            },
        ],
        filterlogic: '1',
    };
    displayVoucher = {
        // primaryField: 'Account.Name',
        additionalFields: ['WC_Voucher_Number__c'],
    };
    matchingInfoVoucher = {
        primaryField: { fieldPath: 'WC_Voucher_Number__c' },
    };

    claimedproduct = {};


    get maxDate() {
        let today = new Date();
        return today.toISOString().split('T')[0];
    }

    connectedCallback() {
        if (this.editClaim != null) {
            this.claimedproduct.product = this.editClaim.WC_Product_Model__c;
            this.claimedproduct.exbyproduct = this.editClaim.WC_Exchange_by_Product__c;
            this.claimedproduct.serialNumber = this.editClaim.WC_Production_number__c;
            this.claimedproduct.serialNum = this.editClaim.WC_SR_Eval_Key__c;
            this.claimedproduct.productionDate = this.editClaim.WC_Production_Date__c;
            this.claimedproduct.purchaseDate = this.editClaim.WC_Purchase_Date__c;
            this.claimedproduct.repairtype = this.editClaim.WC_Stock_Repair__c;
            this.claimedproduct.DOAConsumer = this.editClaim.WC_Date_Received_From_Consumer__c;
            this.claimedproduct.DOAServiceDesk = this.editClaim.WC_Date_Received_by_repairer__c;
            this.claimedproduct.RepairCompDt = this.editClaim.WC_Repair_Completed_date__c;
            this.claimedproduct.ServiceLocation = this.editClaim.WC_Repair_Location__c;
            this.claimedproduct.WC_12_CN_Number = this.editClaim.WC_12_CN_Number__c;
            this.claimedproduct.WC_Availability_Quantity = this.editClaim.WC_Availability_Quantity__c;
            this.claimedproduct.WC_Availability_Date = this.editClaim.WC_Availability_Date__c;
            this.claimedproduct.WC_FCP_Plus_Price = this.editClaim.WC_FCP_Plus_Price__c;
            this.claimedproduct.WC_MSP_Response = this.editClaim.WC_MSP_Response__c;
            this.claimedproduct.WC_CoNQ_Margin_Correction_EUR = this.editClaim.WC_CoNQ_Margin_Correction_EUR__c;
            this.claimedproduct.WC_Return_Domain = this.editClaim.WC_Return_Domain__c;
            this.claimedproduct.WC_Credit_Domain = this.editClaim.WC_Credit_Domain__c;
            this.claimedproduct.VoucherNumber = this.editClaim.WC_Voucher_Identification__c;
            //this.businessInfo.Withreturn = this.editClaim.wc_With_Return__c;
            
            this.selectedRecordId = this.editClaim.WC_Product_Model__c; 
            this.ModelNumber = this.editClaim.WC_Product_Model__c; 
            this.productName = this.editClaim.WC_Product_Model__c != null && this.editClaim.WC_Product_Model__c != undefined ? this.editClaim.WC_Product_Model__r.Name : null; 
            this.fetchProducts(this.productName);
            this.SerialNo = this.editClaim.WC_Production_number__c;
            this.selectedDate = this.editClaim.WC_Purchase_Date__c;
            this.repairtypevalue = this.editClaim.WC_Stock_Repair__c;
            this.selectedDateDOAC = this.editClaim.WC_Date_Received_From_Consumer__c;
            this.selectedDateDOAR = this.editClaim.WC_Date_Received_by_repairer__c;
            // this.ExchangeProductID = this.editClaim.WC_Exchange_by_Product__c; //--> replaced by WC_Exchange_by_Product__c commented
            this.ExchangeProductID = this.editClaim.WC_Exchange_by_Product__c; 
            this.exchangeProductName = this.editClaim.WC_Exchange_by_Product__c != null && this.editClaim.WC_Exchange_by_Product__c != undefined  ? this.editClaim.WC_Exchange_by_Product__r.Name: null;
            this.selectedServiceLocation = this.editClaim.WC_Repair_Location__c;
            this.VoucherNumber = this.editClaim.WC_Voucher_Identification__c;
            this.selectedDateRCD = this.editClaim.WC_Repair_Completed_date__c;
           this.productGroupID = this.editClaim.WC_Product_Model__c != null && this.editClaim.WC_Product_Model__c != undefined ? this.editClaim.WC_Product_Model__r.WC_Product_Group__c : null;
            this.businessGroup = this.editClaim.WC_Product_Model__c != null && this.editClaim.WC_Product_Model__c != undefined ? this.editClaim.WC_Product_Model__r.Business_Group_Code__c : null;
            if (this.editClaim.WC_Exchange_by_Product__c != null) {
                this.exchangeProduct = true;
                this.exRequire = true;
            }
            this.callfilter();
        }
        else {
            this.repairtypevalue = '--None--';

        }
        let today = new Date().toISOString().split('T')[0];
        this.matchingVoucherInfo = {
            criteria: [
                {
                    fieldPath: 'WC_Claim_Number__c',
                    operator: 'eq',
                    value: '',
                },
                {
                    fieldPath: 'WC_Expiration_Date__c',
                    operator: 'gte',
                    value: { literal: 'TODAY' },
                },
            ],
        };
        this.modelfilter = {
            criteria: [
                {
                    fieldPath: 'WC_Product_Group__c',
                    operator: 'ne',
                    value: '',
                },
            ],
        };
        this.matchingInfo = {
            primaryField: { fieldPath: 'Name', mode: 'startsWith' }
        };
    }
  
    fetchProducts(input, prod) {
        if(prod =='Product'){
            fetchProducts({ searchKey: input })
            .then(result => {
                this.dropDownProductModel = result;
            })
        }else if(prod =='Exchange' && this.businessGroup != null){
             fetchProductsExch({ searchKey: input, businessGroup: this.businessGroup })
            .then(result => {
                this.dropDownProductModel = result;
            })
        }
        

    }
    

    search(event) {
        const input = event.detail.value.toLowerCase();
        const name = event.target.name;
      
        if(name == 'ProductModel'){
            if(input.length > 0){
                this.fetchProducts(input, 'Product');
            }
            
            this.showDropDown = true;
            this.searchResults = true;
            this.showDropDown1 = false;
            this.searchResults1 = false;
            this.ModelNumber = null;
            this.ExchangeProductID = null;
            this.VoucherNumber ='';
            this.productName = input;
            this.exchangeProductName = '';
            this.lookupError = input.length > 0 && (this.ModelNumber == '' || this.ModelNumber == null);
        }else{
            if(input.length > 0){
                this.fetchProducts(input, 'Exchange');
            }

            this.showDropDown1 = true;
            this.searchResults1 = true;
            this.showDropDown = false;
            this.searchResults = false;
            this.ExchangeProductID = null;
            this.exchangeProductName = input;
            this.lookupError1 = input.length > 0 && (this.ExchangeProductID == '' || this.ExchangeProductID == null);
        }
       
    }
    selectSearchResult(event) {
        const selectedValue = event.currentTarget.dataset.value;
        const name = event.currentTarget.dataset.name;
        
        const selectedSearchResult = this.dropDownProductModel.find(
            (product) => product.Name == selectedValue 
        );
        if(name =='ProductModel'){
            this.ModelNumber = selectedSearchResult.Id;
            this.productName = selectedSearchResult.Name;
            this.exchangeProductName = selectedSearchResult.Name;
            this.ExchangeProductID = selectedSearchResult.Id;
            this.productGroupID = selectedSearchResult.WC_Product_Group__c;
            this.businessGroup = selectedSearchResult.Business_Group_Code__c;
            const modelnumberchange = new CustomEvent('modelnumberchange', {
                detail: {
                    modelNumber: this.ModelNumber,
                    name: this.productName
                }
            });
            this.dispatchEvent(modelnumberchange);
            this.callfilter();
            this.prodserLookup(this.ModelNumber);
        }else{
            this.exchangeProductName = selectedSearchResult.Name;
            this.ExchangeProductID = selectedSearchResult.Id;
            this.handleExchangeProductLookup(selectedSearchResult.Id);
        }
        
        this.showDropDown = false;
        this.searchResults = false;
        this.lookupError = false;
        this.lookupError1 = false;
        this.showDropDown1 = false;
        this.searchResults1 = false;
    }

    @api
    productenablement(multiplerec) {
        if(!this.isCommunityUser){
            if (multiplerec == undefined) {
                this.disProd = false;
            }
            else {
                if (multiplerec) {
                    this.disProd = true;
                }
            }
        }
    }

    @api
    updatevalidations() {
        this.MSPError = false;
        this.unavailable = false;
        this.available = false;
        
        if(this.businessInfo != null ){
            if((this.businessInfo.ShiptoId == null || this.businessInfo.ShiptoId == '' )
            && (this.businessInfo.typeofClaim == 'E'|| this.businessInfo.typeofClaim == '1' || this.businessInfo.typeofClaim == 'A')){
                if(this.ModelNumber != null){
                    // this.businessError = true;
                }
                this.unavailable = false;
                this.available = false;
                return;
            }
            if(this.ModelNumber != null){
                this.MSPCalloutFunction();
            }
            this.callClaimedProduct();
        }

    }
    

    handleExchangeProduct(event) {
        this.ExchangeProductID = event.detail.recordId;
        if (event == null) {
            this.available = false;
            this.unavailable = false;
            this.MSPError = false;
        }
        this.claimedproduct.exbyproduct =  event.detail.recordId;
        this.callClaimedProduct();
        if (this.ExchangeProductID != null) {
            this.MSPCalloutFunction();
        }
        else {

        }

    }
     handleExchangeProductLookup(event) {
        this.ExchangeProductID = event;
        if (event == null) {
            this.available = false;
            this.unavailable = false;
            this.MSPError = false;
        }
        this.claimedproduct.exbyproduct = event;
        this.callClaimedProduct();
        if (this.ExchangeProductID != null) {
            this.MSPCalloutFunction();
        }
        else {

        }

    }
    
    displayInfo = {
        primaryField: 'WC_Model_Number__c',
        additionalFields: ['WC_International_Article_Number_EAN_UPC__c'],
    };

    CheckStock() {
        this.stockReturn = false;
        if (this.stockReturn == true) {

        } else {
            this.exchangeProduct = true;
            this.exRequire = true;
        }
    }

    MSPCalloutFunction() {
        if((this.ModelNumber != null) && (this.businessInfo.typeofClaim == 'E'|| this.businessInfo.typeofClaim == '1' || this.businessInfo.typeofClaim == 'A')){
            if((this.businessInfo.ShiptoId == null || this.businessInfo.ShiptoId =='')
             && (this.businessInfo.typeofClaim == 'E'|| this.businessInfo.typeofClaim == '1' || this.businessInfo.typeofClaim == 'A')){
                this.lookupError = false;
                this.MSPError = false;
                return;
            }
             this.isLoading = true;
            this.mspmsg =this.msppriceerror;
            MSPCallOut({
                productId: this.ExchangeProductID,
                accountId: this.businessInfo.ClaimerId,
                dealerId: this.businessInfo.ShiptoId, // account
                strClaimKind: this.businessInfo.typeofClaim,
                bolIsReturn: this.businessInfo.Withreturn,
                strConsCtry: ''
            })
                .then(result => {
                    var res = result[0];
                    this.isLoading = false;
                    if ((res.WC_CalloutError__c == null || res.WC_CalloutError__c == '') && (this.businessInfo.typeofClaim == 'E' || this.businessInfo.typeofClaim == '1' || this.businessInfo.typeofClaim == 'A' )) {
                        if (this.businessInfo.typeofClaim == 'E') {
                            if (res.WC_Availability_Quantity__c > 0) {
                                this.exStockquanity = res.WC_Availability_Quantity__c;
                                this.exCheckDate = res.WC_Availability_Date__c;
                                this.available = true;
                                this.unavailable = false;
                                this.MSPError = false;
                                const event = new ShowToastEvent({
                                    title: 'Success',
                                    message: this.proav,
                                    variant: 'success',
                                });
                                this.dispatchEvent(event);
                            }
                            else {
                                this.exStockquanity = 0;
                                this.unavailable = true;
                                this.available = false;
                                this.MSPError = false;
                                const event = new ShowToastEvent({
                                    title: 'Error',
                                    message: this.label.NoStock,
                                    variant: 'Error',
                                });
                                this.dispatchEvent(event);
                            }

                        } else {
                            console.log('## Inside Credit res.WC_Availability_Quantity__c', res.WC_Availability_Quantity__c);

                            if (res.WC_Availability_Quantity__c > 0 || res.WC_Availability_Quantity__c == 0) {
                                this.MSPError = false;
                            }
                            else {
                                this.MSPError = true;
                            }
                            this.unavailable = false;
                            this.available = false;
                        }
                        this.claimedproduct.WC_Return_Domain = res.WC_Return_Domain__c;
                        this.claimedproduct.WC_Credit_Domain = res.WC_Credit_Domain__c;
                        this.claimedproduct.WC_Product_Net_Price = res.WC_Product_Net_Price__c;
                        this.claimedproduct.WC_FCP_Plus_Price = res.WC_FCP_Plus_Price__c;
                        this.claimedproduct.WC_Availability_Date = res.WC_Availability_Date__c;
                        this.claimedproduct.WC_Availability_Quantity = res.WC_Availability_Quantity__c;
                        this.claimedproduct.WC_12_CN_Number = res.WC_12_CN_Number__c;
                        this.claimedproduct.WC_Associated_Product_Group_id = res.WC_Associated_Product_Group_id__c;
                        this.claimedproduct.WC_CoNQ_Margin_Correction_EUR = res.WC_CoNQ_Margin_Correction_EUR__c; // Added for the Story 3949777
                        if (res.WC_MSP_Response__c) {
                            this.claimedproduct.WC_MSP_Response = res.WC_MSP_Response__c;
                        }
                        this.claimedproduct.MSPCalloutresponse = true;
                        this.callClaimedProduct();
                        

                    }else if((res.WC_CalloutError__c == null || res.WC_CalloutError__c == '') 
                    && (this.businessInfo.typeofClaim != 'E' || this.businessInfo.typeofClaim != '1' || this.businessInfo.typeofClaim != 'V' )){
                        this.claimedproduct.WC_Associated_Product_Group_id = res.WC_Associated_Product_Group_id__c;
                        this.claimedproduct.WC_Return_Domain = null;
                        this.claimedproduct.WC_Credit_Domain = null;
                        this.claimedproduct.WC_Product_Net_Price = 0;
                        this.claimedproduct.WC_FCP_Plus_Price = 0;
                        this.claimedproduct.WC_Availability_Date = null;
                        this.claimedproduct.WC_Availability_Quantity = null;
                        this.claimedproduct.WC_12_CN_Number = null;
                    }
                    else {
                        this.claimedproduct.MSPCalloutresponse = false;
                        var err = res.WC_CalloutError__c;
                        this.claimedproduct.ErrorMsg = 'MSP Callout Error  ' + err;
                        if (res.WC_CalloutError__c) {
                            this.claimedproduct.WC_MSP_Response = res.WC_MSP_Response__c;
                        }
                        this.MSPError = true;
                        this.unavailable = false;
                        this.available = false;

                        this.claimedproduct.WC_Return_Domain = null;
                        this.claimedproduct.WC_Credit_Domain = null;
                        this.claimedproduct.WC_Product_Net_Price = 0;
                        this.claimedproduct.WC_FCP_Plus_Price = 0;
                        this.claimedproduct.WC_Availability_Date = null;
                        this.claimedproduct.WC_Availability_Quantity = null;
                        this.claimedproduct.WC_12_CN_Number = null;
                        this.claimedproduct.WC_Associated_Product_Group_id = null;
                        this.callClaimedProduct();

                        const event = new ShowToastEvent({
                            title: 'Error',
                            message: this.mspmsg,
                            variant: 'Error',
                        });
                        this.dispatchEvent(event);
                        this.callClaimedProduct();
                    }
                })
                .catch(error => {
                    console.log('Error message : ', error.message);

                    //action2.loadspinner(false);
                    this.isLoading = false;
                    this.MSPError = true;
                    this.unavailable = false;
                    this.available = false;
                    //this.callspinner(false);
                    this.claimedproduct.MSPCalloutresponse = false;
                    this.claimedproduct.ErrorMsg = 'MSP Callout Error  ', +error.message;
                    this.claimedproduct.WC_Return_Domain = null;
                    this.claimedproduct.WC_Credit_Domain = null;
                    this.claimedproduct.WC_Product_Net_Price = 0;
                    this.claimedproduct.WC_FCP_Plus_Price = 0;
                    this.claimedproduct.WC_Availability_Date = null;
                    this.claimedproduct.WC_Availability_Quantity = null;
                    this.claimedproduct.WC_12_CN_Number = null;
                    this.claimedproduct.WC_Associated_Product_Group_id = null;
                    if (this.businessInfo.typeofClaim == 'Physical Exchange') {
                        const evt = new ShowToastEvent({
                            title: 'Error!',
                            message: this.mspmsg,
                            variant: 'Error',
                            mode: 'dismissable'
                        });
                        this.dispatchEvent(evt);
                    }
                    this.claimedproduct.WC_MSP_Response = error.message;
                    this.callClaimedProduct();
                });
        }

    }
    prodserLookup(event) {
        let emailCmp = this.template.querySelector('.recordpicker');
        this.ModelNumber = event;
        this.ExchangeProductID = event;
        if (event == null) {
            //this.exchangeProduct = false;
            this.prdAvail = false;
            this.prdUnavail = false;
            this.ExchangeProductID = null;
            this.available = false;
            this.unavailable = false;
            this.exRequire = false;
        }
        this.claimedproduct.product = event;
        this.claimedproduct.exbyproduct = event;
        this.exchangeProductName = this.productName;

        this.callClaimedProduct();
       
        if (event != undefined && event != '' && event != null) {
            this.nocheckStock = false;
            this.MSPCalloutFunction();
            
            if (this.Productstock == true) {
                this.stockquantity = 134;
                this.checkonDate = this.todayDate;
                this.prdAvail = true;
                this.prdUnavail = false;
            }
            else {
                this.prdUnavail = true;
                this.prdAvail = false;
                this.stockquantity = 4;
                this.checkonDate = this.todayDate;
                this.exchangeProduct = true;
                this.exRequire = true;

            }
        }
        else {
            this.nocheckStock = true;

        }
     
    }
     prodser(event) {
        let emailCmp = this.template.querySelector('.recordpicker');
        const rep = emailCmp.reportValidity();
       
        this.ModelNumber = event.detail.recordId;
        this.productName = this.ModelNumber != null ? this.productName : this.ModelNumber;
        this.ExchangeProductID = event.detail.recordId;
        if (event.detail.recordId == null) {
            //this.exchangeProduct = false;
            this.prdAvail = false;
            this.prdUnavail = false;
            this.ExchangeProductID = null;
            this.available = false;
            this.unavailable = false;
            this.exRequire = false;
        }
        this.claimedproduct.product = event.detail.recordId;
        this.claimedproduct.exbyproduct = event.detail.recordId;

        this.callClaimedProduct();
        if (event.detail.recordId != undefined && event.detail.recordId != '' && event.detail.recordId != null) {
            this.nocheckStock = false;
            this.MSPCalloutFunction();
            //check if the product is available in stock 
            //1st check on stock availability
            fetchModelDetails({
                productId: this.ModelNumber
            }).then(result => {
                this.productGroupID = result.WC_Product_Group__c;
                this.businessGroup = result.Business_Group_Code__c;
                this.productName = result.Name;
                // this.callEvent(this.ModelNumber,this.productName);
                const modelnumberchange = new CustomEvent('modelnumberchange', {
                    detail: {
                        modelNumber: this.ModelNumber,
                        name: this.productName
                    }
                });
                this.dispatchEvent(modelnumberchange);
                this.callfilter();
            });
            if (this.Productstock == true) {
                this.stockquantity = 134;
                this.checkonDate = this.todayDate;
                this.prdAvail = true;
                this.prdUnavail = false;
            }
            else {
                this.prdUnavail = true;
                this.prdAvail = false;
                this.stockquantity = 4;
                this.checkonDate = this.todayDate;
                this.exchangeProduct = true;
                this.exRequire = true;

            }
        }
        else {
            this.nocheckStock = true;

        }
        const modelnumberchange = new CustomEvent('modelnumberchange', {
            detail: {
                modelNumber: this.ModelNumber,
                name: this.productName
            }
        });
        this.dispatchEvent(modelnumberchange);
    }



    handlerepairClick(event) {
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.add('repairOpt');
    }
    handleRepairBlur(event) {
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.remove('repairOpt');
    }
    handleVoucherClick(event) {
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.add('voucherOpt');
    }
    handleVoucherBlur(event) {
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.remove('voucherOpt');
    }
    

    handlecalenderClick(event) {
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.add('calender');
    }
    handlecalenderBlur(event) {
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.remove('calender');
    }

    handlecalenderClickr(event) {
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.add('calender');
    }
    handlecalenderBlurr(event) {
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.remove('calender');
    }

    callfilter() {
        this.filter = {
            criteria: [
                {
                    fieldPath: 'Business_Group_Code__c',
                    operator: 'eq',
                    value: this.businessGroup,
                },
                /*{
                    fieldPath: 'Id',
                    operator: 'ne',
                    value: this.ModelNumber,
                },*/
            ],
            filterlogic: '1',
        };
    }

    exeProdToConsumerOptions = [
        { label: 'Yes', value: 'Yes' },
        { label: 'No', value: 'No' }

    ];


    get todaysDate() {
        var today = new Date();
        this.todayDate = today.toISOString().substring(0, 10);
        return this.todayDate;

    }

    handlePurchaseDate(event) {
        var today = new Date();
        this.todayDate = today.toISOString().substring(0, 10);
        this.accdetails.dt = event.target.value;
        this.claimedproduct.purchaseDate = event.target.value;
        this.selectedDate = event.target.value;
        if (this.accdetails.dt > this.todayDate) {
            this.futurepur = true;
        }
        else {
            this.futurepur = false;
        }
        if (this.accdetails.dt <= this.todayDate) {
            this.accdetails.PurchaseDate = event.target.value;
        } else {
            this.accdetails.PurchaseDate = '';
        }
        if (this.accdetails.dt <= this.productiondate) {
            this.prodValidation = true;
        }
        else {
            this.prodValidation = false;
        }

        if (this.claimedproduct.DOAConsumer < this.claimedproduct.purchaseDate) {
            this.consumervalidation = true;
        } else {
            this.consumervalidation = false;
        }
        if (this.claimedproduct.DOAServiceDesk < this.claimedproduct.DOAConsumer) {
            this.repairervalidation = true;
        } else {
            this.repairervalidation = false;
        }
        this.callClaimedProduct();
    }

    handlerepairtyp(event) {
        this.accdetails.RepairTyp = event.target.value;
        this.claimedproduct.repairtype = event.target.value;
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.remove('repairOpt');
        this.callClaimedProduct();
    }
    handleServiceLocation(event) {
        this.accdetails.ServiceLocation = event.target.value;
        this.claimedproduct.ServiceLocation = event.target.value;
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.remove('repairOpt');
        this.callClaimedProduct();
    }



    get options() {
        return [
            { label: 'Yes', value: 'Yes' },
            { label: 'No', value: 'No' }
        ];
    }

    ProdNumberCheck(event) {

        this.SerialNo = event.target.value;
        this.claimedproduct.serialNumber = event.target.value;
        this.callClaimedProduct();
        if (event.target.value != null && event.target.value != undefined && event.target.value != '') {
            getProductKey({
                prodNo: event.target.value
            })
                .then(result => {
                    var res = JSON.parse(result);
                    this.productiondate = res.prodDate;
                    if (this.accdetails.dt < this.productiondate && this.accdetails.dt) {
                        this.prodValidation = true;
                    }
                    else {
                        this.prodValidation = false;
                    }
                    this.unPrd = false;
                    this.claimedproduct.productionDate = this.productiondate;
                    this.claimedproduct.serialNum = res.serialNo;
                    this.callClaimedProduct();
                })
                .catch(error => {
                    console.log("error", JSON.stringify(this.error));
                    this.unPrd = true;
                })
        }
    }

    get HasExtWarOption() {
        return [

            { label: 'Yes', value: 'Yes' },
            { label: 'No', value: 'No' }
        ];
    }

    repairervalidation = false;
    consumervalidation = false;
    model = true;
    productionNumber = true;
    purchaseDate = true;
    quantity = true;
    extendedWarranty = true;
    subscriptionIdentification = true;
    repairType = true;

    handledDateReceivedFromConsumer(event) {
        var today = new Date();
        this.todayDate = today.toISOString().substring(0, 10);
        this.claimedproduct.DOAConsumer = event.target.value;
        if (event.target.value < this.claimedproduct.purchaseDate) {
            this.consumervalidation = true;
        } else {
            this.consumervalidation = false;
            this.callClaimedProduct();
        }
        if (this.claimedproduct.DOAServiceDesk < this.claimedproduct.DOAConsumer) {
            this.repairervalidation = true;
        } else {
            this.repairervalidation = false;
            this.callClaimedProduct();
        }
        if (this.claimedproduct.DOAConsumer > this.todayDate) {
            this.futurecon = true;
        }
        else {
            this.futurecon = false;
        }
    }

    handledDateReceivedByRepairer(event) {
        var today = new Date();
        this.todayDate = today.toISOString().substring(0, 10);
        this.claimedproduct.DOAServiceDesk = event.target.value;

        if (event.target.value < this.claimedproduct.DOAConsumer) {
            this.repairervalidation = true;
        } else {
            this.repairervalidation = false;
            this.callClaimedProduct();
        }
        if (this.claimedproduct.DOAConsumer < this.claimedproduct.purchaseDate) {
            this.consumervalidation = true;
        } else {
            this.consumervalidation = false;
            this.callClaimedProduct();
        }
        if (event.target.value < this.claimedproduct.purchaseDate) {
            //this.repairervalidationPur = true;
        } else {
            //this.repairervalidationPur = false;
        }

        if (this.claimedproduct.DOAServiceDesk > this.todayDate) {
            this.futurerep = true;
        }
        else {
            this.futurerep = false;
        }
        
       
        this.repairCompDtError = this.claimedproduct.RepairCompDt < this.claimedproduct.DOAServiceDesk;

    }
    handleRCD(event){
        var today = new Date();
        this.todayDate = today.toISOString().substring(0, 10);
        this.claimedproduct.RepairCompDt = event.target.value;
      
        
        this.futureRepairCompDt = this.claimedproduct.RepairCompDt > this.todayDate;
        this.repairCompDtError = this.claimedproduct.RepairCompDt < this.claimedproduct.DOAServiceDesk;
        this.callClaimedProduct();

    }

    fetchVoucher(input){
            fetchVoucher({searchKey: input})
            .then(result => {
                this.dropDownVoucher = result;
            })
      
    }

    showVoucherDropDown = false;
    dropDownVoucher =[];
    searchVoucherNumber(event) {
        const input = event.detail.value.toLowerCase();
        this.handleVoucherClick();
        if(input.length > 0){
            this.fetchVoucher(input);
        }
        this.showVoucherDropDown = true;
        this.lookupVoucherError = input.length > 0 && this.VoucherNumber == '';
    }
    selectVoucherSearchResult(event) {
        const selectedValue = event.currentTarget.dataset.value;
        
        const selectedSearchResult = this.dropDownVoucher.find(
            (product) => product.WC_Voucher_Number__c == selectedValue 
        );
        this.VoucherNumber = selectedSearchResult.WC_Voucher_Number__c;  
        this.showVoucherDropDown = false;
        this.handleVoucherBlur();
        this.accdetails.VoucherNumber = selectedSearchResult.WC_Voucher_Number__c;
        this.claimedproduct.VoucherNumber = selectedSearchResult.WC_Voucher_Number__c;
        this.callClaimedProduct();
    }
    handleMouseModelout(){
        this.showDropDown1 = false;
        this.showVoucherDropDown = false;
    }
    handleMouseExchout(){
        this.showDropDown = false;
        this.showVoucherDropDown = false;
    }
    handleMouseVoucherout(){
        this.showDropDown = false;
        this.showDropDown1 = false;
    }
    handleMouseout(){
        this.showDropDown = false;
        this.showDropDown1 = false;
        this.showVoucherDropDown = false;
    }
   

    callClaimedProduct() {
        const oEvent = new CustomEvent('claimedproduct',
            {
                'detail': { cp: this.claimedproduct }
            }
        );
        this.dispatchEvent(oEvent);
    }

    callspinner(spn) {
        const oEvent = new CustomEvent('loading',
            {
                'detail': { value: spn }
            }
        );
        this.dispatchEvent(oEvent);
    }

}