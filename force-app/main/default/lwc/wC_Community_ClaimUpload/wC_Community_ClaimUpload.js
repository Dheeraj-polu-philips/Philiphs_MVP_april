import { LightningElement, api, track, wire } from 'lwc';
import SHEETJS from '@salesforce/resourceUrl/SheetJs';
import { loadScript } from 'lightning/platformResourceLoader';
import getClaimerInfo from '@salesforce/apex/WC_EACEMClaimProcessing.getClaimerInfo';
import getPicklistLabel from '@salesforce/apex/WC_ClaimSearchButtonController.getPicklistLabel';
import createClaim from '@salesforce/apex/WC_EACEMClaimProcessing.createClaim';

export default class WC_Community_ClaimUpload extends LightningElement {
	userInfo;
	error;
	sheetJsInitialized = false;
	fieldLabelMap;
	isModalOpen = false;
	processCount = 0;
	disableUpload = false;
	disableUpload2 = true;
	disablePreview = true;
	isPreview = false;
	parsedData;
	numOFClaims;
	isFileParsingDone = false;
	isCompleted = false;
	isLoading = false;
	isProcessing = false;
	@track status;
	obj = [];
	batchId;
	claimerId;
	currency;
	claimerRefNo;
	repairDataList = [];
	addCostCategoryList = [];
	row = {};
	messageCode;
	repairDesc = '';
	miscellaneous = '';
	email = '';
	prodNumber = '';
	message = '';
	complaint = '';
	fault = '';
	extComplaint = '';
	voucher = '';
	prodNumber = '';
	isProvenPurchase = '';
	soldTo = '';
	shipTo = '';
	yourReferenceNo = '';
	isRepairAdded = false;
	isCostCategoryAdded = false;
	isLabelLoaded;
	claimUpload;
	upload;
	cancel;
	close;
	uploadFile;
	chooseFile;
	claimCount;
	uploadingClaim;
	uploadstatus;
	inProgress;
	completed;
	unsupported;
	uploadProcessed;
	parsingError;
	noRecords;
	fileContent;
	fileName;
	fileSize;
	isError = false;
	hasInvalidData = false;
	buttonLabelValues = ['Claim Upload','Upload','Cancel'];
	sectionLabelValues = ['Close','uploadFile','chooseFile','claimCount','uploadingClaim','Status','Inprogress','Completed','unsupported','uploadProcessed','parsingError','noRecords'];
	get acceptedFormats() {
		return ['.xls', '.xlsx', 'text/plain'];
	}

	@wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Buttons__c', picklistValues: '$buttonLabelValues' })
	wiredButtonLabel({ error, data }) {
		if (data) {
			this.claimUpload = data['Claim Upload'];
			this.upload = data['Upload'];
			this.cancel = data['Cancel'];
			this.isLabelLoaded = true;
		} else if (error) {
			console.error('Error in getting button label translations:', error);
			this.isLabelLoaded = false;
		}
	}

	@wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Section_Names__c', picklistValues: '$sectionLabelValues' })
	wiredSectionLabel({ error, data }) {
		if (data) {
			this.close = data['Close'];
			this.uploadFile = data['uploadFile'];
			this.chooseFile = data['chooseFile'];
			this.claimCount = data['claimCount'];
			this.uploadingClaim = data['uploadingClaim'];
			this.uploadstatus = data['Status'];
			this.inProgress = data['Inprogress'];
			this.completed = data['Completed'];
			this.unsupported = data['unsupported'];
			this.uploadProcessed = data['uploadProcessed'];
			this.parsingError = data['parsingError'];
			this.noRecords = data['noRecords'];		
		} else if (error) {
			console.error('Error in getting section label translation:', error);        
		}
	}
	
	@wire(getClaimerInfo)
	claimerRecord({ error, data }) {
		if (data) {
			this.userInfo = data;
			this.error = undefined;
		}
		else if (error) {
			this.userInfo = [];
			this.error = error;
			console.log('Error in getting claimer record : ', this.error);
		}
	}

	connectedCallback() {
		console.log('Connected callback called ');
		if (!this.sheetJsInitialized) {
			loadScript(this, SHEETJS)
				.then(() => {
					this.sheetJsInitialized = true;
					console.log('SheetJS loaded');
				})
				.catch((error) => {
					console.error('Error loading SheetJS', error);
				});
		}
	}

	openModal() {
		this.isModalOpen = true;
		this.numOFClaims = 0;
		this.isFileParsingDone = false;
		this.disableUpload = false;
		this.disableUpload2 = true;
		this.isProcessing = false;
		if(this.userInfo[0].Profile.Name == 'System Administrator'){
			this.isPreview = true;
		}
	}

	closeModal() {
		this.isModalOpen = false;
	}
	handleUploadFinished(event) {
		this.claimerId = '';
		this.obj = [];
		this.parsedData = [];
		this.numOFClaims = 0;
		this.processCount = 0;
		this.isFileParsingDone = false;
		this.isProcessing = false;
		this.disableUpload2 = true;
		this.hasInvalidData = false;
		const uploadedFiles = event.detail.files;
		if (uploadedFiles.length > 0) {
			const fileType = uploadedFiles[0].type;
			this.fileName = uploadedFiles[0].name;
			this.fileContent = event.target.files[0];
			console.log('File type:::::', fileType);
			console.log('FileName:::::', this.fileName);
			if (fileType === 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet') {
				let reader = new FileReader();
				reader.onload = async () => {
					try {
						const data = new Uint8Array(reader.result);
						this.fileContent = data;
						let workbook = XLSX.read(data, {
							type: "array"
						});
						let firstsheet = workbook.Sheets[workbook.SheetNames[0]];
						this.parsedData = XLSX.utils.sheet_to_json(firstsheet, { raw: false, range: 3, defval: "" });
						if (this.userInfo[0].Contact.Account.WC_Claimer_Category__c === 'CA05') {
							this.parsedData.forEach(element => {
								this.obj.push({
									'origin': 'EXCEL',
									'fileName': this.fileName,
									'batchId': element.WC_Batch_Identification__c.trim(),
									'claimId': element.WC_Claim_Id__c.trim(),
									'claimerId': this.userInfo[0].Contact.Account.WC_Claimer_Id__c,
									'claimType': '1',
									'reference': element.WC_Your_Reference__c.trim(),
									'name': element.WC_Consumer_Name__c.trim(),
									'address': element.WC_Consumer_Address__c.trim(),
									'zipcode': element.WC_Consumer_Zip_Code__c.trim(),
									'city': element.WC_Consumer_City__c.trim(),
									'phoneNumber': element.WC_Consumer_Phone_Number__c.trim(),
									'email': element.WC_Consumer_EmailAddr__c.trim(),
									'country': element.WC_Consumer_Country__c.trim(),
									'prodModelNumber': element.WC_Product_Model_Number__c.trim(),
									'prodNumber': element.WC_Production_number__c.trim(),
									'extWarrantyId': element.WC_Extended_Warranty_Identification__c.trim(),
									'purchaseDate': element.WC_Purchase_Date__c.trim() != '' ? element.WC_Purchase_Date__c.trim() : null,
									'description': element.WC_Description__c.trim(),
									'consumerRecvDate': element.WC_Date_Received_From_Consumer__c.trim() != '' ? element.WC_Date_Received_From_Consumer__c.trim() : null,
									'repairerRecvDate': element.WC_Date_Received_From_Consumer__c.trim() != '' ? element.WC_Date_Received_From_Consumer__c.trim() : null,
									'exchangeByModel': element.WC_Exchange_by_model__c.trim(),
									'exchangeProdNumber': element.WC_Exchange_production_number__c.trim(),
									'dealerShipToId': this.userInfo[0].Contact.Account.WC_Ship_To_SAP_Id__c,
									'dealerSoldToId': this.userInfo[0].Contact.Account.WC_Customer_SAP_Id__c
								});
							});
						} else {
							let category = [];
							let count = 0;
							for (let key in this.parsedData[0]) {
								if (key.includes('SC')) {
									category.push(key);
								}
								if (key.includes('WC_Spare_Part_Number__c')) {
									count++;
								}
							}
							this.parsedData.forEach(element => {
								category.forEach(item => {
									if(element[item] !== ""){
										this.addCostCategoryList.push({
											'identifier': element.WC_Claim_Id__c.trim(),
											'chargingType': item,
											'quantity': element[item].trim()
										});
									}                                    
								});
								const temp = [... this.addCostCategoryList];
								this.addCostCategoryList = [];
								for (let i = 1; i <= count; i++) {
									if (element[`WC_Spare_Part_Number__c${i}`].trim() !== "" && element.WC_ClaimType__c[0] == 'R') {
										this.repairDataList.push({
											'identifier': element.WC_Claim_Id__c.trim(),
											'positionId': element[`WC_Position_Identification__c${i}`].trim(),
											'defect': element[`WC_Defect__c${i}`].trim(),
											'repair': element[`WC_Repair__c${i}`].trim(),
											'section': element[`WC_Section__c${i}`].trim(),
											'sparePartNo': element[`WC_Spare_Part_Number__c${i}`].trim(),
											'quantity': element[`WC_Quantity__c${i}`].trim()
										});
									}
								}
								const tempRepair = [... this.repairDataList];
								this.repairDataList = [];
								const claimType = element.WC_ClaimType__c[0];
								let repairStock;
								if(element.WC_Stock_Repair__c.includes('SR')){
								   repairStock = element.WC_Stock_Repair__c.split("-")[0].trim();
								} else if(element.WC_Stock_Repair__c == 'None'){
								   repairStock = 'None';
								}								
								let serviceLocation = element.WC_Repair_Location__c != '' ? element.WC_Repair_Location__c[0] : null;
								this.obj.push({
									'origin': 'EXCEL',
									'fileName': this.fileName,
									'batchId': element.WC_Batch_Identification__c.trim(),
									'claimId': element.WC_Claim_Id__c.trim(),
									'reference': element.WC_Your_Reference__c.trim(),
									'claimerId': this.userInfo[0].Contact.Account.WC_Claimer_Id__c,
									'claimType': claimType,
									'shipToSAPId': element.WC_Ship_To_SAP_Identification__c.trim(),
									'shipToIdentification': element.WC_Selling_Dealer_Ship_To_Identification__c.trim(),
									'exchangeProToCon': element.WC_Exchange_Product_to_consumer__c.trim(),
									'name': element.WC_Consumer_Name__c.trim(),
									'address': element.WC_Consumer_Address__c.trim(),
									'zipcode': element.WC_Consumer_Zip_Code__c.trim(),
									'city': element.WC_Consumer_City__c.trim(),
									'phoneNumber': element.WC_Consumer_Phone_Number__c.trim(),
									'email': element.WC_Consumer_EmailAddr__c.trim(),
									'country': element.WC_Consumer_Country__c.trim(),
									'prodModelNumber': element.WC_Product_Model_Number__c.trim(),
									'prodNumber': element.WC_Production_number__c.trim(),
									'extWarrantyId': element.WC_Extended_Warranty_Identification__c.trim(),
									'purchaseDate': element.WC_Purchase_Date__c.trim() != '' ? element.WC_Purchase_Date__c.trim() : null,
									'repairStock': repairStock,
									'description': element.WC_Description__c.trim(),
									'location': serviceLocation,
									'consumerRecvDate': element.WC_Date_Received_From_Consumer__c.trim() != '' ? element.WC_Date_Received_From_Consumer__c.trim() : null,
									'repairerRecvDate': element.WC_Date_Received_by_repairer__c.trim() != '' ? element.WC_Date_Received_by_repairer__c.trim() : null,
									'repairCompleteDate': element.WC_Repair_Completed_date__c.trim() != '' ? element.WC_Repair_Completed_date__c.trim() : null,
									'symptom': element.WC_Symptom__c.trim(),
									'condition': element.WC_Condition__c.trim(),
									'section': element.WC_Section__c.trim(),
									'defect': element.WC_Defect__c.trim(),
									'repair': element.WC_Repair__c.trim(),
									'exchangeByModel': element.WC_Exchange_by_model__c.trim(),
									'exchangeProdNumber': element.WC_Exchange_production_number__c.trim(),
									'dealerShipToId': element.WC_Ship_To_SAP_Identification__c.trim(),
									'dealerSoldToId': '',
									'CostCategory': temp,
									'RepairData': tempRepair
								});
							});
						}
						this.numOFClaims = this.obj.length;
						this.isFileParsingDone = true;						
						if(this.numOFClaims > 0){
							this.disableUpload2 = false;
							this.disablePreview = false;
						} else {
							alert(this.noRecords);
						}					
					} catch (error) {
						alert(this.parsingError);
					}
				};
				reader.onabort = (event) => {
					alert(this.parsingError);
					console.log(event.target.error.name);
				};
				reader.onerror = (event) => {
					alert(this.parsingError);
					console.log(event.target.error.name);
				};
				reader.readAsArrayBuffer(uploadedFiles[0]);
			} else if (fileType === 'text/plain' || this.fileName.includes('.eac')) {
				this.obj = [];
				this.row = {};
				console.log('entered text');
				const file = event.target.files[0];
				this.fileSize = file.size;
				const reader = new FileReader();
				reader.onload = (event) => {
					try {
						const file = event.target.result;
						this.fileContent = file;
						const allLines = file.split(/\r\n|\n/);
						allLines.forEach((line) => {
							const firstTwoChars = line.substring(0, 2);
							if (firstTwoChars === '00') {
								this.repairDataList = [];
								this.addCostCategoryList = [];
								this.repairDesc = '';
								this.miscellaneous = '';
								this.email = '';
								this.prodNumber = '';
								this.message = '';
								this.complaint = '';
								this.fault = '';
								this.extComplaint = '';
								this.voucher = '';
								this.prodNumber = '';
								this.isProvenPurchase = '';
								this.soldTo = '';
								this.shipTo = '';
								this.yourReferenceNo = '';
								this.claimerRefNo = '';
								this.isRepairAdded = false;
								this.isCostCategoryAdded = false;
								if (Object.keys(this.row).length > 0) {
									const tempArray = { ...this.row };
									this.obj.push(tempArray);
									this.row = {};
								}
								this.batchId = line.substring(4, 14).trim();
								this.claimerId = line.substring(14, 27).trim();
								this.currency = line.substring(70, 73).trim();
							} else if (firstTwoChars === '01') {
								if(this.hasInvalidData){
									return;
								}
								if(this.claimerId == '' || this.claimerId == null){
									this.hasInvalidData = true;
									return;
								}

								if(Object.keys(this.row).length > 0 && (!this.row.hasOwnProperty('description') || this.row['description'].trim() == '' || this.row['description'].trim() == null)){
									this.hasInvalidData = true;
									return;
								}
								this.repairDataList = [];
								this.addCostCategoryList = [];
								this.repairDesc = '';
								this.miscellaneous = '';
								this.email = '';
								this.prodNumber = '';
								this.message = '';
								this.complaint = '';
								this.fault = '';
								this.extComplaint = '';
								this.voucher = '';
								this.prodNumber = '';
								this.isProvenPurchase = '';
								this.soldTo = '';
								this.shipTo = '';
								this.yourReferenceNo = '';
								this.claimerRefNo = '';
								this.isRepairAdded = false;
								this.isCostCategoryAdded = false;
								if (Object.keys(this.row).length > 0) {
									const tempArray = { ...this.row };
									this.obj.push(tempArray);
									this.row = {};
								}
								this.claimerRefNo = line.substring(27, 42).trim();
								this.row['origin'] = 'EACEM';
								this.row['fileName'] = this.fileName;
								this.row['batchId'] = this.batchId;
								this.row['claimerId'] = this.claimerId;
								this.row['currencyIsoCode'] = this.currency;
								this.row['claimId'] = line.substring(27, 42).trim();
								if(line.substring(42, 43).trim() === 'V'){
									this.row['claimType'] = 'A';
								}else{
									this.row['claimType'] = line.substring(42, 43).trim();
								}								
								let dateString = line.substring(45, 53).trim();
								let formattedDate = '';
								if (dateString != '' && dateString.length > 0) {
									formattedDate = dateString.substring(0, 4) + '-' + dateString.substring(4, 6) + '-' + dateString.slice(6);
								} else {
									formattedDate = null;
								}
								this.row['consumerRecvDate'] = formattedDate;
								dateString = line.substring(53, 61).trim();
								if (dateString != '' && dateString.length > 0) {
									formattedDate = dateString.substring(0, 4) + '-' + dateString.substring(4, 6) + '-' + dateString.slice(6);
								} else {
									formattedDate = null;
								}
								this.row['repairCompleteDate'] = formattedDate;
								this.row['location'] = line.substring(61, 62).trim();
								dateString = line.substring(62, 70).trim();
								if (dateString != '' && dateString.length > 0) {
									formattedDate = dateString.substring(0, 4) + '-' + dateString.substring(4, 6) + '-' + dateString.slice(6);
								} else {
									formattedDate = null;
								}
								this.row['repairerRecvDate'] = formattedDate;
								this.row['repairStock'] = line.substring(70, 71).trim();
								this.row['name'] = line.substring(71, 106).trim();
								const address = line.substring(106, 141).trim();
								if (address == "-") {
									this.row['address'] = '';
								} else {
									this.row['address'] = address.trim();
								}
								this.row['address2'] = line.substring(141, 176).trim();
								this.row['phoneNumber'] = line.substring(176, 191).trim();
								this.row['zipcode'] = line.substring(191, 200).trim();
								this.row['city'] = line.substring(200, 235).trim();
								this.row['country'] = line.substring(235, 238).trim();
								this.row['prodNumber'] = line.substring(282, 317).trim();
								this.row['prodModelNumber'] = line.substring(317, 352).trim();
								dateString = line.substring(352, 360).trim();
								if (dateString != '' && dateString.length > 0) {
									formattedDate = dateString.substring(0, 4) + '-' + dateString.substring(4, 6) + '-' + dateString.slice(6);
								} else {
									formattedDate = null;
								}
								this.row['purchaseDate'] = formattedDate;
								this.row['extWarrantyId'] = line.substring(360, 369).trim();
								this.row['shipToName'] = line.substring(369, 404).trim();
								const shipAddress = line.substring(404, 439).trim();
								if (shipAddress == "-") {
									this.row['shipToAddress'] = '';
								} else {
									this.row['shipToAddress'] = shipAddress.trim();
								}
								this.row['shipToZipCode'] = line.substring(474, 483).trim();
								this.row['shipToCity'] = line.substring(483, 518).trim();
								this.row['shipToIdentification'] = line.substring(518, 540).trim();
								this.row['shipToCountry'] = line.substring(540, 553).trim();
								this.row['consumerDistrict'] = line.substring(556, 591).trim();
								this.row['consumerRegion'] = line.substring(591, 831).trim();
							} else if (firstTwoChars === '02') {
								if(this.claimerId == '' || this.claimerId == null){
									this.hasInvalidData = true;
									return;
								}
								if (this.claimerRefNo == line.substring(27, 42).trim()) {
									if(this.row['claimType'] == 'R' && line.substring(70, 90).trim().length > 0){
										const repairData = {};
										repairData['identifier'] = line.substring(27, 42).trim();
										repairData['positionId'] = line.substring(42, 51).trim();
										repairData['condition'] = line.substring(51, 52).trim();
										repairData['symptom'] = line.substring(52, 55).trim();
										repairData['iRISFlag'] = line.substring(55, 56).trim();
										repairData['defect'] = line.substring(56, 58).trim();
										repairData['repair'] = line.substring(58, 60).trim();
										repairData['section'] = line.substring(60, 63).trim();
										repairData['pcb'] = line.substring(63, 70).trim();
										repairData['sparePartNo'] = line.substring(70, 90).trim();
										repairData['partPrice'] = line.substring(110, 120).trim();
										repairData['quantity'] = line.substring(120, 122).trim();
										this.repairDataList.push(repairData);
									}
									if(line.substring(55, 56).trim() == '1' && !this.row['symptom'] && !this.row['condition'] && !this.row['section'] && !this.row['defect'] && !this.row['repair']){					
										this.row['condition'] = line.substring(51, 52).trim();
										this.row['symptom'] = line.substring(52, 55).trim();
										this.row['defect'] = line.substring(56, 58).trim();
										this.row['repair'] = line.substring(58, 60).trim();
										this.row['section'] = line.substring(60, 63).trim();
									}								
								}
								else{
									this.hasInvalidData = true;
									return;
								}
							} else if (firstTwoChars === '03') {
								if(this.claimerId == '' || this.claimerId == null){
									this.hasInvalidData = true;
									return;
								}
								if (!this.isRepairAdded) {
									const tempArray = [...this.repairDataList];
									this.row['RepairData'] = tempArray;
									this.repairDataList = [];
									this.isRepairAdded = true;
								}
								if (this.claimerRefNo == line.substring(27, 42).trim()) {
									this.row['exchangeByModel'] = line.substring(42, 77).trim();
									this.row['exchangeProToCon'] = line.substring(79, 82).trim();
								}
								else{
									this.hasInvalidData = true;
									return;
								}
							} else if (firstTwoChars === '04') {
								if(this.claimerId == '' || this.claimerId == null){
									this.hasInvalidData = true;
									return;
								}
								if (!this.isRepairAdded) {
									const tempArray = [...this.repairDataList];
									this.row['RepairData'] = tempArray;
									this.repairDataList = [];
									this.isRepairAdded = true;
								}
								if (this.claimerRefNo == line.substring(27, 42).trim()) {
									const costCategory = {};
									costCategory['identifier'] = line.substring(27, 42).trim();
									costCategory['chargingType'] = line.substring(42, 44).trim();
									costCategory['quantity'] = line.substring(44, 49).trim();
									costCategory['unitPrice'] = line.substring(49, 59).trim();
									this.addCostCategoryList.push(costCategory);
								}
								else{
									this.hasInvalidData = true;
									return;
								}
							} else if (firstTwoChars === '05') {
								if(this.claimerId == '' || this.claimerId == null){
									this.hasInvalidData = true;
									return;
								}
								if (!this.isRepairAdded) {
									const tempArray = [...this.repairDataList];
									this.row['RepairData'] = tempArray;
									this.repairDataList = [];
									this.isRepairAdded = true;
								}
								if (!this.isCostCategoryAdded) {
									const tempArray = [...this.addCostCategoryList];
									this.row['CostCategory'] = tempArray;
									this.addCostCategoryList = [];
									this.isCostCategoryAdded = true;
								}
								if (this.claimerRefNo == line.substring(27, 42).trim()) {
									this.messageCode = line.substring(44, 45).trim();
									if (this.messageCode === 'R') {
										this.repairDesc = line.substring(45, 115).trim();
									}
									this.row['repairDesc'] = this.repairDesc;
									if (this.messageCode === 'M') {
										this.miscellaneous = line.substring(45, 115).trim();
									}
									this.row['miscellaneous'] = this.miscellaneous;
									if (this.messageCode === 'D') {
										this.email = line.substring(45, 115).trim();
									}
									this.row['email'] = this.email;
									if (this.messageCode === 'F') {
										this.fault = line.substring(45, 115).trim();
									}
									if (this.messageCode === '5') {
										this.complaint = line.substring(46, 111).trim();
									}
									if (this.messageCode === '7') {
										this.extComplaint = line.substring(46, 2046).trim();
									}									
									this.row['description'] = this.extComplaint + ' ' + this.complaint + ' '+ this.fault;
									if (this.messageCode === '6') {
										this.voucher = line.substring(45, 59).trim();
									}
									this.row['voucherId'] = this.voucher;
									if (this.messageCode === 'X') {
										this.prodNumber = line.substring(53, 73).trim();
										this.isProvenPurchase = line.substring(75, 76).trim();
										if (line.substring(74, 75).trim().length > 0) {
											this.soldTo = line.substring(76, 86).trim();
										} else {
											this.shipTo = line.substring(76, 86).trim();
										}									
										if(this.row['claimType'] == 'E' && line.substring(76, 86).trim().length > 0 ){
											this.row['claimType'] = '1';
										}
										this.yourReferenceNo = line.substring(86, 115).trim();
									}
									this.row['exchangeProdNumber'] = this.prodNumber;
									this.row['provenPurchaseDate'] = this.isProvenPurchase;
									this.row['dealerSoldToId'] = this.soldTo;
									this.row['dealerShipToId'] = this.shipTo;
									this.row['reference'] = this.yourReferenceNo;
								}
								else{
									this.hasInvalidData = true;
									return;
								}
							}
						});
						if(Object.keys(this.row).length > 0 && (!this.row.hasOwnProperty('description') || this.row['description'].trim() == '' || this.row['description'].trim() == null)){
							this.hasInvalidData = true;
						}
						this.obj.push(this.row);
						this.numOFClaims = this.obj.length;
						this.isFileParsingDone = true;
						if(this.hasInvalidData){
							this.numOFClaims = 0;
							this.disableUpload2 = true;
							alert(this.parsingError);
						} else if(this.numOFClaims === 1 && Object.keys(this.obj[0]).length === 0){
							this.numOFClaims = 0;
							this.disableUpload2 = true;
							alert(this.noRecords);
						} else {
							this.disableUpload2 = false;
							this.disablePreview = false;
						}				
					} catch (error) {
						alert(this.parsingError);
					}
				};
				reader.onabort = (event) => {
					alert(this.parsingError);
					console.log(event.target.error.name);
				};
				reader.onerror = (event) => {
					alert(this.parsingError);
					console.log(event.target.error.name);
				};
				reader.readAsText(file);
			} else {
				alert(this.unsupported);
			}
		}
	}
	
	async handleUpload() {
			try {
				this.isProcessing = true;
				this.isFileParsingDone = false;
				this.disableUpload = true;
				this.disableUpload2 = true;
				this.processCount = 0;
				this.status = this.inProgress;
				this.isError = false;
				const limit = 50;
				for(let i = 0; i < this.obj.length; i += limit) {					
					const maxSize = 3 * 1024 * 1024;
					const file = (this.fileSize < maxSize && i === 0) ? this.fileContent : null;
					const input = JSON.stringify(this.obj.slice(i, i + limit));
					this.processCount += this.obj.slice(i, i + limit).length;
					try {
						const result = await createClaim({ jsonDataList: input, fileContent: file, filename: this.fileName });
						if(result == false){
							this.isError = true;
							this.status = '';
							this.disableUpload = false;
							alert(this.parsingError);
							break;
						}
					}
					catch (error) {
						this.isError = true;
						this.status = '';
						this.disableUpload = false;
						alert(this.parsingError);
						console.error('Error at apex end:', error);
					}
				}
				if(!this.isError){
					this.status = this.completed;
					setTimeout(() => {
						alert(this.uploadProcessed);
					}, 100);   
					this.disableUpload = false;
				}					
			} catch (error) {
				alert(this.parsingError);
				console.log(error);
			}
		}
	
	handlePreview() {
		if (this.obj.length > 0) {
			const jsonString = JSON.stringify(this.obj);
			const blob = new Blob([jsonString], { type: 'application/json' });
			const link = document.createElement('a');
			link.href = window.URL.createObjectURL(blob);
			link.download = 'Claim JSON Data.json';
			link.click();
		}
	}
}