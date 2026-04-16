import { LightningElement, wire,track } from 'lwc';
import EXCELJS from '@salesforce/resourceUrl/ExcelJS';
import { loadScript } from 'lightning/platformResourceLoader';
import getClaimerInfo from '@salesforce/apex/WC_EACEMClaimProcessing.getClaimerInfo';
import getAllPicklistLabels from '@salesforce/apex/WC_ExcelGenerationController.getAllPicklistLabels';
import getExcelConfiguration from '@salesforce/apex/WC_ExcelGenerationController.getExcelConfiguration';
import getExcelMetadata from '@salesforce/apex/WC_ExcelGenerationController.getExcelMetadata';
import getPicklistLabel from '@salesforce/apex/WC_ClaimSearchButtonController.getPicklistLabel';

export default class WC_Community_ExcelGeneration extends LightningElement {	
	generateExcel;
	claimLabel;
	isLabelLoaded;
	excelJsLib;
	isDisabled = true;
	isLoading = false;
	excelBlob;
	@track excelConfig;
	@track picklistLabel;
	@track excelMetadataRecords;
	rowLimit;
	fileName;
	@track isPicklistLoaded = false;
	userInfo;
	error;
	headerRow1 = [];
	headerRow2 = [];
	headerRow3 = [];
	headerRow4 = [];
	workbook;
	current = 1;
	prev = 0;
	isUpdate = false;
	buttonLabelValues = ['DET','CA'];

	connectedCallback(){
		loadScript(this, EXCELJS+'/unpkg/exceljs.min.js')
			.then(() => {
				this.excelJsLib = window.ExcelJS;
				console.log('ExcelJS loaded');
				if(this.excelConfig != 'undefined' && this.excelConfig != null){
					this.generateTemplate(this.excelConfig);
				}                
			})
			.catch((error) => {
				console.error('Error loading ExcelJS', error);
			});       
	}

	@wire(getClaimerInfo)
	claimerRecord({ error, data }) {
		if (data) {
			this.userInfo = data;
		}
		else if (error) {
			this.error = error;
			console.log('Error in getting claimer record : ', this.error);
		}
	}

	@wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Buttons__c', picklistValues: '$buttonLabelValues' })
	wiredButtonLabel({ error, data }) {
		if (data) {
			this.generateExcel = data['DET'];
			this.claimLabel = data['CA'];
			this.isLabelLoaded = true;
		} else if (error) {
			console.error('Error in getting button label translation:', error);
			this.isLabelLoaded = false;
		}
	}

	@wire(getExcelMetadata)
	excelMetadata({ error, data }) {
		if (data) {
			this.excelMetadataRecords = data;
			//console.log('excelMetadataRecords-->',JSON.stringify(this.excelMetadataRecords));
			this.error = undefined;
		}
		else if (error) {
			this.excelMetadataRecords = [];
			this.error = error;
			console.log('Error in getting claim picklist field label : ', this.error);
		}
	}

	@wire(getAllPicklistLabels)
	picklistLabels({ error, data }) {
		if (data) {
			this.picklistLabel = data;
			this.isPicklistLoaded = true;
			//console.log('picklist-->',JSON.stringify(this.picklistLabel));
			this.error = undefined;
		}
		else if (error) {
			this.picklistLabel = [];
			this.error = error;
			console.log('Error in getting picklist field label : ', this.error);
		}
	}

	@wire(getExcelConfiguration)
	excelConfiguration({ error, data }) {
		if (this.isPicklistLoaded && data) {
			this.excelConfig = data;
			//console.log('data-->',JSON.stringify(this.excelConfig));
			this.error = undefined;
			this.generateTemplate(this.excelConfig);
		}
		else if (error) {
			this.excelConfig = [];
			this.error = error;
			console.log('Error in getting excel configuration record : ', this.error);
		}
	}

	generateTemplate(data){
		console.log('data.length-->',data.length);
		const count = {};
		const colorCodes = {};
		const colWidth = {};
		let range;
		let index = 0;
		const colAPITypeList = {};
		this.headerRow1 = [];
		this.headerRow2 = [];
		this.headerRow3 = [];
		this.headerRow4 = [];

		data.forEach((element)=> {  
			index++;
			if(!this.headerRow1.includes(this.picklistLabel[element.WC_Section__c])){
			   count[this.picklistLabel[element.WC_Section__c]] = 1;
			   this.headerRow1.push(this.picklistLabel[element.WC_Section__c]);
			} else{
			   count[this.picklistLabel[element.WC_Section__c]]++;
			   this.headerRow1.push('');
			}
			colorCodes[this.picklistLabel[element.WC_Section__c]] = element.WC_Color_Code__c;
			colWidth[this.picklistLabel[element.WC_Section__c]] = element.WC_Column_Width__c;
			colAPITypeList[element.WC_Column_API__c] = element.WC_Range__c;

			range = element.WC_Range__c == 'Picklist' ? 'Select value' : (element.WC_Range__c == 'Date' ? 'YYYY-MM-DD' : element.WC_Range__c);
			const type = this.picklistLabel[element.WC_Data_Type__c] + ' (' + range + ')';
		   
			this.headerRow2.push(type);
			this.headerRow3.push(this.picklistLabel[element.WC_Column_Name__c]);           
			this.headerRow4.push(element.WC_Column_API__c);           
		});
	   // console.log('this.headerRow3-->',JSON.stringify(this.headerRow3));
	   // console.log('colAPITypeList-->',JSON.stringify(colAPITypeList));
	   // console.log('count-->',JSON.stringify(count));		
		if(this.excelJsLib){
			const workbook = new this.excelJsLib.Workbook();
			const worksheet = workbook.addWorksheet(this.claimLabel.split(' ')[0] + ' ' + this.generateExcel.split(' ')[2]);

			worksheet.addRow(this.headerRow1); // Field Section Row
			worksheet.addRow(this.headerRow2); // Field DataType Row
			worksheet.addRow(this.headerRow3); // Field ColumnName Row
			worksheet.addRow(this.headerRow4); // Field ColumnAPI Row
			const rowTohide = worksheet.getRow(4);
			rowTohide.hidden = true;
			for(let row=1; row<=worksheet.rowCount-1; row++){
				worksheet.getRow(row).font = {bold: true};
				worksheet.views = [
					{state: 'frozen', ySplit: row}
					];
				worksheet.getRow(row).eachCell((cell) => {
					cell.protection = {
						locked: true
					};
				});
			}			
			for(var section in count){ 
				for(let row=1; row<=worksheet.rowCount-1; row++){
					for(let col = this.prev+1; col<=count[section]+this.prev; col++){ 
						worksheet.getColumn(col).width = colWidth[section];                      
						worksheet.getCell(row, col).fill = {                    
							type: 'pattern',
							pattern:'solid',
							fgColor: { argb : colorCodes[section] } 
						}; 
					}
					worksheet.getCell(row,count[section]+this.prev).border = {
						right: {style:'thin'}
					}; 
				}
				this.prev += count[section]; 
			}
			this.rowLimit = Number(this.excelMetadataRecords['Row_Limit']);
			for(let row=worksheet.rowCount+1; row<=this.rowLimit; row++){				
				for(let col=1; col<=data.length; col++){
					worksheet.getCell(row,col).protection = {
						locked: false 
					};
					worksheet.getCell(row,col).border = {
						top: {style:'thin'},
						bottom: {style:'thin'},
						left: {style:'thin'},
						right: {style:'thin'}
					};
				}			
				index = 0;
				this.headerRow4.forEach((element)=>{
					index++;
					if(colAPITypeList[element] != 'Picklist' && colAPITypeList[element] != 'Date'){
						worksheet.getCell(row,index).numFmt = '@';
						worksheet.getCell(row,index).dataValidation = {
							type: 'textLength',
							operator: 'lessThanOrEqual',
							allowBlank: true,
							formulae: [colAPITypeList[element]],
							showInputMessage: true,
							showErrorMessage: true,
							prompt: 'Max text size ' + colAPITypeList[element],
							errorTitle: 'Invalid Entry',
							error: 'Maximum allowed length exceeded',
						};
					} else if(colAPITypeList[element] == 'Picklist'){
						worksheet.getCell(row,index).dataValidation = {
							type: 'list',
							allowBlank: true,
							formulae: [`"${this.excelMetadataRecords[element]}"`],
							showDropDown: true,
							prompt: 'Take a value from the selection list',
							showInputMessage: true,
							showErrorMessage: true,
							errorTitle: 'Invalid Entry',
							error: 'Make a choice from the selection list'
						};
					} else {
						worksheet.getCell(row,index).numFmt = 'yyyy-mm-dd';
						worksheet.getCell(row,index).dataValidation = {
							type: 'date',
							operator: 'between',
							allowBlank: true,
							formulae: ['"1900-01-01,9999-12-31"'],
							showInputMessage: true,
							showErrorMessage: true,
							prompt: 'Enter a date in the format YYYY-MM-DD',
							errorTitle: 'Invalid Entry',
							error: 'Date should be entered in format yyyy-mm-dd',
						};
					}                    
				});                  
			}
			if(this.userInfo[0].Contact.Account.WC_Claimer_Category__c === 'CA05'){
				this.fileName = this.excelMetadataRecords['Dealer_filename'] + this.userInfo[0].Contact.Account.WC_Claimer_Id__c;
			} else {
				this.fileName = this.excelMetadataRecords['Workshop_filename'] + this.userInfo[0].Contact.Account.WC_Claimer_Id__c;
			}			
			for(let row = 1; row<=this.rowLimit; row++){
				for(let col = data.length+1; col<=data.length+50; col++){               
					worksheet.getCell(row, col).fill = {                    
							type: 'pattern',
							pattern:'solid',
							fgColor: { argb:'D5DBDB'}
					};
				}   
			}			
			for(let row = this.rowLimit+1; row<=this.rowLimit+50; row++){
				for(let col = 1; col<=data.length+50;col++){               
					worksheet.getCell(row, col).fill = {                    
							type: 'pattern',
							pattern:'solid',
							fgColor: { argb:'D5DBDB'}
					};
				}   
			} 
			worksheet.protect('', { selectLockedCells: false, selectUnlockedCells: true });
		   // this.workbook = workbook;
			workbook.xlsx.writeBuffer()
				.then(data => {
					this.excelBlob = new Blob([data], { type: 'application/octet-stream' });
				});			
			setTimeout(()=>{
				this.isDisabled = false;
			},1000);
		} else {
			console.error('ExcelJS library not loaded');
		}
	} 
	
	handleDownload(){
		if(!this.excelBlob){
			console.error('Excel blob not available');
			return;
		}
		this.triggerDownload(this.excelBlob);
	}
	
	triggerDownload(blob){       
		const objectUrl = window.URL.createObjectURL(blob);
		const link = document.createElement('a');
		link.href = objectUrl;
		link.download = this.fileName + '.xlsx';
		link.click();
		window.URL.revokeObjectURL(objectUrl);        
	}
}