import { LightningElement,track,api,wire} from 'lwc';
import getClaimableProductCountry from '@salesforce/apex/WC_ClaimableProductReport.getClaimableProductCountry';
import getDataToExport from '@salesforce/apex/WC_ClaimableProductReport.getDataToExport';
import getCountryName from '@salesforce/apex/WC_ClaimableProductReport.getCountryName';
import getFieldLabel from '@salesforce/apex/WC_ClaimableProductReport.getFieldLabel';
import Id from '@salesforce/user/Id';
import SHEETJS from '@salesforce/resourceUrl/SheetJs';
import { loadScript } from 'lightning/platformResourceLoader';

export default class WcGetClaimableProductReport extends LightningElement {

    columns;
    @track visibleRecords = [];
    @api isLoaded = false;
    @api isDownloading = false;
    @track error;
    @track fieldMapResult ;
    @track options=[];
    userId = Id;
    currentPage =1;    
    totalRecords =0;    
    recordSize =10;    
    totalPage = 0;
    country;
    getCountry;
    showCountry = false;
    claimableProduct;
    sapData;
    isExportDisabled = true;
    sheetJsInitialized = false;
    queryResult = [];
    masterProduct;
    productGroup;
    countryMap;
    record;
    claimPR;
    selectCnt;
    pleaseWait;
    searchh;
    prModel;
    description;
    matNum;
    eanc;
    prGrp;
    sPolicy;
    applicable;
    prev;
    nxt;
    exp;
    loadingData;
    downData;
    query1 = 'SELECT WC_Country__c,Authorization_Process_Applicable__c, WC_Claimable__c, WC_Service_Policy__c, WC_Master_Product__r.Name,WC_Master_Product__r.WC_Model_Number__c, WC_Master_Product__r.Business_Group_Code__c, WC_Master_Product__r.Business_Group_Name__c,WC_Master_Product__r.Business_Unit_Code__c, WC_Master_Product__r.Business_Unit_Name__c, WC_Master_Product__r.Main_Article_Group_Code__c, WC_Master_Product__r.Main_Article_Group_Name__c, WC_Master_Product__r.Article_Group_Code__c, WC_Master_Product__r.Article_Group_Name__c,WC_Master_Product__r.WC_Product_Group__r.Name,WC_Master_Product__r.WC_Product_Group__r.WC_Description__c, WC_Master_Product__r.WC_Latest_SAP_Product_Reference__r.WC_Material_Number__c, WC_Master_Product__r.WC_Latest_SAP_Product_Reference__r.WC_Model_Description__c, WC_Master_Product__r.WC_Latest_SAP_Product_Reference__r.WC_EAN_UPC__c , WC_Master_Product__r.WC_Latest_SAP_Product_Reference__r.WC_Hazardous_Material_Number__c FROM WC_Product_Service_Policy__c';
    row = {};
    row2 = {};
    ws;
    wb;
    fileName;
    queryResult2 = [];;
   

    connectedCallback(){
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
        this.getCountryNameMap();
        this.getClaimableProductCount();  
    }

    /* This method is used for getting the labels used in translation */
    @wire(getFieldLabel)
    wiredFieldlabel({error,data}) {
        
        if (data) {
            this.record = data;
            this.claimPR = this.record.CPR;
            this.selectCnt = this.record.SCT;
            this.pleaseWait = this.record.PWLD;
            this.searchh = this.record.Search;
            this.prModel = this.record.PM;
            this.description = this.record.DS;
            this.matNum = this.record.MN;
            this.eanc = this.record.EANCode;
            this.prGrp = this.record.PG;
            this.sPolicy = this.record.SP;
            this.applicable = this.record.APA;
            this.prev = this.record.Previous;
            this.nxt = this.record.Next;     
            this.exp = this.record.Export; 
            this.loadingData = this.record.PWLD;
            this.downData = this.record.PWDD;  
            
            console.log('applicable====>',JSON.stringify(this.applicable));

            this.columns = [
                { label: this.prModel, fieldName: 'Product Model' , type: 'text'},
                { label: this.description, fieldName: 'Description', type: 'text' },
                { label: this.matNum, fieldName: 'Material Number', type: 'text' },
                { label: this.eanc, fieldName: 'EAN Code', type: 'text' },
                { label: this.prGrp, fieldName: 'Product Group', type: 'text' },
                { label: this.sPolicy, fieldName: 'Service Policy', type: 'text' },
                { label: this.applicable, fieldName: 'Authorization Process Applicable', type: 'text' },
            ];
            
        }
        else if (error) {
            console.error("Label Error", error);
        }
    }        

    /* This method is used for getting the country value */
    getClaimableProductCount(){
        getClaimableProductCountry()
        .then(result => {
            this.country = result;
            if(result.length === 1){
             this.getCountry = this.country;
             this.doSearch();
                this.showCountry = false;
            }
            else if(this.country != null && this.country !=undefined){
                for(let i =0;i<this.country.length;i++){
                    const option = {
                        label: this.countryMap[this.country[i]],
                        value: this.country[i],
                    };
                    this.options = [ ...this.options,option];
                }
                this.showCountry = true;    
            }
        })
        .catch(error => {
            this.error = error;
        });
    }

    /* This method is used for executing the query */
    doSearch() {
        console.log('entered1');
        this.isLoaded = true;
        this.queryResult = [];
        this.queryResult2 = [];
        this.productName = [];
        const str = this.query1+' WHERE WC_Country__c =' + "'" + this.getCountry + "'" + ' AND' +' WC_Master_Product__r.WC_Latest_SAP_Product_Reference__c !=null' +' LIMIT 50000' ;
        console.log('enetred2');
        getDataToExport({ query: str })
            .then(result => {
                this.row ={};
                this.row2 ={};
                this.queryResult = [];
                this.queryResult2 = [];
                this.claimableProduct = result;
                console.log('this.claimableProduct length-->',this.claimableProduct.length);

                this.parseResult();
                this.error = undefined;
                this.setRecords(result);
                this.getRecords(result);
                this.isLoaded = false;     
            })

            .catch(error => {
                console.log('Errorrrrr======',JSON.stringify(error));
                this.error = error;
                this.claimableProduct = undefined;
            });
    }

    /* This method is used for preparing the report data */
    parseResult(){
        this.currentPage = 1;
        this.queryResult = [];
        this.queryResult2 = [];
        this.claimableProduct.forEach((element) => {
            if(element.WC_Claimable__c == true)
            {
                this.row2['Product Model'] = element.WC_Master_Product__r.Name;
                this.row2['Description'] = element.WC_Master_Product__r.WC_Latest_SAP_Product_Reference__r.WC_Model_Description__c;
                this.row2['Material Number'] = element.WC_Master_Product__r.WC_Latest_SAP_Product_Reference__r.WC_Material_Number__c;
                this.row2['EAN Code'] = element.WC_Master_Product__r.WC_Latest_SAP_Product_Reference__r.WC_EAN_UPC__c;
                this.row2['Product Group'] = element.WC_Master_Product__r.WC_Product_Group__r?.Name;
                this.row2['Service Policy'] = element.WC_Service_Policy__c;
                this.row2['Authorization Process Applicable'] = element.Authorization_Process_Applicable__c;
                this.queryResult2.push({ ...this.row2});

                this.row['Country'] = element.WC_Country__c;
                this.row['Product Model'] = element.WC_Master_Product__r.Name;
                this.row['EAN Code'] = element.WC_Master_Product__r.WC_Latest_SAP_Product_Reference__r.WC_EAN_UPC__c;
                this.row['Material Number'] = element.WC_Master_Product__r.WC_Latest_SAP_Product_Reference__r.WC_Material_Number__c;
                this.row['Description'] = element.WC_Master_Product__r.WC_Latest_SAP_Product_Reference__r.WC_Model_Description__c;
                this.row['Product Group'] = element.WC_Master_Product__r.WC_Product_Group__r?.Name;
                this.row['Product Group Description'] = element.WC_Master_Product__r.WC_Product_Group__r?.WC_Description__c;
                this.row['Service Policy'] = element.WC_Service_Policy__c;
                this.row['Business'] = element.WC_Master_Product__r.Business_Group_Code__c;
                this.row['Business Description'] = element.WC_Master_Product__r.Business_Group_Name__c;
                this.row['Business Unit'] = element.WC_Master_Product__r.Business_Unit_Code__c;
                this.row['Business Unit Description'] = element.WC_Master_Product__r.Business_Unit_Name__c;
                this.row['Main Article Group'] = element.WC_Master_Product__r.Main_Article_Group_Code__c;
                this.row['Main Article Group Description'] = element.WC_Master_Product__r.Main_Article_Group_Name__c;
                this.row['Article Group'] = element.WC_Master_Product__r.Article_Group_Code__c;
                this.row['Article Group Description'] = element.WC_Master_Product__r.Article_Group_Name__c;
                this.row['Claimable'] = element.WC_Claimable__c;
                this.row['Authorization Process Applicable'] = element.Authorization_Process_Applicable__c;
                this.row['Hazardous Material Number'] = element.WC_Master_Product__r.WC_Latest_SAP_Product_Reference__r.WC_Hazardous_Material_Number__c;
                this.queryResult.push({ ...this.row});
            }
        });
        console.log('this.queryResultlength-->',this.queryResult.length);
        if(this.claimableProduct!=null && this.claimableProduct!=undefined && this.claimableProduct.length>0){
            this.isExportDisabled = false;
            const datenow = new Date();
            let creationTime = datenow.toISOString().replace("T"," ").substring(0, 19);
            this.fileName = this.getCountry + ' ' + creationTime + '.xlsx';
            this.ws = XLSX.utils.json_to_sheet(this.queryResult); 
            this.wb = XLSX.utils.book_new();
            XLSX.utils.book_append_sheet(this.wb, this.ws, 'Data');    
        }
        this.isExportDisabled = false;
    }
    
    handleChange(event){
       this.getCountry=event.detail.value;
       this.doSearch();  
    }
    
    getRecords(){
        return this.visibleRecords;
    } 
           
    setRecords(data){
        if(data){
            this.totalRecords = data;
            this.recordSize = Number(this.recordSize);
            this.totalPage = Math.ceil(this.queryResult.length/this.recordSize);
            this.updateRecords();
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

    get disablePrevious(){
        return this.currentPage<=1;
    }
    get disableNext(){
        return this.currentPage>=this.totalPage;
    }
    previousHandler(){
        if(this.currentPage>1){
            this.currentPage = this.currentPage-1;
            this.updateRecords();
        }
    }
    nextHandler(){
        if(this.currentPage < this.totalPage){
            this.currentPage = this.currentPage+1;
            this.updateRecords();
        }
    }
    updateRecords(){
        const start = (this.currentPage-1)*this.recordSize;
        const end = this.recordSize*this.currentPage;
        this.visibleRecords = this.queryResult.slice(start, end);
        this.dispatchEvent(new CustomEvent('update',{ 
            detail:{ 
                records:this.visibleRecords
            }
        }))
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

    /* This method is used for using search functionality on UI */
    handleSearch(event) {
        const searchKey = event.target.value.toLowerCase();
        if (searchKey) {
           this.visibleRecords = this.queryResult2;
            if (this.visibleRecords) {
                let searchRecords = [];
                searchRecords = this.queryResult2.filter(record => 
                    Object.values(record).some(val => String(val).toLowerCase().includes(searchKey))
                );
                this.visibleRecords = searchRecords;
                this.setRecords2(this.visibleRecords);
            }
        } else {
            this.visibleRecords = this.queryResult2;
            this.setRecords2(this.visibleRecords);
        }
    }

    /* This method is used for downloading the report */
    handleDownload(){
        this.isDownloading = true;
        setTimeout(()=>{
            this.isDownloading = false;
            this.handleExport();
        },2000);
    }   

    getCountryNameMap(){
        getCountryName()
        .then(result => {
            this.countryMap = result;
        })
        .catch(error => {
            this.error = error;
        });
    }
    
    /* This method is used for downloading the report */
    async handleExport(){
         
            XLSX.writeFile(this.wb, this.fileName);
      } 
    

}