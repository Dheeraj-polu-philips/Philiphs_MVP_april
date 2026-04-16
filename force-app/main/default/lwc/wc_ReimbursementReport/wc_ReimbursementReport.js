import {LightningElement, api, wire, track} from 'lwc';
import getClaimList from '@salesforce/apex/WC_ReimbursementController.getClaims';
import getReportingOrg from '@salesforce/apex/WC_ReimbursementController.getReportingOrg';
import getFieldLabel from '@salesforce/apex/WC_ReimbursementController.getFieldLabel';
import SHEETJS from '@salesforce/resourceUrl/SheetJs';
import { loadScript } from 'lightning/platformResourceLoader';
import getColoumnLabel from '@salesforce/apex/WC_ReimbursementController.getColoumnLabel';
import getPicklistLabel from '@salesforce/apex/WC_ClaimSearchButtonController.getPicklistLabel';
import getClaimedProducts from '@salesforce/apex/WC_ClaimSearchButtonController.getClaimedProducts';

export default class ReimbursementReport extends LightningElement {
    
    stringSearchRO = '';
    stringSearchPOR = '';
    stringSearchBN = '';
    stringSearchCN = '';
    stringSearchModel = '';
    stringSearchYR = '';
    stringSearchRSD = '';
    stringSearchRED = '';
    stringSearchRej = '';
    @track mapData = {};
    @track claimList = [];
    @track claimDetail = [];
    @track isShowModal = false;
    isShowDataTable = false;
    isShowDropdown = false;

    reportingOrgLable;
    purchaseOrderNumLable;
    batchNumberLable;
    claimNumberLable;
    modelLable;
    yourRefeLable;
    rejectedLable;
    poStartDate;
    poEndDate;
    POStartDte;
    POEndDte;

    currentPage = 1;
    totalRecords = 0;
    recordSize = 10;
    totalPage = 0;
    error;
    isExportDisabled = true;
    sheetJsInitialized = false;
    isReadonly = false;
    claimerId;
    totalAmount;
    vendorNum;
    PoNumber;
    NoClaims;
    PODate;
    rejectionReason;
    purchaseOrgnisation;
    ReimbursementNumber;
    claimNum;
    labourCharges;
    handlingCollectionPoint;
    handlingProductExchange;
    handlingRefundCharge;
    handlingRepairCharges;
    homeServiceCharges;
    sparePartCharges;
    smallMaterialCharges;

    addiLabor;
    homeService;
    AmountNTFCheck;
    otherPerunit;
    OtherPerValue;
    pickserviceperUnit;
    pickserviceperValue;
    publicTransPort;
    refundPerUnit;
    sparePartPerValue;
    sparepartPerunit;
    transportperUnit;
    transportperValue;
    transportVoucher1;
    currencyCode;
    managementFee;

    tempList=[];
    visibleRecords=[];
    dataset=[];
    tableList=[];
    filteredRecord=[];
    @track claimedProducts;
    @track productsInDropdown;
    @track filteredProducts;
    ReimbursementReportLabel = '';
    searchlabel ='';
    exportlabel ='';
    placeholder = '';
    searchFilterLabel;
    searchResultsLabel;
    activeSectionName='A';
    POValue ='';
    options = [];
    poExclusion = false;
    loadComponent=false;
    claimerCategory='';

    @track isButtonDisabled = false; // added
    connectedCallback(){
        this.poInitStartDate();
        this.poInitEndDate();
        if (!this.sheetJsInitialized) {
            loadScript(this, SHEETJS)
                .then(() => {
                    this.sheetJsInitialized = true;
                })
                .catch((error) => {
                    console.error('Error loading SheetJS', error);
                });
        }
        this.getMasterProducts('');
    }
    get today() {
        return new Date().toISOString().split('T')[0]; // returns YYYY-MM-DD
    }
    getMasterProducts(searchKey){
        getClaimedProducts({ searchKey : searchKey })
            .then(result => {
                this.claimedProducts = result;
                this.error = undefined;
                if(this.claimedProducts.length == 0){
                    this.isShowDropdown = false;
                    return;
                }
                this.productsInDropdown = this.claimedProducts;
            })
            .catch(error => {
                this.error = error;
                this.claimedProducts = undefined;
        });
    }
    poInitStartDate(){
        var poStartDatee = new Date(new Date() - (90 * 24 * 60 * 60 * 1000)); //added 90 days to todays date
        this.stringSearchRSD = poStartDatee.toISOString().substring(0, 10);
        this.poStartDate = this.stringSearchRSD;
    }
    poInitEndDate(){
        var poEndDatee = new Date(new Date()).toISOString().substring(0, 10); //todays date
        this.stringSearchRED = poEndDatee;
        this.poEndDate = poEndDatee;
    }

    addDataToMap(key, value) {
        this.mapData[key] = value;
    }

    handleSearchRO(event) {
        this.stringSearchRO = event.target.value;
    }

    handleSearchPOR(event) {
        this.stringSearchPOR = event.target.value;
    }

    handleSearchBN(event) {
        this.stringSearchBN = event.target.value;
    }

    handleSearchCN(event) {
        this.stringSearchCN = event.target.value;
    }

    handleSearchYR(event) {
        this.stringSearchYR = event.target.value;
    }

    handleSearchRSD(event) {
        this.stringSearchRSD = event.target.value;
        if (this.stringSearchRSD <= this.today && this.stringSearchRED <= this.today) {
            this.isButtonDisabled = false;
        } else {
            this.isButtonDisabled = true;
        }
    }

    handleSearchRED(event) {
        this.stringSearchRED = event.target.value;
        if (this.stringSearchRED <= this.today && this.stringSearchRSD <= this.today) {
            this.isButtonDisabled = false;
        } else {
            this.isButtonDisabled = true;
        }
    }

    handleSearchRej(event) {
        this.stringSearchRej = event.target.value;
    }

    handleSubmit() {
        this.claimList =[];
        this.tableList = [];
        this.tempList =[];
        this.currentPage = 1;
        this.addDataToMap('WC_Reporting_organization__c', this.stringSearchRO);
        this.addDataToMap('WC_PO_Number__r.Name', this.stringSearchPOR);
        this.addDataToMap('WC_Batch_Identification__c', this.stringSearchBN);
        this.addDataToMap('WC_Claim_Id__c', this.stringSearchCN);
        this.addDataToMap('WC_Product_Model__c', this.stringSearchModel);
        this.addDataToMap('WC_Your_Reference__c', this.stringSearchYR);
        this.addDataToMap('POSTARTD', this.stringSearchRSD);
        this.addDataToMap('POENDD', this.stringSearchRED);
        if (this.stringSearchRej != null && this.stringSearchRej != '') {
            if (this.stringSearchRej == 'Yes') {
                this.addDataToMap('WC_Status__c', 'Rejected');
            }else if(this.stringSearchRej == 'No') {
                this.addDataToMap('WC_Status__c', 'Not Rejected');
            }
        }
        getClaimList({
                inputFilterMap: this.mapData
            })
            .then(data => {
                let rows = JSON.parse(JSON.stringify(data));
                this.claimList =rows;
                if (rows != null && rows != undefined) {
                    for (let i = 0; i < rows.length; i++) {
                        let dataParse = rows[i];
                        if(dataParse.WC_POExclusion__c){
                            this.POValue=dataParse.WC_PO_Exclusion__c;
                            this.poExclusion=true;
                        }
                        else{
                                this.POValue = (dataParse && dataParse.WC_PO_Number__r && dataParse.WC_PO_Number__r.WC_PO_Identification__c) ? dataParse.WC_PO_Number__r.WC_PO_Identification__c:' ';
                                this.poExclusion=false;
                        }
                        var obj = {
                            'tableClaimerId':dataParse.Name,
                            'claimLink':"/philipsclaims/s/wc-claim/" + dataParse.Id,
                            'claimerClaimIden':dataParse.WC_Claim_Id__c,
                            'claimerBatchIden':dataParse.WC_Batch_Identification__c,
                            'claimedProd':dataParse.WC_Product_Model__r?.Name || '',
                            'tablePONum':this.POValue,
                            'tableConfirmDate':(dataParse && dataParse.WC_PO_Number__r && dataParse.WC_PO_Number__r.WC_Confirmation_Date__c) ? dataParse.WC_PO_Number__r.WC_Confirmation_Date__c:' ',
                            'tableTotalAmount':dataParse.wc_Total_Amount_cur__c,
                            'tablelink':"/philipsclaims/s/wc-purchase-order/" + dataParse.WC_PO_Number__c,
                            'poExclusionStatus':this.poExclusion
                        }
                        var temp={...obj};
                        this.tableList.push(temp);
                    }
                    //this.claimList = rows;
                    this.totalPage = Math.ceil(this.tableList.length/Number(this.recordSize));
                    this.updateRecords();
                    const accordion = this.template.querySelector('.search-accordion');
                    accordion.activeSectionName = 'B';
                    this.isShowDataTable = true;
                    if(this.tableList.length <=0){
                        this.isExportDisabled = true;
                    }else{
                        this.isExportDisabled = false;
                    }
                   // this.isExportDisabled=false;
                }
                this.error = undefined;
            })
            .catch(error => {
                this.error = error;
                this.claimList = undefined;
            })

    }

    @wire(getReportingOrg)
    wiredReportingOrg({
        error,
        data
    }) {
        if (data) {
            this.stringSearchRO = data.Account.WC_Reporting_Organization__c;
            this.claimerCategory = data.Account.WC_Claimer_Category__c;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.record = undefined;
        }
    }

    @wire(getFieldLabel)
    wiredFieldlabel({
        error,
        data
    }) {
        if (data) {
            this.record = data;
            this.claimNum = this.record.Name;
            this.reportingOrgLable = this.record.WC_Reporting_organization__c;
            this.purchaseOrderNumLable = this.record.WC_PO_Number__c;
            this.batchNumberLable = this.record.WC_Batch_Identification__c;
            this.claimNumberLable = this.record.WC_Claim_Id__c;
            this.modelLable = this.record.WC_Product_Model__c;
            this.yourRefeLable = this.record.WC_Your_Reference__c;
            this.rejectedLable = this.record.WC_Rejected__c;
            this.POStartDte = this.record.WC_PO_Start_Date__c;
            this.POEndDte = this.record.WC_PO_End_Date__c;
            this.claimerId = this.record.WC_Claimer_Id__c;
            this.totalAmount = this.record.wc_Total_Amount_cur__c;
            this.labourCharges = this.record.wc_Labour_charges_cur__c;
            this.handlingCollectionPoint = this.record.wc_Handling_Collection_Point_charges_cur__c;
            this.handlingProductExchange = this.record.wc_Handling_Product_Exchange_charges_cur__c;
            this.handlingRefundCharge = this.record.wc_Handling_Refund_Charges_cur__c;
            this.handlingRepairCharges = this.record.wc_Handling_repair_charges_cur__c;
            this.homeServiceCharges = this.record.wc_Home_Service_charges_cur__c;
            this.sparePartCharges = this.record.wc_Spare_Part_charges_cur__c;
            this.smallMaterialCharges = this.record.wc_Small_Material_Charges_cur__c;
            this.addiLabor = this.record.WC_Amount_Addi_Labor__c;
            this.homeService = this.record.WC_Amount_Home_service__c;
            this.AmountNTFCheck = this.record.WC_Amount_NTF_Check__c;
            this.otherPerunit = this.record.WC_Amount_Other_Per_Unit__c;
            this.OtherPerValue = this.record.WC_Amount_Other_Per_Value__c;
            this.pickserviceperUnit = this.record.WC_Amount_Pickup_service_per_unit__c;
            this.pickserviceperValue = this.record.WC_Pick_Up_Service_per_value__c;
            this.publicTransPort = this.record.WC_Amount_Public_Transport_Consumer__c;
            this.refundPerUnit = this.record.WC_Amount_Refund_per_unit__c;
            this.sparePartPerValue = this.record.WC_Spare_Part_sundries_per_unit__c;
            this.sparepartPerunit = this.record.WC_Spare_part_sundries_Per_Value__c;
            this.transportperUnit = this.record.WC_Transport_per_Unit__c;
            this.transportperValue = this.record.WC_Transport_per_Value__c;
            this.rejectionReason = this.record.WC_Claim_Rejection_reason__c; 
            this.currencyCode = this.record.CurrencyIsoCode;
            this.managementFee = this.record.WC_Management_Fees__c;
            this.error = undefined;
            this.loadComponent=true;
        } else if (error) {
            this.error = error;
            this.record = undefined;
        }
    }

    previousHandler() {
        if (this.currentPage > 1) {
            this.currentPage = this.currentPage - 1;
            this.updateRecords();
        }
    }
    get disablePrevious() {
        return this.currentPage <= 1;
    }
    get disableNext() {
        return this.currentPage >= this.totalPage;
    }
    previousHandler() {
        if (this.currentPage > 1) {
            this.currentPage = this.currentPage - 1;
            this.updateRecords();
        }
    }
    nextHandler() {
        if (this.currentPage < this.totalPage) {
            this.currentPage = this.currentPage + 1;
            this.updateRecords();
        }
    }
    updateRecords() {
        const start = (this.currentPage - 1) * this.recordSize;
        const end = this.recordSize * this.currentPage;
        this.visibleRecords = this.tableList.slice(start, end);
        this.dispatchEvent(new CustomEvent('update', {
            detail: {
                records: this.visibleRecords
            }
        }))
    }
    handleSearch(event) {
        const searchKey = event.target.value.toLowerCase();
        if (searchKey) {
            this.visibleRecords = this.tableList;
            if (this.visibleRecords) {
                let searchRecords = [];
                for (let record of this.visibleRecords) {
                    let valuesArray = Object.values(record);
                    for (let val of valuesArray) {
                        let strVal = String(val);
                        if (strVal) {
                            if (strVal.toLowerCase().includes(searchKey)) {
                                searchRecords.push(record);
                                break;
                            }
                        }
                    }
                }
                this.visibleRecords = searchRecords;
                this.setRecords2(this.visibleRecords);
            }
        } else {
            this.visibleRecords = this.tableList;
            this.setRecords2(this.visibleRecords);
        }
    }

    handleExport() {
        this.checkLabelList();
        if (this.claimList != null && this.claimList != undefined && this.claimList.length > 0) {
            this.isExportDisabled = true;
            const ws = XLSX.utils.json_to_sheet(this.tempList);
            const wb = XLSX.utils.book_new();
            XLSX.utils.book_append_sheet(wb, ws, 'Data');
            XLSX.writeFile(wb, 'ExportedData.xlsx');
        }
        this.claimList =[];
        this.tableList = [];
        this.tempList =[];
    }
    @wire(getColoumnLabel)
    wiredColoumlabel({error,data}) {
        if (data) {
            this.record = data;
            this.vendorNum = this.record.WC_Vendor_Number__c;
            this.PoNumber = this.record.Name;
            this.NoClaims = this.record.WC_No_Of_Claims__c;
            this.PODate = this.record.WC_Confirmation_Date__c;
            this.purchaseOrgnisation = this.record.wc_Purchase_Organization__c;
            this.ReimbursementNumber = this.record.WC_Reimbursement_Number__c;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.record = undefined;
        }
    }
    checkLabelList(){
        let rows = JSON.parse(JSON.stringify(this.claimList));
        for(let i = 0; i < rows.length; i++){
            var obj = {
                [this.claimerId]: rows[i].Account__r.WC_Claimer_Id__c,
                [this.purchaseOrgnisation]:(rows[i].WC_PO_Number__r != undefined && rows[i].WC_PO_Number__r != null && rows[i].WC_PO_Number__r.wc_Purchase_Organization__r!= null ) ? rows[i].WC_PO_Number__r.wc_Purchase_Organization__r.Name :' ',
                [this.vendorNum]: (rows[i].WC_PO_Number__r == undefined || rows[i].WC_PO_Number__r == null) ? ' ' : rows[i].WC_PO_Number__r.WC_Vendor_Number__c,
                [this.PoNumber] :(rows[i].WC_POExclusion__c == false) ? rows[i].WC_PO_Number__r.WC_PO_Identification__c :rows[i].WC_PO_Exclusion__c,
                [this.claimNumberLable]:rows[i].WC_Claim_Id__c,
                [this.batchNumberLable]:(rows[i].WC_PO_Number__r == undefined || rows[i].WC_PO_Number__r == null) ? ' ':rows[i].WC_Batch_Identification__c,
                [this.ReimbursementNumber]: (rows[i].WC_PO_Number__r == undefined || rows[i].WC_PO_Number__r == null) ? ' ' :rows[i].WC_PO_Number__r.WC_Reimbursement_Number__c,
                [this.PODate]: (rows[i].WC_PO_Number__r == undefined || rows[i].WC_PO_Number__r == null) ? ' ' :rows[i].WC_PO_Number__r.WC_Confirmation_Date__c,
                [this.claimNum]: rows[i].Name,
                [this.yourRefeLable]: rows[i].WC_Your_Reference__c,
                [this.modelLable]:rows[i].WC_Product_Model__r?.Name ||'',
                [this.rejectedLable]:rows[i].WC_Status__c == 'Rejected' ? 'Yes' : 'No',
                [this.rejectionReason]:rows[i].WC_Claim_Rejection_reason__c,
                [this.currencyCode]:rows[i].CurrencyIsoCode,
                [this.managementFee]:rows[i].WC_Management_Fees__c,
                [this.totalAmount]: this.claimerCategory === 'CA07' ? ((rows[i].wc_Total_Amount_cur__c || 0)-(rows[i].WC_Management_Fees__c || 0)):(rows[i].wc_Total_Amount_cur__c||0),
                [this.labourCharges]: rows[i].wc_Labour_charges_cur__c,
                [this.handlingCollectionPoint]: rows[i].wc_Handling_Collection_Point_charges_cur__c,
                [this.handlingProductExchange]: rows[i].wc_Handling_Product_Exchange_charges_cur__c,
                [this.handlingRefundCharge]: rows[i].wc_Handling_Refund_Charges_cur__c,
                [this.handlingRepairCharges]: rows[i].wc_Handling_repair_charges_cur__c,
                [this.homeServiceCharges]: rows[i].wc_Home_Service_charges_cur__c,
                [this.sparePartCharges]: rows[i].wc_Spare_Part_charges_cur__c,
                [this.smallMaterialCharges]: rows[i].wc_Small_Material_Charges_cur__c,
                [this.addiLabor]: rows[i].WC_Amount_Addi_Labor__c,
                [this.homeService]: rows[i].WC_Amount_Home_service__c,
                [this.AmountNTFCheck]: rows[i].WC_Amount_NTF_Check__c,
                [this.otherPerunit]: rows[i].WC_Amount_Other_Per_Unit__c,
                [this.OtherPerValue]: rows[i].WC_Amount_Other_Per_Value__c,
                [this.pickserviceperUnit]: rows[i].WC_Amount_Pickup_service_per_unit__c,
                [this.pickserviceperValue]: rows[i].WC_Pick_Up_Service_per_value__c,
                [this.publicTransPort]: rows[i].WC_Amount_Public_Transport_Consumer__c,
                [this.refundPerUnit]: rows[i].WC_Amount_Refund_per_unit__c,
                [this.sparePartPerValue]: rows[i].WC_Spare_Part_sundries_per_unit__c,
                [this.sparepartPerunit]: rows[i].WC_Spare_part_sundries_Per_Value__c,
                [this.transportperUnit]: rows[i].WC_Transport_per_Unit__c,
                [this.transportperValue]: rows[i].WC_Transport_per_Value__c,
              }
              if (this.claimerCategory === 'CA07') {
                 delete obj[this.managementFee];
              }
              var temp={...obj};
              this.tempList.push(temp);
        }
    }
    setRecords2(data){
        if(data){
            this.totalRecords = data;
            this.recordSize = Number(this.recordSize);
            this.totalPage = Math.ceil(this.visibleRecords.length/this.recordSize);
            this.updateRecords2();
        }
    }
    updateRecords2(){
        const start = (this.currentPage-1)*this.recordSize;
        const end = this.recordSize*this.currentPage;
        this.visibleRecords = this.visibleRecords.slice(start, end);
        this.dispatchEvent(new CustomEvent('update',{ 
            detail:{ 
                records:this.visibleRecords
            }
        }))
    }

    @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Section_Names__c', picklistValues: ['RR','Yes','No','selectoption'] })
    wiredSectionLabels({ error, data }) {
        if (data) {
            this.ReimbursementReportLabel = data['RR'];
            this.placeholder = data['selectoption'];
            this.options = [...this.options, { label: data['selectoption'], value: 'selectoption' }];
            this.options = [...this.options, { label: data['Yes'], value: 'Yes' }];
            this.options = [...this.options, { label: data['No'], value: 'No' }];
        } else if (error) {
            console.error('Error:', error);
        }
    }

    @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Buttons__c', picklistValues: ['Search','Export'] })
    wiredButtonLabels({ error, data }) {
        if (data) {
            this.searchlabel = data['Search'];
            this.exportlabel = data['Export'];
        } else if (error) {
            console.error('Error:', error);
        }
    }
    handleFilterProducts(event) {
        this.stringSearchModel = '';
       const searchKey = event.target.value.toLowerCase();
        this.productsInDropdown = [];
        this.isShowDropdown = true;
        this.getMasterProducts(searchKey);
    }
    handleProductFocus(event) {
        this.clearBlurTimeout(this.blurTimeout);
        this.isShowDropdown = true;
    }
    clickedProduct = '';
    handleClaimedProduct(event){
        this.clickedProduct = event.target.dataset.id;
        const selectedRecord = this.claimedProducts.find(record => record.Id === this.clickedProduct);
        this.stringSearchModel = selectedRecord.Id;
        if (selectedRecord) {
            this.template.querySelector('.search-input').value = selectedRecord.Name;
        }
        this.isShowDropdown = false;
        this.clearBlurTimeout();
    }
    blurTimeout;
    handleBlur(event) {
        this.blurTimeout = setTimeout(() => {
            this.isShowDropdown = false;
            if(!this.clickedProduct || this.clickedProduct == ''){
                this.template.querySelector('.search-input').value = '';
            }
        }, 1000); // Adjust the delay as needed
    }
    clearBlurTimeout() {
        clearTimeout(this.blurTimeout);
    }
    @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Section_Names__c', picklistValues: ['SF','SR'] })
    wiredSectionLabelForAccordian({ error, data }) {
        if (data) {
            this.searchFilterLabel = data['SF'];
            this.searchResultsLabel = data['SR'];
        } else if (error) {
            console.error('Error:', error);
            this.srchLabelDefined = false;
        }
    }
}