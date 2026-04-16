import {LightningElement, api, wire, track} from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getClaimList from '@salesforce/apex/WC_ExchangeController.getClaims';
import getFieldLabel from '@salesforce/apex/WC_ExchangeController.getFieldLabel';
import SHEETJS from '@salesforce/resourceUrl/SheetJs';
import { loadScript } from 'lightning/platformResourceLoader';


export default class ExchangeReport extends LightningElement {
	
 	// @description : This method is used for showing the staus values as Yes or No to the user with translations for different language
	get options() {
		return [{
				label: this.yesLabel,
				value: 'Yes'
			},
			{
				label: this.noLabel,
				value: 'No'
			},
		];
	}
	// @description : This method is used for showing the type of Claims to the user with translations for different language
	get optionsTypeOfClaims() {
		return [{
				label: this.physExchLabel,
				value: 'E'
			},
			{
				label: this.creditExchLabel,
				value: '1'
			},
		];
	}
	//variable initialization
	stringSearchTypeOfClaim = 'E';
	stringSearchRO = '';
	stringSearchBN = '';
	stringSearchClaimNumber='';
	stringSearchYR = '';
	stringSearchRSD = '';
	stringSearchSAPON = '';
	stringSearchRED = '';
	stringSearchSAPBN = '';
	stringSearchRej = '';
	stringRejectPlaceHolder = '';
	@track minDate = '';
	@track maxDate = '';    

	@track mapData = {};
	@track claimList = [];
	isShowDataTable = false;
	isPhysicalExchange = false;
	iscreditExchange = false;
	@track isAvailable = false;

	reportingOrgLabel;
	batchNumberLabel;
	claimNumberLabel;
	ClaimerNameLabel;
	modelLabel;
	replacementModelLabel;
	claimCreatedDateLabel;
	salesfClaimNumber;
	serialNumberLabel;
	yourRefeLabel;
	rejectedLabel;
	typeOfClaimLabel;
	POStartDteLabel;
	POEndDteLabel;
	sapCreditOrderNumberLabel;
	sapFOCOrderNumberLabel;
	creditsapDocumentNumberLabel;
	focsapDocumentNumberLabel;
	searchLabel;
	exchangeReportLabel;
	trackingURLLabel;
	ceCreatedDateLabel;
	focCreateddateLabel; 
	focreqDeliveryDateLabel;
	focactualDeliDateLabel;
	creditOrderdateLabel;
	customerNumberLabel;
	claimerIdLabel;
	shipToLabel;
	loggedInUserCountry;
	loggedInUserLanguage;
	physExchLabel;
	exportLabel;
	creditExchLabel;
	yesLabel;
	noLabel;
	searchFilterLabel;
	searchResultLabel;

	currentPage = 1;
	totalRecords = 0;
	recordSize = 10;
	totalPage = 0;
	error;
	isExportDisabled = true;
	sheetJsInitialized = false;
	isReadonly = false;
	rejectionReasonLabel;
	reportingOrganization;

	tempList=[];
	visibleRecords=[];
	dataset=[];
	tableList=[];

	connectedCallback(){
		if (!this.sheetJsInitialized) {
			loadScript(this, SHEETJS)
				.then(() => {
					this.sheetJsInitialized = true;
				})
				.catch((error) => {
					console.error('Error loading SheetJS', error);
				});
		}
			const today = new Date();
			const lastYear = new Date();
			lastYear.setDate(today.getDate() - 365);
			this.minDate = this.formatDate(lastYear);
			this.maxDate = this.formatDate(today);
			this.isPhysicalExchange = true;
			this.iscreditExchange = false;
	}
	//@description :This method is used for giving the current date time which will be used in excel naming once the user downloads it
	formattedDateTime() {
		const now = new Date();
		
		const day = String(now.getDate()).padStart(2, '0');
		const month = String(now.getMonth() + 1).padStart(2, '0'); // Months are 0-indexed
		const year = String(now.getFullYear()).slice(-2); // Get last two digits of year
		const hours = String(now.getHours()).padStart(2, '0');
		const minutes = String(now.getMinutes()).padStart(2, '0');
		const seconds = String(now.getSeconds()).padStart(2, '0');
		
		return `${day}-${month}-${year}_${hours}:${minutes}:${seconds}`;
	}

	//@description :This method is used for setting the start date 90 days before from todays date on UI
	get poStartDate() {
		var poStartDatee = new Date(new Date() - (90 * 24 * 60 * 60 * 1000)); //added 90 days to todays date
		this.stringSearchRSD = poStartDatee.toISOString().substring(0, 10);
		var poStartDate = this.stringSearchRSD;
		return poStartDate;
	}
	//@description :This method is used for setting the end date for today's date on UI
	get poEndDate() {
		var poEndDate = new Date(new Date()).toISOString().substring(0, 10); //todays date
		this.stringSearchRED = poEndDate;
		return poEndDate;
	}
	//@description :This method is used for formatting the date to pass from UI to backend
	formatDate(date) {
		const year = date.getFullYear();
		const month = ('0' + (date.getMonth() + 1)).slice(-2);
		const day = ('0' + date.getDate()).slice(-2);
		return `${year}-${month}-${day}`;
	}

	addDataToMap(key, value) {
		this.mapData[key] = value;
	}
	//@description :This method is used once the user changes the Type Of Claim from picklist on UI
	handleSearchTypeOfClaim(event) {
		this.stringSearchTypeOfClaim = event.target.value;
		this.isShowDataTable = false;
		this.isExportDisabled=true;
		this.claimList =[];
		this.tableList = [];
		this.tempList=[];
		if(this.stringSearchTypeOfClaim == 'E'){
			this.isPhysicalExchange = true;
			this.iscreditExchange = false;
		}else{
			this.iscreditExchange = true;
			this.isPhysicalExchange = false;
		}   
	}

	handleSearchRO(event) {
		this.stringSearchRO = event.target.value;
	}

	handleSearchCustNumber(event){
		this.stringSearchCustNumber = event.target.value;
	}

	handleSearchBN(event) {
		this.stringSearchBN = event.target.value;
	}

	handleSearchClaimNumber(event){
		this.stringSearchClaimNumber = event.target.value;
	}

	handleSearchYR(event) {
		this.stringSearchYR = event.target.value;
	}

	handleSearchRSD(event) {   
			this.stringSearchRSD = event.target.value;
	}

	handleSearchOrderNumber(event) {
		this.stringSearchSAPON = event.target.value;
	}

	handleSearchRED(event) {
		this.stringSearchRED = event.target.value;
	}

	handleSearchDocumentNumber(event){
		this.stringSearchSAPBN = event.target.value;
	}

	handleSearchRej(event) {
		this.stringSearchRej = event.target.value;
	}

	formatDateToYyyyMmDd(datetime) {
		const date = new Date(datetime);
		const year = date.getFullYear();
		const month = String(date.getMonth() + 1).padStart(2, '0'); // Ensure two digits
		const day = String(date.getDate()).padStart(2, '0'); // Ensure two digits
		return `${year}-${month}-${day}`;
	}
	
	//@description :This method is used once the user selects all the filter values and click on Search button
	handleSubmit() {
		const allValid = [
			...this.template.querySelectorAll('lightning-input'),
		].reduce((validSoFar, inputCmp) => {
			inputCmp.reportValidity();
			return validSoFar && inputCmp.checkValidity();
		}, true);
		if (!allValid) {
			const event = new ShowToastEvent({
				title: 'Error',
				message: 'Please select valid Start date and End date!',
				variant: 'error',
				mode: 'dismissable'
			});
			this.dispatchEvent(event);
			return;
		}
		this.claimList =[];
		this.tableList = [];
		this.tempList=[];
		this.addDataToMap('WC_ClaimType__c', this.stringSearchTypeOfClaim);
		this.addDataToMap('WC_Reporting_organization__c', this.stringSearchRO);
		this.addDataToMap('WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c',this.stringSearchCustNumber);
		this.addDataToMap('WC_Batch_Identification__c', this.stringSearchBN);
		this.addDataToMap('WC_Claim_Id__c', this.stringSearchClaimNumber);
		this.addDataToMap('WC_Your_Reference__c', this.stringSearchYR);
		this.addDataToMap('POSTARTD', this.stringSearchRSD);
		this.addDataToMap('POENDD', this.stringSearchRED);
		if(this.iscreditExchange == true){
			this.addDataToMap('WC_Credit_Order_Number__c', this.stringSearchSAPON);
			this.addDataToMap('WC_Credit_Billing_Number__c', this.stringSearchSAPBN);
		}else{
			this.addDataToMap('WC_FOC_Order_Number__c', this.stringSearchSAPON);
			this.addDataToMap('WC_FOC_Document_Number__c', this.stringSearchSAPBN);
		}
		if (this.stringSearchRej != null && this.stringSearchRej != '') {
			if (this.stringSearchRej == 'Yes') {
				this.addDataToMap('WC_Status__c', 'Rejected');
			} else {
				this.addDataToMap('WC_Status__c', 'Not Rejected');
			}
		}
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
					'salesforceId': dataParse.Id,
					'tablelink': linkId,
					'salesfClaimNumber' : dataParse.Name,
					'tableFOCTrackingId' : (dataParse.WC_FOC_Track_Info__c == undefined || dataParse.WC_FOC_Track_Info__c == null) ? '':dataParse.WC_FOC_Track_Info__c,
					'tableClaimerId':(dataParse.Account__r.WC_Claimer_Id__c == undefined || dataParse.Account__r.WC_Claimer_Id__c == null) ? '':dataParse.Account__r.WC_Claimer_Id__c,
					'tableCustomerNumber': (dataParse.WC_Dealer_Ship_To_Identification__c == undefined || dataParse.WC_Dealer_Ship_To_Identification__c == null  || dataParse.WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c == undefined || dataParse.WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c == null) ? '':dataParse.WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c,
					'tableBatchNumber':(dataParse.WC_Batch_Identification__c == undefined || dataParse.WC_Batch_Identification__c == null) ? '':dataParse.WC_Batch_Identification__c,
					'tableClaimNumber':(dataParse.WC_Claim_Id__c == undefined || dataParse.WC_Claim_Id__c == null) ? '':dataParse.WC_Claim_Id__c,
					'tableCOCreatedDate' : (dataParse.WC_OrderCreateDate_CO__c == undefined || dataParse.WC_OrderCreateDate_CO__c == null) ? '': dataParse.WC_OrderCreateDate_CO__c,   
					'tableFOCCreatedDate' : (dataParse.WC_OrderCreateDate_FOC__c == undefined || dataParse.WC_OrderCreateDate_FOC__c == null) ? '':dataParse.WC_OrderCreateDate_FOC__c,
					'tablesapOrderNumberCredit':(dataParse.WC_Credit_Order_Number__c == undefined || dataParse.WC_Credit_Order_Number__c == null) ? '':dataParse.WC_Credit_Order_Number__c,
					'tablesapOrderNumberPhyEx':(dataParse.WC_FOC_Order_Number__c == undefined || dataParse.WC_FOC_Order_Number__c == null) ? '':dataParse.WC_FOC_Order_Number__c,
					'tablecreditDocumentNumber':(dataParse.WC_Credit_Billing_Number__c == undefined || dataParse.WC_Credit_Billing_Number__c == null) ? '':dataParse.WC_Credit_Billing_Number__c,
					'tablefocDocumentNumber':(dataParse.WC_FOC_Document_Number__c == undefined || dataParse.WC_FOC_Document_Number__c == null) ? '':dataParse.WC_FOC_Document_Number__c,
					'tableTrackingURL' : (dataParse.WC_FOC_Tracking_URL_New__c == undefined || dataParse.WC_FOC_Tracking_URL_New__c == null) ? '':dataParse.WC_FOC_Tracking_URL_New__c,
					'tablefocReqDeliveryDate' : (dataParse.WC_FOC_Requested_Delivery_Date__c == undefined || dataParse.WC_FOC_Requested_Delivery_Date__c == null) ? '':dataParse.WC_FOC_Requested_Delivery_Date__c,
					'tablefocActReqDeliveryDate' : (dataParse.WC_FOC_Actual_Delivery_Date__c == undefined || dataParse.WC_FOC_Actual_Delivery_Date__c == null) ? '':dataParse.WC_FOC_Actual_Delivery_Date__c,
					'tablecredditOrderdate':(dataParse.WC_Credit_Order_Date__c == undefined || dataParse.WC_Credit_Order_Date__c == null) ? '':dataParse.WC_Credit_Order_Date__c
				   }
				   var temp={...obj};
				   this.tableList.push(temp);
				}
			   
				this.totalPage = Math.ceil(this.tableList.length/Number(this.recordSize));
				this.updateRecords();
				this.isShowDataTable = true;
				this.isExportDisabled=false;
				const accordion = this.template.querySelector('.search-accordion');
				accordion.activeSectionName = 'dataTable';
			}
			this.error = undefined;
		})
		.catch(error => {
			this.error = error;
			this.claimList = undefined;
		})
	}
	//@description :This method is used to get all the Translation acc. to logged in User language on UI and downloaded excel sheet
	@wire(getFieldLabel)
	wiredFieldlabel({
		error,
		data
	}) {        
		if (data) {
			this.record = data;
			this.typeOfClaimLabel = this.record.WC_ClaimType__c;
			this.reportingOrgLabel = this.record.WC_Reporting_organization__c;
			this.batchNumberLabel = this.record.WC_Batch_Identification__c;
			this.claimNumberLabel = this.record.WC_Claim_Id__c;
			this.yourRefeLabel = this.record.WC_Your_Reference__c;
			this.POStartDteLabel = this.record.WC_PO_Start_Date__c;
			this.POEndDteLabel = this.record.WC_PO_End_Date__c;
			this.sapCreditOrderNumberLabel = this.record.WC_Credit_Order_Number__c;
			this.sapFOCOrderNumberLabel = this.record.WC_FOC_Order_Number__c;
			this.creditsapDocumentNumberLabel = this.record.WC_Credit_Billing_Number__c;
			this.focsapDocumentNumberLabel = this.record.WC_FOC_Document_Number__c;
			this.rejectedLabel = this.record.WC_Rejected__c;
			this.rejectionReasonLabel = this.record.WC_Claim_Rejection_reason__c;
			this.ceCreatedDateLabel = this.record.WC_OrderCreateDate_CO__c;
			this.focCreateddateLabel = this.record.WC_OrderCreateDate_FOC__c;
			this.trackingURLLabel = this.record.WC_FOC_Tracking_URL_New__c;
			this.focreqDeliveryDateLabel = this.record.WC_FOC_Requested_Delivery_Date__c;
			this.focactualDeliDateLabel = this.record.WC_FOC_Actual_Delivery_Date__c;
			this.creditOrderdateLabel = this.record.WC_Credit_Order_Date__c;
			this.reportingOrganization = this.record.wc_Purchase_Organization__c;
			this.searchLabel = this.record.Search;
			this.exchangeReportLabel = this.record.ER;
			this.customerNumberLabel = this.record.WC_SAP_Identification__c;  
			this.claimerIdLabel = this.record.WC_Claimer_Id__c;
			this.stringSearchRO = this.record.UserReportingOrganization;
			this.loggedInUserCountry =  this.record.UserCountry;
			this.loggedInUserLanguage = this.record.UserLanguage;
			this.ClaimerNameLabel = this.record.WC_Claimant_Name__c;
			this.modelLabel = this.record.WC_Product_Model__c;
			this.replacementModelLabel = this.record.WC_Exchange_by_Product__c;
			this.serialNumberLabel = this.record.WC_Production_number__c;
			this.claimCreatedDateLabel = this.record.CreatedDate;
			this.shipToLabel = this.record.WC_Dealer_Ship_To_Identification__c;
			this.soldToLabel = this.record.WC_Dealer_Sold_To_Identification__c;
			this.salesfClaimNumber = this.record.Name;
			this.physExchLabel = this.record.E;
			this.creditExchLabel = this.record['1'];
			this.exportLabel = this.record.Export;
			this.yesLabel = this.record.Yes;
			this.noLabel = this.record.No;
			this.searchFilterLabel = this.record.SF;
			this.searchResultLabel = this.record.SR;
			if(this.stringSearchRO !=null && this.stringSearchRO !='' && this.stringSearchRO !=undefined){
				this.isReadonly= true;
			}
			this.isAvailable = true;
			this.error = undefined;
		} else if (error) {
			this.error = error;
			this.record = undefined;
		} 
	}
	//@description :This function is used for Pagination
	previousHandler() {
		if (this.currentPage > 1) {
			this.currentPage = this.currentPage - 1;
			this.updateRecords();
		}
	}
	//@description :This function is used for Pagination
	get disablePrevious() {
		return this.currentPage <= 1;
	}
	//@description :This function is used for Pagination
	get disableNext() {
		return this.currentPage >= this.totalPage;
	}
	//@description :This function is used for Pagination
	previousHandler() {
		if (this.currentPage > 1) {
			this.currentPage = this.currentPage - 1;
			this.updateRecords();
		}
	}
	//@description :This function is used for Pagination
	nextHandler() {
		if (this.currentPage < this.totalPage) {
			this.currentPage = this.currentPage + 1;
			this.updateRecords();
		}
	}
	//@description :This function is used for Pagination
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
	//@description :This function is used for Pagination
	setRecords2(data){
		if(data){
			this.totalRecords = data;
			this.recordSize = Number(this.recordSize);
			this.totalPage = Math.ceil(this.visibleRecords.length/this.recordSize);
			this.updateRecords2();
		}
	}
	//@description :This function is used for Pagination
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
	//@description :This function is used for searching the records from already searched records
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
	//@description :This function is used for downloading the mapped result in checkLabelListPhysExch() to excel sheet and provide the excel sheet name format
	handleExport() {
		this.checkLabelListPhysExch();
		if (this.claimList != null && this.claimList != undefined && this.claimList.length > 0) {
			const ws = XLSX.utils.json_to_sheet(this.tempList);
			const wb = XLSX.utils.book_new();
			XLSX.utils.book_append_sheet(wb, ws, 'Data');
			XLSX.writeFile(wb, 'ExchangeReport_'+this.loggedInUserLanguage+'('+this.loggedInUserCountry+')_'+this.formattedDateTime()+'.xlsx');
		}
	}
   //@description :This function is used for mapping Column names in user laguage with searched records values.
   checkLabelListPhysExch(){
		let rows = JSON.parse(JSON.stringify(this.claimList));
		if(this.stringSearchTypeOfClaim == 'E'){
			for(let i = 0; i < rows.length; i++){
				var objCommonLabel = {
					[this.claimerIdLabel]: (rows[i].Account__c == undefined || rows[i].Account__c == null || rows[i].Account__r.WC_Claimer_Id__c == undefined || rows[i].Account__r.WC_Claimer_Id__c == null) ? '' : rows[i].Account__r.WC_Claimer_Id__c,
					[this.shipToLabel] : (rows[i].WC_Dealer_Ship_To_Identification__c == undefined || rows[i].WC_Dealer_Ship_To_Identification__c == null || rows[i].WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c == undefined || rows[i].WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c == null) ? '' : rows[i].WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c,
					[this.soldToLabel] : (rows[i].WC_Dealer_Sold_To_Identification__c == undefined || rows[i].WC_Dealer_Sold_To_Identification__c == null || rows[i].WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c == undefined || rows[i].WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c == null) ? '' : rows[i].WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
					[this.batchNumberLabel]: (rows[i].WC_Batch_Identification__c == undefined || rows[i].WC_Batch_Identification__c == null) ? '' : rows[i].WC_Batch_Identification__c,
					[this.claimCreatedDateLabel] : rows[i].CreatedDate,
					[this.claimNumberLabel] : (rows[i].WC_Claim_Id__c == undefined || rows[i].WC_Claim_Id__c == null) ? '' : rows[i].WC_Claim_Id__c,
					[this.ClaimerNameLabel] : (rows[i].WC_Claimant_Name__c == undefined || rows[i].WC_Claimant_Name__c == null) ? '' : rows[i].WC_Claimant_Name__c,
					[this.yourRefeLabel]: (rows[i].WC_Your_Reference__c == undefined || rows[i].WC_Your_Reference__c == null) ? '' : rows[i].WC_Your_Reference__c,
					[this.modelLabel]: (rows[i].WC_Product_Model__c == undefined || rows[i].WC_Product_Model__c == null  || rows[i].WC_Product_Model__r.Name == undefined || rows[i].WC_Product_Model__r.Name == null) ? '' : rows[i].WC_Product_Model__r.Name,
					[this.serialNumberLabel] : (rows[i].WC_Production_number__c == undefined || rows[i].WC_Production_number__c == null) ? '' :rows[i].WC_Production_number__c,
					[this.rejectedLabel]: (rows[i].WC_Rejected__c == undefined || rows[i].WC_Rejected__c == null) ? '' : rows[i].WC_Rejected__c,
					[this.rejectionReasonLabel]: (rows[i].WC_Claim_Rejection_reason__c == undefined || rows[i].WC_Claim_Rejection_reason__c == null) ? '' : rows[i].WC_Claim_Rejection_reason__c, 
					[this.replacementModelLabel]: (rows[i].WC_Exchange_by_Product__c == undefined || rows[i].WC_Exchange_by_Product__c == null || rows[i].WC_Exchange_by_Product__r.Name == undefined || rows[i].WC_Exchange_by_Product__r.Name == null) ? '' : rows[i].WC_Exchange_by_Product__r.Name,
					[this.focCreateddateLabel] : (rows[i].WC_OrderCreateDate_FOC__c == undefined || rows[i].WC_OrderCreateDate_FOC__c == null) ? '' : rows[i].WC_OrderCreateDate_FOC__c,
					[this.sapFOCOrderNumberLabel] : (rows[i].WC_FOC_Order_Number__c == undefined || rows[i].WC_FOC_Order_Number__c == null) ? '' : rows[i].WC_FOC_Order_Number__c,
					[this.focsapDocumentNumberLabel] : (rows[i].WC_FOC_Document_Number__c == undefined || rows[i].WC_FOC_Document_Number__c == null) ? '' : rows[i].WC_FOC_Document_Number__c,
					[this.focreqDeliveryDateLabel] : (rows[i].WC_FOC_Requested_Delivery_Date__c == undefined || rows[i].WC_FOC_Requested_Delivery_Date__c == null) ? '' : rows[i].WC_FOC_Requested_Delivery_Date__c,
					[this.focactualDeliDateLabel] : (rows[i].WC_FOC_Actual_Delivery_Date__c == undefined || rows[i].WC_FOC_Actual_Delivery_Date__c == null) ? '' : rows[i].WC_FOC_Actual_Delivery_Date__c,
					[this.reportingOrgLabel]: (this.stringSearchRO == '' || this.stringSearchRO == null) ? '' :this.stringSearchRO
				}
				var temp={...objCommonLabel};
				this.tempList.push(temp);
			}
		}else{
			for (let i = 0; i < rows.length; i++) {
				var objCommonLabel = {
					[this.claimerIdLabel]: (rows[i].Account__c == undefined || rows[i].Account__c == null || rows[i].Account__r.WC_Claimer_Id__c == undefined || rows[i].Account__r.WC_Claimer_Id__c == null) ? '' : rows[i].Account__r.WC_Claimer_Id__c,
					[this.shipToLabel] : (rows[i].WC_Dealer_Ship_To_Identification__c == undefined || rows[i].WC_Dealer_Ship_To_Identification__c == null || rows[i].WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c == undefined || rows[i].WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c == null) ? '' : rows[i].WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c,
					[this.soldToLabel] : (rows[i].WC_Dealer_Sold_To_Identification__c == undefined || rows[i].WC_Dealer_Sold_To_Identification__c == null || rows[i].WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c == undefined || rows[i].WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c == null) ? '' : rows[i].WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
					[this.batchNumberLabel]: (rows[i].WC_Batch_Identification__c == undefined || rows[i].WC_Batch_Identification__c == null) ? '' : rows[i].WC_Batch_Identification__c,
					[this.claimCreatedDateLabel] : rows[i].CreatedDate,
					[this.claimNumberLabel] : (rows[i].WC_Claim_Id__c == undefined || rows[i].WC_Claim_Id__c == null) ? '' : rows[i].WC_Claim_Id__c,
					[this.ClaimerNameLabel] : (rows[i].WC_Claimant_Name__c == undefined || rows[i].WC_Claimant_Name__c == null) ? '' : rows[i].WC_Claimant_Name__c,
					[this.yourRefeLabel]: (rows[i].WC_Your_Reference__c == undefined || rows[i].WC_Your_Reference__c == null) ? '' : rows[i].WC_Your_Reference__c,
					[this.modelLabel]: (rows[i].WC_Product_Model__c == undefined || rows[i].WC_Product_Model__c == null  || rows[i].WC_Product_Model__r.Name == undefined || rows[i].WC_Product_Model__r.Name == null) ? '' : rows[i].WC_Product_Model__r.Name,
					[this.serialNumberLabel] : (rows[i].WC_Production_number__c == undefined || rows[i].WC_Production_number__c == null) ? '' :rows[i].WC_Production_number__c,
					[this.rejectedLabel]: (rows[i].WC_Rejected__c == undefined || rows[i].WC_Rejected__c == null) ? '' : rows[i].WC_Rejected__c,
					[this.rejectionReasonLabel]: (rows[i].WC_Claim_Rejection_reason__c == undefined || rows[i].WC_Claim_Rejection_reason__c == null) ? '' : rows[i].WC_Claim_Rejection_reason__c, 
					[this.replacementModelLabel]: (rows[i].WC_Exchange_by_Product__c == undefined || rows[i].WC_Exchange_by_Product__c == null || rows[i].WC_Exchange_by_Product__r.Name == undefined || rows[i].WC_Exchange_by_Product__r.Name == null) ? '' : rows[i].WC_Exchange_by_Product__r.Name,
					[this.ceCreatedDateLabel] : (rows[i].WC_OrderCreateDate_CO__c == undefined || rows[i].WC_OrderCreateDate_CO__c == null) ? '' : rows[i].WC_OrderCreateDate_CO__c,
					[this.sapCreditOrderNumberLabel] : (rows[i].WC_Credit_Order_Number__c == undefined || rows[i].WC_Credit_Order_Number__c == null) ? '' : rows[i].WC_Credit_Order_Number__c,
					[this.creditsapDocumentNumberLabel] : (rows[i].WC_Credit_Billing_Number__c == undefined || rows[i].WC_Credit_Billing_Number__c == null) ? '' : rows[i].WC_Credit_Billing_Number__c,
					[this.reportingOrgLabel]: (this.stringSearchRO == '' || this.stringSearchRO == null) ? '' :this.stringSearchRO
				}
				var temp={...objCommonLabel};
				this.tempList.push(temp);
			}
		}    
	   
	}

	
	
}