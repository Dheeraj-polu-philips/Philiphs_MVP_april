import { LightningElement, api,track,wire } from 'lwc';
import getFieldLabel from '@salesforce/apex/WC_ClaimSearchButtonController.getFieldLabel';
import getClaimList from '@salesforce/apex/WC_ClaimSearchButtonController.getClaims';
import getPicklistLabel from '@salesforce/apex/WC_ClaimSearchButtonController.getPicklistLabel';
import getPicklistValues from '@salesforce/apex/WC_ClaimSearchButtonController.getPicklistValues';
import getClaimedProducts from '@salesforce/apex/WC_ClaimSearchButtonController.getClaimedProducts';

export default class wC_Community_ClaimSearchButton extends LightningElement {
    
    error='';
    searchClaimsLabel='';
    searchFilterLabel = '';
    searchResultsLabel = '';
    searchButtonLabel = '';
    cancelButtonLabel = '';
    selectOptionLabel = '';
    // Search Modal variables
    isOpenSearchModal = false;
    isShowDataTable = false;
    isShowDropdown = false;
    currentPage = 1;
    totalRecords = 0;
    recordSize = 10;
    totalPage = 0;
    searchClaimData;
    claimNumber;
    reportingOrgLabel;
    claimedProductLabel;
    claimerClaimIdLabel;
    claimerBatchIdLabel;
    typeOfClaimLabel;
    statusLabel;
    startDateLabel;
    endDateLabel;
    srchLabelDefined = false;

    stringReportingOrg = 'PH';
    sectionLabelValues = ['SC','SF','SR','selectoption'];
    buttonLabelValues = ['Search','Cancel'];
    @track stringClaimedProduct = '';
    stringClaimerClaimId = '';
    stringClaimerBatchId = '';
    stringClaimerRefId = '';
    stringTypeOfClaim = '';
    stringStatus = '';
    stringStartDate = '';
    stringEndDate = '';
    defStartDate = '';
    defEndDate = '';
    @track minDate = '';
    @track maxDate = '';
    @track mapData = {};
    @track claimList = [];
    @track visibleRecords=[];
    @track tableList=[];
    @track claimTypeOptions = [];
    @track statusOptions = [];
    @track claimedProducts;
    @track productsInDropdown;

    /* @description : Connected callback for component */
    connectedCallback() {
        this.defInitStartDate();
        this.defInitEndDate();
        const today = new Date();
        const lastYear = new Date();
        lastYear.setDate(today.getDate() - 365);
        this.minDate = this.formatDate(lastYear);
        this.maxDate = this.formatDate(today);
        /* @description : Method to get Master products list */
        this.getMasterProducts('');
        document.addEventListener('click', this.handleDocumentClick);
    }
    /* @description : Disconnected callback for component */
    disconnectedCallback() {
        document.removeEventListener('click', this.handleDocumentClick);
    }
    /* @description : Method for formatting date values */
    formatDate(date) {
        const year = date.getFullYear();
        const month = ('0' + (date.getMonth() + 1)).slice(-2);
        const day = ('0' + date.getDate()).slice(-2);
        return `${year}-${month}-${day}`;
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
                this.isShowDropdown = true;
            })
            .catch(error => {
                this.error = error;
                this.claimedProducts = undefined;
        });
    }
    /* @description : Wire method to get field labels */
    @wire(getFieldLabel)
    wiredFieldlabel({
        error,
        data
    }){
        if (data) {
            this.record = data;
            this.claimNumber = this.record.Name;
            this.reportingOrgLabel = this.record.WC_Reporting_organization__c;
            this.claimedProductLabel = this.record.WC_Product_Model__c;
            this.claimerClaimIdLabel = this.record.WC_Claim_Id__c;
            this.claimerBatchIdLabel = this.record.WC_Batch_Identification__c;
            this.claimerRefIdLabel = this.record.WC_Your_Reference__c;
            this.typeOfClaimLabel = this.record.WC_ClaimType__c;
            this.statusLabel = this.record.WC_Status__c;
            this.startDateLabel = this.record.WC_PO_Start_Date__c;
            this.endDateLabel = this.record.WC_PO_End_Date__c;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.record = undefined;
        }
    }
    /* @description : Wire method to get section labels */
    @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Section_Names__c', picklistValues: '$sectionLabelValues' })
    wiredSectionLabel({ error, data }) {
        if (data) {
            this.searchClaimsLabel = data['SC'];
            this.searchFilterLabel = data['SF'];
            this.searchResultsLabel = data['SR'];
            this.selectOptionLabel = data['selectoption'];
            this.srchLabelDefined = true;
        } else if (error) {
            console.error('Error:', error);
            this.srchLabelDefined = false;
        }
    }
    /* @description : Wire method to get button labels */
    @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Buttons__c', picklistValues: '$buttonLabelValues' })
    wiredButtonLabel({ error, data }) {
        if (data) {
            this.searchButtonLabel = data['Search'];
            this.cancelButtonLabel = data['Cancel'];
            this.srchLabelDefined = true;
        } else if (error) {
            console.error('Error:', error);
            this.srchLabelDefined = false;
        }
    }
    /* @description : Wire method to get picklist field values */
    @wire(getPicklistValues, { objectName: 'WC_Claim__c', fieldName: 'WC_ClaimType__c'})
    wiredClaimTypeValues({ error, data }) {
        if (data) {
            this.claimTypeOptions = Object.keys(data).map(key => {
                return { label: key, value: data[key] };
            });
        } else if (error) {
            console.error(error);
        }
    }
    /* @description : Wire method to get picklist field values */
    @wire(getPicklistValues, { objectName: 'WC_Claim__c', fieldName: 'WC_Status__c'})
    wiredStatusValues({ error, data }) {
        if (data) {
            this.statusOptions = Object.keys(data).map(key => {
                return { label: key, value: data[key] };
            });
        } else if (error) {
            console.error(error);
        }
    }
    // Search Modal Methods
    /* @description : Method to open search claims modal */
    handleSearchClick(){
        this.isOpenSearchModal = true;
    }
    /* @description : Method to close search claims modal */
    handleCancelSearch(){
        this.isOpenSearchModal = false;
        this.clearFieldValues();
        this.isShowDataTable = false;
        this.isShowDropdown = false;
    }
    /* @description : Method to clear search filter fields */
    clearFieldValues(){
        this.visibleRecords = [];
        this.mapData = {};
        this.stringTypeOfClaim = '';
        this.stringStatus = '';
        this.stringClaimedProduct = '';
        this.stringClaimerBatchId = '';
        this.stringClaimerClaimId = '';
        this.stringClaimerRefId = '';
    }
    /* @description : Method to handle search button click*/
    handleSearch(){
        const allValid = [
            ...this.template.querySelectorAll('lightning-input'),
        ].reduce((validSoFar, inputCmp) => {
            inputCmp.reportValidity();
            return validSoFar && inputCmp.checkValidity();
        }, true);
        if (!allValid) {
            return;
        }
        this.claimList =[];
        this.tableList = [];
        this.visibleRecords = [];
        this.currentPage = 1;
        this.addDataToMap('WC_Reporting_organization__c', this.stringReportingOrg);
        this.addDataToMap('WC_Product_Model__c', this.stringClaimedProduct);
        this.addDataToMap('WC_Claim_Id__c', this.stringClaimerClaimId);
        this.addDataToMap('WC_Batch_Identification__c', this.stringClaimerBatchId);
        this.addDataToMap('WC_Your_Reference__c', this.stringClaimerRefId);
        this.addDataToMap('WC_ClaimType__c', this.stringTypeOfClaim);
        this.addDataToMap('WC_Status__c', this.stringStatus);
        this.addDataToMap('startDate', this.stringStartDate);
        this.addDataToMap('endDate', this.stringEndDate);
        /* @description : Wire Method to get claims */
        getClaimList({
            inputFilterMap: this.mapData
        })
        .then(data => {
            let rows = JSON.parse(JSON.stringify(data));
            this.claimList=rows;
            if (rows != null && rows != undefined) {
                for (let i = 0; i < rows.length; i++) {
                    let dataParse = rows[i];
                    let linkId = "/philipsclaims/s/wc-claim/"+dataParse.Id;
                    var obj = {
                    'tableClaimNumber':(dataParse.Name) ? dataParse.Name : ' ',
                    'tableClaimerClaimId':(dataParse.WC_Claim_Id__c) ? dataParse.WC_Claim_Id__c : ' ',
                    'tableClaimerBatchId':(dataParse.WC_Batch_Identification__c) ? dataParse.WC_Batch_Identification__c: ' ',
                    'tableTypeOfClaim':(dataParse.WC_ClaimType__c) ? dataParse.WC_ClaimType__c : ' ',
                    'tableClaimedProduct':(dataParse && dataParse.WC_Product_Model__r && dataParse.WC_Product_Model__r.Name) ? dataParse.WC_Product_Model__r.Name:' ',
                    'tableStatus':(dataParse.WC_Status__c) ? dataParse.WC_Status__c: ' ',
                    'tablelink': linkId
                   }
                   var temp={...obj};
                   this.tableList.push(temp);
                }
                this.totalPage = Math.ceil(this.tableList.length/Number(this.recordSize));
                this.updateRecords();
                this.isShowDataTable = true;
            }
            this.error = undefined;
        })
        .catch(error => {
            this.error = error;
            this.claimList = undefined;
        })
        const accordion = this.template.querySelector('.search-accordion');
        accordion.activeSectionName = 'dataTable';
        this.isShowDataTable = true;
    }
    /* @description : Methods to handle pagination */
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
    /* @description : Methods to default start and end dates */
    defInitStartDate(){
        var startDatee = new Date(new Date() - (90 * 24 * 60 * 60 * 1000)); //added 90 days to todays date
        this.stringStartDate = startDatee.toISOString().substring(0, 10);
        this.defStartDate = this.stringStartDate;
    }
    defInitEndDate(){
        var endDate = new Date(new Date()).toISOString().substring(0, 10); //todays date
        this.stringEndDate = endDate;
        this.defEndDate = endDate;
    }
    /* @description : Methods to handle field inputs */
    addDataToMap(key, value) {
        this.mapData[key] = value;
    }
    handleClaimerClaimId(event){
        this.stringClaimerClaimId = event.target.value;
    }
    handleClaimerBatchId(event){
        this.stringClaimerBatchId = event.target.value;
    }
    handleStartDate(event){
        this.stringStartDate = event.target.value;
    }
    handleEndDate(event){
        this.stringEndDate = event.target.value;
    }
    handleStatus(event){
        this.stringStatus = event.target.value;
    }
    handleClaimerRefId(event){
        this.stringClaimerRefId = event.target.value;
    }
    handleTypeOfClaim(event){
        this.stringTypeOfClaim = event.target.value;
    }
    /* @description : Methods to handle Master products type ahead filtering */
    handleFilterProducts(event) {
        this.stringClaimedProduct = '';
        const searchKey = event.target.value.toLowerCase();
        this.productsInDropdown = [];
        this.getMasterProducts(searchKey);
    }
    handleProductFocus(event) {
        event.stopPropagation();
        this.isShowDropdown = true;
    }
    handleClaimedProduct(event){
        event.stopPropagation();
        this.stringClaimedProduct = event.target.dataset.id;
        const selectedRecord = this.claimedProducts.find(record => record.Id === this.stringClaimedProduct);
        if (selectedRecord) {
            this.template.querySelector('.search-input').value = selectedRecord.Name;
        }
        this.isShowDropdown = false;
    }
    handleDocumentClick = (event) => {
        if (!this.template.contains(event.target)) {
          this.isShowDropdown = false;
        }
    }
}