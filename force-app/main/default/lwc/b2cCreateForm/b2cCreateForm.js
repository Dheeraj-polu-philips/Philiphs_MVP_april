import { LightningElement,api,track,wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getFocusedTabInfo, closeTab } from 'lightning/platformWorkspaceApi';
import getAccBasedOnPageRefId from '@salesforce/apex/B2C_CreateFormController.accBasedOnPageRefId';
import createCaseMethod from '@salesforce/apex/B2C_CreateFormController.createCaseActionMethod';
import { reduceErrors } from 'c/b2cCaseErrorUtil';
import CASE_OBJECT from '@salesforce/schema/Case';
import getDomainData from '@salesforce/apex/B2C_CreateFormController.getCaseDomainFromKey';

export default class B2cCreateForm extends NavigationMixin(LightningElement) {
    @api domainDefaultvalue;
    @api originDefaultvalue;
    @api caseTypeDefaultvalue;
    @api objectApiName = 'Case';
    @api recordId;
    @api hybrisCase;
    @api myPhilipsCase;
    @api productDetail = {Id: null, Name: null, Group_Code__c: null, Category_Code__c: null, SubCategory_Code__c: null, Medical_Device__c:null};
    @api pageRefId;
    @api pageRefPhone;
    @api purchaseDateValue;
    @api serialNumberVal;
    @track customIcon = false;
    @api pageRefDomain;
    accRecId;
    activeSections = ['CaseInformation'];
    @track showSpinner = true;
    @track errorMessage = [];
    prodRecTypeId;
    focusedTabInfo;
    pageRefAccPresent = false;
    pageRefAssetId;
    @track showerrorMsgPopup = true;
    @track messageTitle;
    pageRefAstProdPresent = false;
    @api hybrisOrderInfo = {Order_Number1__c: null, Detailed_Order_Status__c:null, Delivery_Address__c:null, Site__c:null, Store__c:null, Tracking_Ids__c:null};

    connectedCallback(){
        if(! this.productDetail){
            this.productDetail = {Id: null, Name: null, Group_Code__c: null, Category_Code__c: null, SubCategory_Code__c: null, Medical_Device__c:null };
        }
        if(this.pageRefId){
            this.getPageRefAccDetails();
        }
        this.originDefaultvalue = 'Phone';
        if(this.hybrisCase){
            this.domainDefaultvalue = 'ONLINE SHOP';
        }else if(this.myPhilipsCase){
            this.domainDefaultvalue = 'CARE';
        }
        if(this.pageRefDomain){
            let domainStr = this.pageRefDomain;
            let parts = domainStr.split('-');
            if (parts.length >= 3) {
                let domainVal = parts[2];
                this.getDomainValue(domainVal);
            }
        }
        this.getCurTabId();
    }
    renderedCallback(){
        if(!this.focusedTabInfo){
            this.getCurTabId();
        }
    }
    @wire(getObjectInfo, { objectApiName: CASE_OBJECT })
    caseObjData({error,data}){
        if(data){
                if (data.recordTypeInfos) {
                    for (let key in data.recordTypeInfos) {
                        if(data.recordTypeInfos[key].name != 'Master' && data.recordTypeInfos[key].available){
                            if(data.recordTypeInfos[key].name == 'Products'){
                                this.prodRecTypeId = key;
                            }
                        }
                    }
                }
                else if (error) {
                    console.log('Error while get record types',error);
                }
        }else if(error){
                console.log('error->',error);
        }
    }
    get modalFooterStyle() {
        return 'z-index:300; position: sticky;bottom: 5%; width: 100%;height:60px; box-sizing:border-box; box-shadow:var(--lwc-shadowDocked,0 -7px 7px 0 rgb(243, 243, 243));';
    }
    get compStyle(){
        if(this.hybrisCase || this.myPhilipsCase){
            return 'max-width: 50%; margin-left: 25%;';
        }
        return '';
    }
    domainValueChangeHandler(event){
        this.domainDefaultvalue = event.target.value;
    }
    originHandleChange(event){
        this.originDefaultvalue = event.target.value;
    }
    handleLoad(event) {
        this.showSpinner=false; 
    }
    handleCancel(){
        if(this.focusedTabInfo){
            closeTab(this.focusedTabInfo);
        }else{
            getFocusedTabInfo().then((tabInfo) => {
                this.focusedTabInfo = tabInfo.tabId;
                closeTab(this.focusedTabInfo);
            }).catch(function(error) {
                console.log(error);
            }); 
        }      
    }
    hideerrorMsg(){
        this.showerrorMsgPopup = !this.showerrorMsgPopup;   
    }
    handleSubmitApex(event){
        this.showSpinner = true;
        event.preventDefault();
        event.stopImmediatePropagation();
        this.errorMessage = [];
        this.customIcon = false;
        this.messageTitle = null;
        const fields = event.detail.fields;
        this.errorMessage = [];
        if(this.pageRefPhone){
            fields["Phone_Number__c"] = this.pageRefPhone; 
        }
        if(this.prodRecTypeId){
            fields["RecordTypeId"] = this.prodRecTypeId;
        }
        fields["Status"] = 'In Progress';
        fields["Order_Number1__c"] = this.hybrisOrderInfo.Order_Number1__c;
        fields["Detailed_Order_Status__c"] = this.hybrisOrderInfo.Detailed_Order_Status__c;
        fields["Delivery_Address__c"] = this.hybrisOrderInfo.Delivery_Address__c;
        fields["Site__c"] = this.hybrisOrderInfo.Site__c;
        fields["Store__c"] = this.hybrisOrderInfo.Store__c;
        fields["Tracking_Ids__c"] = this.hybrisOrderInfo.Tracking_Ids__c;
        
        if(this.pageRefAccPresent){
            fields["No_Info_Account__c"] = false;
            fields["AccountId"] = this.accRecId;
        }else{
            fields["No_Info_Account__c"] = true;
        }
        if(this.pageRefAssetId){
            fields["AssetId"] = this.pageRefAssetId;
        }
        if(this.productDetail.Id){
            fields["Product__c"] = this.productDetail.Id;
        }
        this.createCaseMethd(fields); 

    }
    createCaseMethd(caseValuesJSON){
        this.errorMessage = [];
        let caseDataJSON = JSON.stringify(caseValuesJSON);
        createCaseMethod({
            caseJSON: caseDataJSON
        })
        .then((result) => {
            if(result){
                this.navigateToRec(result);
            }else{
               this.showSpinner = false;
            }
        })
        .catch((error) => {
            console.log('Case Error', error);
            this.errorMessage.push(reduceErrors(error));
            this.customIcon = true;
            this.showerrorMsgPopup = true;
            this.showSpinner = false;
        });    
    }
    navigateToRec(varId){
        let recId = varId;
        this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
                actionName: 'view',
                recordId: recId
            }
        }, true);
    }
    getCurTabId(){
        if(! this.focusedTabInfo){
            getFocusedTabInfo().then((tabInfo) => {
                if(Object.entries(tabInfo.subtabs).length >0){
                    for (let i = 0; i < Object.entries(tabInfo.subtabs).length; i++) {
                        if (tabInfo.subtabs[i].pageReference.attributes.name == 'c:b2cCreateForm') {
                            console.log('subTabId selected',tabInfo.subtabs[i].tabId);
                            this.focusedTabInfo = tabInfo.subtabs[i].tabId;
                        }
                    }
                    if(! this.focusedTabInfo){
                        this.focusedTabInfo = tabInfo.tabId;
                    }
                }else{
                    this.focusedTabInfo = tabInfo.tabId;
                }
            }).catch(function(error) {
                console.log(error);
            }); 
        }
    }
    getPageRefAccDetails(){
        getAccBasedOnPageRefId({
            pageRefId: this.pageRefId,
            prodId: this.productDetail.Id,
            assetPurchDate: this.purchaseDateValue,
            assetSerialNo: this.serialNumberVal
        })
        .then((result) => {
            if(result.accRecId){
                this.pageRefAccPresent = true;
                this.accRecId=result.accRecId;
            }
            if(result.astRecord){
                this.pageRefAssetId = result.astRecord.Id;
                this.purchaseDateValue = result.astRecord.PurchaseDate;
                this.serialNumberVal = result.astRecord.SerialNumber;
            }
            if(result.prodRecord){
                this.pageRefAstProdPresent = true;
                this.productDetail = result.prodRecord;
            }
        })
        .catch((error) => {
            console.log('acc fetch error',error);
        });
    }
    getDomainValue(keyVal){
        let domainKey = keyVal;
        getDomainData({
            domKey : domainKey
        })
        .then((result) => {
            if(result){
                this.domainDefaultvalue = result;
            }
        })
        .catch((error) => {
            console.log('metadata fetch error',error);
        });
    }
    get phoneCall(){
        if(this.pageRefPhone){
            return true;
        }
        return false;
    }
    
}