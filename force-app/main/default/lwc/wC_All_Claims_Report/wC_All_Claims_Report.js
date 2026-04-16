import { LightningElement, api, wire, track } from 'lwc';
import getClaimList from '@salesforce/apex/WC_All_Claim_ReportController.createData';
import getReportingOrg from '@salesforce/apex/WC_ReimbursementController.getReportingOrg';
import getFieldLabel from '@salesforce/apex/WC_ReimbursementController.getFieldLabel';
import SHEETJS from '@salesforce/resourceUrl/SheetJs';
import EXCELJS from '@salesforce/resourceUrl/ExcelJS';
import { loadScript } from 'lightning/platformResourceLoader';
import getColoumnLabel from '@salesforce/apex/WC_ReimbursementController.getColoumnLabel';
import getPicklistLabel from '@salesforce/apex/WC_ClaimSearchButtonController.getPicklistLabel';
import getClaimedProducts from '@salesforce/apex/WC_ClaimSearchButtonController.getClaimedProducts';
import getExcelConfiguration from '@salesforce/apex/WC_ExcelGenerationController.getExcelConfigurationAllClaims';
import getAllPicklistLabels from '@salesforce/apex/WC_ExcelGenerationController.getAllPicklistLabels';
import getExcelMetadata from '@salesforce/apex/WC_ExcelGenerationController.getExcelMetadata';


export default class ReimbursementReport extends LightningElement {
    isLoading = false;
    @track excelConfig;
    @track picklistLabel;
    @track excelMetadataRecords;
    @track isPicklistLoaded = false;
    excelJsLib;
    isDisabled = true;
    rowLimit;
    fileName;
    FN;
    current = 1;
    prev = 0;
    workbook = null;
    headerRow1 = [];
    headerRow2 = [];
    headerRow3 = [];
    headerRow4 = [];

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

    tempList = [];
    @track dataExport = [];
    visibleRecords = [];
    dataset = [];
    tableList = [];
    filteredRecord = [];
    @track claimedProducts;
    @track productsInDropdown;
    @track filteredProducts;
    ReimbursementReportLabel = '';
    searchlabel = '';
    exportlabel = '';
    placeholder = '';
    searchFilterLabel;
    searchResultsLabel;
    activeSectionName = 'A';
    POValue = '';
    options = [];
    poExclusion = false;
    loadComponent = false;
    worksheet = null;
    excelBlob = null;
    @track loadingMessage ='';
    searchMsg;
    ExpMsg1;
    ExpMsg2;
    @track wrapperData = {
        name: '',
        claimantName: '',
        claimerId: '',
        claimantAddress: '',
        batchIdentification: '',
        claimId: '',
        yourReference: '',
        claimType: '',
        status: '',
        productModelName: '',
        productionNumber: '',
        purchaseDate: null,
        stockRepair: '',
        dateReceivedFromConsumer: null,
        dateReceivedByRepairer: null,
        repairCompletedDate: null,
        repairLocation: '',
        exchangeByModel: '',
        exchangeProductionNumber: '',
        voucherIdentification: '',
        dealerShipToName: '',
        dealerShipToIdentification: '',
        dealerShipToAddress: '',
        dealerShipToCity: '',
        dealerShipToCountry: '',
        dealerShipToZipCode: '',
        dealerSoldToName: '',
        dealerSoldToIdentification: '',
        dealerSoldToAddress: '',
        dealerSoldToCity: '',
        dealerSoldToCountry: '',
        dealerSoldToZipCode: '',
        sellingDealerShipToName: '',
        sellingDealerShipToIdentification: '',
        sellingDealerShipToAddress: '',
        sellingDealerShipToCity: '',
        sellingDealerShipToCountry: '',
        sellingDealerShipToZipCode: '',
        sellingDealerSoldToName: '',
        sellingDealerSoldToIdentification: '',
        sellingDealerSoldToAddress: '',
        sellingDealerSoldToCity: '',
        sellingDealerSoldToCountry: '',
        sellingDealerSoldToZipCode: '',
        exchangeProductToConsumer: false,
        consumerName: '',
        consumerPhoneNumber: '',
        consumerAddress: '',
        consumerCity: '',
        consumerCountry: '',
        consumerZipCode: '',
        consumerEmailAddr: '',
        extendedWarrantyIdentification: '',
        description: '',
        consumerDistrict: '',
        consumerRegion: '',
        symptom: '',
        condition: '',
        section: '',
        defect: '',
        repair: '',
        createdDate: null,

        pickUpPerUnit: '',
        transportPerUnit: '',
        sparepartSundriesPerUnit: '',
        pickUpPerValue: '',
        transportPerValue: '',
        sparepartSundriesPerValue: '',
        othersPerValue: '',
        othersPerUnit: '',
        additionalLabour: '',
        refundPerUnit: '',
        publicTransportConsumer: '',
        homeService: '',
        ntfCheck: '',

        partNumber: '',
        quantity: 0,
        position: '',
        sectionCode: '',
        defectCode: '',
        repairCode: '',

        partNumber1: '',
        quantity1: 0,
        position1: '',
        sectionCode1: '',
        defectCode1: '',
        repairCode1: '',

        partNumber2: '',
        quantity2: 0,
        position2: '',
        sectionCode2: '',
        defectCode2: '',
        repairCode2: '',

        partNumber3: '',
        quantity3: 0,
        position3: '',
        sectionCode3: '',
        defectCode3: '',
        repairCode3: '',

        partNumber4: '',
        quantity4: 0,
        position4: '',
        sectionCode4: '',
        defectCode4: '',
        repairCode4: '',

        partNumber5: '',
        quantity5: 0,
        position5: '',
        sectionCode5: '',
        defectCode5: '',
        repairCode5: '',

        partNumber6: '',
        quantity6: 0,
        position6: '',
        sectionCode6: '',
        defectCode6: '',
        repairCode6: '',

        partNumber7: '',
        quantity7: 0,
        position7: '',
        sectionCode7: '',
        defectCode7: '',
        repairCode7: '',

        partNumber8: '',
        quantity8: 0,
        position8: '',
        sectionCode8: '',
        defectCode8: '',
        repairCode8: '',

        partNumber9: '',
        quantity9: 0,
        position9: '',
        sectionCode9: '',
        defectCode9: '',
        repairCode9: ''
    };

  @track isButtonDisabled = false; // added
  validateRSDError='';
  validateREDError='';  
    connectedCallback() {
        this.poInitStartDate();
        this.poInitEndDate();
        loadScript(this, EXCELJS + '/unpkg/exceljs.min.js')
            .then(() => {
                this.excelJsLib = window.ExcelJS;
                this.workbook = new this.excelJsLib.Workbook();
                if (this.excelConfig != 'undefined' && this.excelConfig != null) {
                }
            })
            .catch((error) => {
                console.error('Error loading ExcelJS', error);
            });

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
    getMasterProducts(searchKey) {
        getClaimedProducts({ searchKey: searchKey })
            .then(result => {
                this.claimedProducts = result;
                this.error = undefined;
                if (this.claimedProducts.length == 0) {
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

    get today() {
        return new Date().toISOString().split('T')[0]; // returns YYYY-MM-DD
    }

    poInitStartDate() {
        var poStartDatee = new Date(new Date() - (7 * 24 * 60 * 60 * 1000)); //added 7 days to todays date
        this.stringSearchRSD = poStartDatee.toISOString().substring(0, 10);
        this.poStartDate = this.stringSearchRSD;
    }
    poInitEndDate() {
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
        this.claimList = [];
        this.tableList = [];
        this.currentPage = 1;
        this.addDataToMap('WC_Reporting_organization__c', this.stringSearchRO);
        this.addDataToMap('WC_PO_Number__r.Name', this.stringSearchPOR);
        this.addDataToMap('WC_Batch_Identification__c', this.stringSearchBN);
        this.addDataToMap('WC_Claimer_Id__c', this.stringSearchCN);
        this.addDataToMap('WC_Product_Model__c', this.stringSearchModel);
        this.addDataToMap('WC_Your_Reference__c', this.stringSearchYR);
        this.addDataToMap('POSTARTD', this.stringSearchRSD);
        this.addDataToMap('POENDD', this.stringSearchRED);
        if (this.stringSearchRej != null && this.stringSearchRej != '') {
            if (this.stringSearchRej == 'Yes') {
                this.addDataToMap('WC_Status__c', 'Rejected');
            } else if (this.stringSearchRej == 'No') {
                this.addDataToMap('WC_Status__c', 'Not Rejected');
            }
        }
        this.isLoading = true;
        this.loadingMessage = this.searchMsg;
        getClaimList({
            inputFilterMap: this.mapData
        })
            .then(data => {
                let wrapperData = [];
                wrapperData = data;

                let rows = JSON.parse(JSON.stringify(wrapperData));
                this.claimList = rows;
                this.dataExport = [];
                if (rows != null && rows != undefined) {
                    for (let i = 0; i < rows.length; i++) {
                        let dataParse = rows[i];
                        console.log('Parse--data'+JSON.stringify(dataParse));
                        if (dataParse.WC_POExclusion__c) {
                            this.POValue = dataParse.WC_PO_Exclusion__c;
                            this.poExclusion = true;
                        }
                        else {
                            this.POValue = (dataParse && dataParse.WC_PO_Number__r && dataParse.WC_PO_Number__r.WC_PO_Identification__c) ? dataParse.WC_PO_Number__r.WC_PO_Identification__c : ' ';
                            this.poExclusion = false;
                        }
                        var obj = {
                            'tableClaimerId': dataParse.name,
                            'claimLink': "/philipsclaims/s/wc-claim/" + dataParse.clmId,
                            'claimerClaimIden': dataParse.claimerId,
                            'claimerBatchIden': dataParse.batchIdentification,
                            'claimedProd': dataParse.productModelName,
                            'claimStatus': dataParse.status,
                            'tablePONum': dataParse.purchaseOrderNumber,
                            'tableConfirmDate': (dataParse.confirmationDate) ? dataParse.confirmationDate : ' ',
                            'poExclusionStatus': this.poExclusion
                        }
                        var temp = { ...obj };
                        this.tableList.push(temp);
                        
                        this.dataExport.push([
                            dataParse.name,
                            dataParse.claimantName,
                            dataParse.claimerId,
                            dataParse.claimantAddress,
                            dataParse.batchIdentification,
                            dataParse.claimId,
                            dataParse.yourReference,
                            dataParse.claimType,
                            dataParse.status,
                            dataParse.productModelName,
                            dataParse.productionNumber,
                            dataParse.purchaseDate,
                            dataParse.stockRepair,
                            dataParse.dateReceivedFromConsumer,
                            dataParse.dateReceivedByRepairer,
                            dataParse.repairCompletedDate,
                            dataParse.repairLocation,
                            dataParse.exchangeByModel,
                            dataParse.exchangeProductionNumber,
                            dataParse.voucherIdentification,
                            dataParse.dealerShipToName,
                            dataParse.dealerShipToIdentification,
                            dataParse.dealerShipToAddress,
                            dataParse.dealerShipToCity,
                            dataParse.dealerShipToCountry,
                            dataParse.dealerShipToZipCode,
                            dataParse.dealerSoldToName,
                            dataParse.dealerSoldToIdentification,
                            dataParse.dealerSoldToAddress,
                            dataParse.dealerSoldToCity,
                            dataParse.dealerSoldToCountry,
                            dataParse.dealerSoldToZipCode,
                            dataParse.sellingDealerShipToName,
                            dataParse.sellingDealerShipToIdentification,
                            dataParse.sellingDealerShipToAddress,
                            dataParse.sellingDealerShipToCity,
                            dataParse.sellingDealerShipToCountry,
                            dataParse.sellingDealerShipToZipCode,
                            dataParse.sellingDealerSoldToName,
                            dataParse.sellingDealerSoldToIdentification,
                            dataParse.sellingDealerSoldToAddress,
                            dataParse.sellingDealerSoldToCity,
                            dataParse.sellingDealerSoldToCountry,
                            dataParse.sellingDealerSoldToZipCode,
                            dataParse.exchangeProductToConsumer,
                            dataParse.consumerName,
                            dataParse.consumerPhoneNumber,
                            dataParse.consumerAddress,
                            dataParse.consumerCity,
                            dataParse.consumerCountry,
                            dataParse.consumerZipCode,
                            dataParse.consumerEmailAddr,
                            dataParse.extendedWarrantyIdentification,
                            dataParse.description,
                            dataParse.consumerDistrict,
                            dataParse.consumerRegion,
                            dataParse.symptom,
                            dataParse.condition,
                            dataParse.section,
                            dataParse.defect,
                            dataParse.repair,
                            dataParse.createdDate,
                            dataParse.pickUpPerUnit,
                            dataParse.transportPerUnit,
                            dataParse.sparepartSundriesPerUnit,
                            dataParse.pickUpPerValue,
                            dataParse.transportPerValue,
                            dataParse.sparepartSundriesPerValue,
                            dataParse.othersPerValue,
                            dataParse.othersPerUnit,
                            dataParse.pushitionalLabour,
                            dataParse.refundPerUnit,
                            dataParse.publicTransportConsumer,
                            dataParse.homeService,
                            dataParse.ntfCheck,
                            dataParse.partNumber,
                            dataParse.quantity,
                            dataParse.position,
                            dataParse.sectionCode,
                            dataParse.defectCode,
                            dataParse.repairCode,
                            dataParse.partNumber1,
                            dataParse.quantity1,
                            dataParse.position1,
                            dataParse.sectionCode1,
                            dataParse.defectCode1,
                            dataParse.repairCode1,
                            dataParse.partNumber2,
                            dataParse.quantity2,
                            dataParse.position2,
                            dataParse.sectionCode2,
                            dataParse.defectCode2,
                            dataParse.repairCode2,
                            dataParse.partNumber3,
                            dataParse.quantity3,
                            dataParse.position3,
                            dataParse.sectionCode3,
                            dataParse.defectCode3,
                            dataParse.repairCode3,
                            dataParse.partNumber4,
                            dataParse.quantity4,
                            dataParse.position4,
                            dataParse.sectionCode4,
                            dataParse.defectCode4,
                            dataParse.repairCode4,
                            dataParse.partNumber5,
                            dataParse.quantity5,
                            dataParse.position5,
                            dataParse.sectionCode5,
                            dataParse.defectCode5,
                            dataParse.repairCode5,
                            dataParse.partNumber6,
                            dataParse.quantity6,
                            dataParse.position6,
                            dataParse.sectionCode6,
                            dataParse.defectCode6,
                            dataParse.repairCode6,
                            dataParse.partNumber7,
                            dataParse.quantity7,
                            dataParse.position7,
                            dataParse.sectionCode7,
                            dataParse.defectCode7,
                            dataParse.repairCode7,
                            dataParse.partNumber8,
                            dataParse.quantity8,
                            dataParse.position8,
                            dataParse.sectionCode8,
                            dataParse.defectCode8,
                            dataParse.repairCode8,
                            dataParse.partNumber9,
                            dataParse.quantity9,
                            dataParse.position9,
                            dataParse.sectionCode9,
                            dataParse.defectCode9,
                            dataParse.repairCode9                            
                        ]);

                    }

                    this.totalPage = Math.ceil(this.tableList.length / Number(this.recordSize));
                    this.updateRecords();
                    const accordion = this.template.querySelector('.search-accordion');
                    accordion.activeSectionName = 'B';
                    this.isShowDataTable = true;
                    if(this.tableList.length <=0){
                        this.isExportDisabled = true;
                    }else{
                        this.isExportDisabled = false;
                    }
                    this.isLoading = false;
                }
                
                this.error = undefined;
            })
            .catch(error => {
                this.error = error;
                console.log('Eroor==>' + JSON.stringify(error));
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
            this.totalAmount = this.record.WC_Status__c;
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
            this.loadComponent = true;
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
        this.isLoading = true;
        this.loadingMessage = this.ExpMsg1+'\n'+this.ExpMsg2;
        this.isExportDisabled = true;
        const totalRows = this.worksheet.rowCount;
        for (let j = totalRows; j > 2; j--) {
            try {
                this.worksheet.spliceRows(j, 1);
            } catch (error) {
                console.error(`Error removing row ${j}:`, error.message);
            }
        }
        const totalRowsEnd = this.worksheet.rowCount;
        console.log('---Check vslue'+JSON.stringify(this.dataExport))
        for (let i = 0; i < this.dataExport.length; i++) {
            try {
                this.worksheet.addRow(this.dataExport[i]);
            } catch (error) {
                console.log('Error in adding ', error.message);
            }
        }
        this.handleDownload();
    }

    @wire(getColoumnLabel)
    wiredColoumlabel({ error, data }) {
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
    setRecords2(data) {
        if (data) {
            this.totalRecords = data;
            this.recordSize = Number(this.recordSize);
            this.totalPage = Math.ceil(this.visibleRecords.length / this.recordSize);
            this.updateRecords2();
        }
    }
    updateRecords2() {
        const start = (this.currentPage - 1) * this.recordSize;
        const end = this.recordSize * this.currentPage;
        this.visibleRecords = this.visibleRecords.slice(start, end);
        this.dispatchEvent(new CustomEvent('update', {
            detail: {
                records: this.visibleRecords
            }
        }))
    }

    @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Section_Names__c', picklistValues: ['ACR', 'RR', 'Yes', 'No', 'selectoption','ACS','EIP','EXMS','CRN'] })
    wiredSectionLabels({ error, data }) {
        if (data) {
            this.ReimbursementReportLabel = data['ACR'];
            this.searchMsg = data['ACS'];
            this.ExpMsg1 = data['EIP'];
            this.ExpMsg2 = data['EXMS'];
            this.FN = data['CRN'];

            this.placeholder = data['selectoption'];
            this.options = [...this.options, { label: data['selectoption'], value: 'selectoption' }];
            this.options = [...this.options, { label: data['Yes'], value: 'Yes' }];
            this.options = [...this.options, { label: data['No'], value: 'No' }];
        } else if (error) {
            console.error('Error:', error);
        }
    }

    @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Buttons__c', picklistValues: ['Search', 'Export'] })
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
    handleClaimedProduct(event) {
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
            if (!this.clickedProduct || this.clickedProduct == '') {
                this.template.querySelector('.search-input').value = '';
            }
        }, 1000); // Adjust the delay as needed
    }
    clearBlurTimeout() {
        clearTimeout(this.blurTimeout);
    }
    @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Section_Names__c', picklistValues: ['SF', 'SR'] })
    wiredSectionLabelForAccordian({ error, data }) {
        if (data) {
            this.searchFilterLabel = data['SF'];
            this.searchResultsLabel = data['SR'];
        } else if (error) {
            console.error('Error:', error);
            this.srchLabelDefined = false;
        }
    }

    @wire(getAllPicklistLabels)
    picklistLabels({ error, data }) {
        if (data) {
            this.picklistLabel = data;
            this.isPicklistLoaded = true;
            this.error = undefined;
        } else if (error) {
            this.picklistLabel = [];
            this.error = error;
            console.log('Error in getting picklist field label : ', this.error);
        }
    }

    @wire(getExcelMetadata)
    excelMetadata({ error, data }) {
        if (data) {
            this.excelMetadataRecords = data;
            this.error = undefined;
        } else if (error) {
            this.excelMetadataRecords = [];
            this.error = error;
            console.log('Error in getting excel metadata : ', this.error);
        }
    }

    @wire(getExcelConfiguration)
    excelConfiguration({ error, data }) {
        if (this.isPicklistLoaded && data) {
            this.excelConfig = data;
            this.error = undefined;
            this.generateTemplate(this.excelConfig);
        }
        else if (error) {
            this.excelConfig = [];
            this.error = error;
        }
    }

    generateTemplate(data) {
        const count = {};
        const colorCodes = {};
        const colWidth = {};
        let index = 0;
        this.headerRow1 = [];
        this.headerRow3 = [];

        data.forEach((element) => {
            index++;
            if (!this.headerRow1.includes(this.picklistLabel[element.WC_Section__c])) {
                count[this.picklistLabel[element.WC_Section__c]] = 1;
                this.headerRow1.push(this.picklistLabel[element.WC_Section__c]);
            } else {
                count[this.picklistLabel[element.WC_Section__c]]++;
                this.headerRow1.push('');
            }
            colorCodes[this.picklistLabel[element.WC_Section__c]] = element.WC_Color_Code__c;
            colWidth[this.picklistLabel[element.WC_Section__c]] = element.WC_Column_Width__c;
            this.headerRow3.push(this.picklistLabel[element.WC_Column_Name__c]);
        });

        if (this.excelJsLib) {
            this.worksheet = this.workbook.addWorksheet('Claims Report');

            this.worksheet.addRow(this.headerRow1); // Field Section Row
            this.worksheet.addRow(this.headerRow3); // Field ColumnName Row

            for (let row = 1; row <= this.worksheet.rowCount; row++) {
                this.worksheet.getRow(row).font = { bold: true };
                this.worksheet.views = [
                    { state: 'frozen', ySplit: row }
                ];
                this.worksheet.getRow(row).eachCell((cell) => {
                    cell.protection = {
                        locked: true
                    };
                });
            }
            for (var section in count) {
                for (let row = 1; row <= this.worksheet.rowCount; row++) {
                    for (let col = this.prev + 1; col <= count[section] + this.prev; col++) {
                        this.worksheet.getColumn(col).width = colWidth[section];
                        this.worksheet.getCell(row, col).fill = {
                            type: 'pattern',
                            pattern: 'solid',
                            fgColor: { argb: 'FFFFFFF'}
                           
                        };
                    }
                    this.worksheet.getCell(row, count[section] + this.prev).border = {
                        right: { style: 'thin' }
                    };
                }
                this.prev += count[section];
            }
            // Add data rows from tempList
            if (this.tempList && this.tempList.length > 0) {
                this.tempList.forEach(item => {
                    const rowData = this.headerRow4.map(header => item[header] || '');
                    this.worksheet.addRow(rowData);
                });
            }
            // File name logic (use your own or adapt from Community component)

        } else {
            console.error('ExcelJS library not loaded');
        }
    }
    handleDownload() {
        const now = new Date();
        const year = now.getFullYear();
        const month = String(now.getMonth() + 1).padStart(2, '0');
        const day = String(now.getDate()).padStart(2, '0');
        const hours = String(now.getHours()).padStart(2, '0');
        const minutes = String(now.getMinutes()).padStart(2, '0');
        this.fileName = this.FN+`${year}${month}${day}_${hours}${minutes}`;

        // Important: move triggerDownload inside .then
        this.workbook.xlsx.writeBuffer().then(data => {
            this.excelBlob = new Blob([data], {
                type: 'application/octet-stream'
            });

            // Trigger download only after Blob is ready
            this.triggerDownload(this.excelBlob);
        });

        // Optional delay if you use it for disabling UI
        setTimeout(() => {
            this.isDisabled = false;
        }, 10000);
    }


    triggerDownload(blob) {
        this.isExportDisabled = true;
        const objectUrl = window.URL.createObjectURL(blob);
        const link = document.createElement('a');
        link.href = objectUrl;
        link.download = this.fileName + '.xlsx';
        link.click();
        window.URL.revokeObjectURL(objectUrl);
        this.isLoading = false;
    }
}