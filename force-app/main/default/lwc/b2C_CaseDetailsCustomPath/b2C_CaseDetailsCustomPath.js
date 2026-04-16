import { LightningElement, api, wire, track } from 'lwc';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import { getPicklistValues , getPicklistValuesByRecordType } from 'lightning/uiObjectInfoApi';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { refreshApex } from '@salesforce/apex';
import { RefreshEvent } from 'lightning/refresh';
import CASE_OBJECT from '@salesforce/schema/Case';
import ID_FIELD from '@salesforce/schema/Case.Id';
import CASEDOMAIN_FIELD from '@salesforce/schema/Case.Case_Domain__c';
import SECTIONS_FIELD from '@salesforce/schema/Case.B2C_Sections__c';
import STATUS_FIELD from '@salesforce/schema/Case.Status';
import CASE_COUNTRY from '@salesforce/schema/Case.Country__c';
import WORK_SHOP from '@salesforce/schema/Case.Workshop__c'; //Added by Nithin Vemula
import MAG_CODE from '@salesforce/schema/Case.Product__r.Main_Article_Group_Code__c';
import PIN_CODE from '@salesforce/schema/Case.Account.PersonOtherPostalCode';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { updateRecord } from 'lightning/uiRecordApi';
import customFieldApiNames from '@salesforce/apex/B2C_CaseDetailsServiceClass.getCaseFieldApiNames';
import LightningConfirm from 'lightning/confirm';

const FIELDS = [ID_FIELD , CASEDOMAIN_FIELD , SECTIONS_FIELD, STATUS_FIELD, WORK_SHOP, MAG_CODE, PIN_CODE, CASE_COUNTRY];    

export default class B2C_CaseDetailsCustomPath extends LightningElement {    
    @api recordId;
    @api objectApiName;
    @track showSpinner = false;
    @track dependentPicklist;
    controllingPicklist=[];
    finalDependentVal;    
    @track error;
    @track selectedValue = 'Details';
    @track selectedValueTemp = 'Details';
    @track detailSection = false;
    @track hybrisSection = false;
    @track productSection = false;
    @track woSection = false;
    @track wrapSection = false;    
    @api caseDomain;
    @track caseStatus;
    @track caseCountry;
    //Added By Nithin
    @api workShopCountries;
    @track workShop;
    @track magCode;
    @track pinCode;
    @track showPinCodeMatcher = false;//
    @track showSpinner = true;
    @track isWarninginChild =false;
    @track previoussection;   
    @track isinitialLoad = true; 
    @track caseStatusPrev = '';
    @track pathSectionNames =[
        {"label":"Details","value":"Details"},        
        {"label":"Product","value":"Product"},        
        {"label":"Wrap Up","value":"Wrap Up"}
    ]   
    
    @wire(getObjectInfo, { objectApiName: CASE_OBJECT })
    objectInfo;
        
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })                            
    wiredRecorddetails({ error, data }) {
        if (data) {
            this.record = data;
            this.error = undefined;            
            this.caseDomain = getFieldValue(data, CASEDOMAIN_FIELD); 
            this.caseStatus = getFieldValue(data, STATUS_FIELD); 
            //added by Nithin 
            this.workShop = getFieldValue(data, WORK_SHOP);  
            this.magCode = getFieldValue(data, MAG_CODE);  
            this.pinCode = getFieldValue(data, PIN_CODE); 
            this.caseCountry = getFieldValue(data, CASE_COUNTRY);
            if((this.workShop == null || this.workShop == '') && (this.workShopCountries && this.workShopCountries.includes(this.caseCountry)) && (this.caseDomain == 'CARE')){
                this.showPinCodeMatcher = true;
            }   
            //End of changes by Nithin          
            if(this.dependentPicklist && this.caseDomain){                                
                if( this.caseStatus == 'Closed' && this.caseStatus != this.caseStatusPrev ){                    
                    this.selectedValue = 'Wrap Up';
                    this.selectedValueTemp = 'Wrap Up';        
                    this.detailSection = false;
                    this.productSection = false;
                    this.hybrisSection = false;
                    this.woSection = false;
                    this.wrapSection = true;
                    this.isinitialLoad  = false;
                    this.caseStatusPrev = this.caseStatus;
                }
                
                this.fetchDependentValue(this.caseDomain);
                
                
            }else{
                this.finalDependentVal = this.pathSectionNames;
            }
            this.caseStatusPrev = this.caseStatus;

        } else if (error) {
            this.error = error;
            this.record = undefined;
            console.log('error >>> ' + JSON.stringify(error));
            this.showSpinner = false;
        }
    } 
    
    
    @wire(getPicklistValuesByRecordType, { objectApiName: CASE_OBJECT, recordTypeId:'$objectInfo.data.defaultRecordTypeId'})
    fetchPicklist({error,data}){
        if(data && data.picklistFieldValues){                    
            let optionsValue = {}
            optionsValue["label"] = "--None--";
            optionsValue["value"] = "--None--";
            this.controllingPicklist.push(optionsValue);        
            data.picklistFieldValues["Case_Domain__c"].values.forEach(optionData => {
                this.controllingPicklist.push({label : optionData.label, value : optionData.value});
            });
            this.dependentPicklist = data.picklistFieldValues["B2C_Sections__c"];            
            this.detailSection = true; 
            if(this.caseDomain){                
                this.fetchDependentValue(this.caseDomain);
            }else{
                this.finalDependentVal = this.pathSectionNames;
            }
            this.caseStatusPrev = this.caseStatus;            
            if(this.caseStatus == 'Closed'){                
                this.selectedValue = 'Wrap Up';
                this.selectedValueTemp = 'Wrap Up'; 
                this.detailSection = false;
                this.productSection = false;
                this.hybrisSection = false;
                this.woSection = false;
                this.wrapSection = true;                                
            }         
            this.showSpinner = false;
        }
    }

    get picklistValues() {
        let itemsList = [];                        
        if (this.finalDependentVal) {                            
            let selectedUpTo = 0;
            let classList;
            let iconName;            
            this.finalDependentVal.forEach((item) => {                
                if (item.value === this.selectedValue) {
                    classList = 'slds-path__item slds-is-current slds-is-active';
                    selectedUpTo++;
                } else {
                    classList = 'slds-path__item slds-is-current';
                }                     
                
                if(item.value == 'Details'){
                    iconName = 'standard:case';
                }else if(item.value == 'Hybris'){
                    iconName = 'standard:orders';
                }else if(item.value == 'Product'){
                    iconName = 'standard:products';
                }else if(item.value == 'WO'){
                    iconName = 'standard:work_order';
                }else{
                    iconName = 'standard:case_wrap_up';
                }
                
                itemsList.push({
                    pItem: item.value,
                    classList: classList,
                    iconName : iconName
                })                
            });                
            return itemsList;            
            }        
        return null;
    }
  
    fetchDependentValue(caseTypeforcheck){
        this.finalDependentVal=[];        
        const selectedVal = caseTypeforcheck;        
        if(this.dependentPicklist){
            let controllerValues = this.dependentPicklist.controllerValues;
        this.dependentPicklist.values.forEach(depVal => {            
            depVal.validFor.forEach(depKey =>{
                if(depKey === controllerValues[selectedVal]){                    
                    this.finalDependentVal.push({label : depVal.label, value : depVal.value});                    
                }
            });
            
        });
        }
        if(this.finalDependentVal.length ===0){
            this.finalDependentVal = this.pathSectionNames;
        }
        
    }
        
    handleSelect(event) {                
        this.selectedValue = event.currentTarget.dataset.value;
        this.selectedValueTemp = this.selectedValue;        
        this.handleAttributes();
    }

    handleshowwarning(event){
        this.isWarninginChild = event.detail.isitEditMode;
        this.previoussection = event.detail.sectionname;              
    }

    async handleCancel(){                   
        const result = await LightningConfirm.open({
            message: 'You are currently in edit mode. Any modifications you make will be lost if you switch to a different section.',
            variant: 'header',
            label: 'Please Confirm',
            theme: 'warning'
            
        });
        if(result==true){            
            this.isWarninginChild = false;
            this.selectedValue = this.selectedValueTemp;            
            this.handleAttributes();
        }
    }

    handleAttributes(){        
        switch (this.selectedValue) {
            case 'Details':
                            if(this.isWarninginChild){
                                this.handleCancel();
                                this.selectedValue = this.previoussection;
                                break;
                            }else{
                                this.detailSection = true;                            
                                this.hybrisSection = false;
                                this.woSection = false;
                                this.productSection = false;
                                this.wrapSection = false;
                            }
                break;           
                case 'Hybris':
                            if(this.isWarninginChild){                                
                                this.handleCancel();
                                this.selectedValue = this.previoussection;
                                break;
                            }else{
                                this.detailSection = false;                            
                                this.hybrisSection = true;
                                this.woSection = false;
                                this.productSection = false;
                                this.wrapSection = false;
                            }
                break;               
            case 'Product':
                            if(this.isWarninginChild){                                
                                this.handleCancel();
                                this.selectedValue = this.previoussection;                                
                                break;
                            }else{
                                this.detailSection = false;                            
                                this.productSection = true;
                                this.hybrisSection = false;
                                this.woSection = false;
                                this.wrapSection = false;
                            }
                            
                break;
            case 'WO':
                            if(this.isWarninginChild){                                
                                this.handleCancel();                                
                                this.selectedValue = this.previoussection;
                                break;
                            }else{
                                this.detailSection = false;
                                this.productSection = false;
                                this.hybrisSection = false;                            
                                this.woSection = true;
                                this.wrapSection = false;
                            }
                            
                break;
            case 'Wrap Up':
                            if(this.isWarninginChild){                                
                                this.handleCancel();                                
                                this.selectedValue = this.previoussection;
                                break;
                            }else{
                                this.detailSection = false;
                                this.productSection = false;
                                this.hybrisSection = false;                            
                                this.woSection = false;
                                this.wrapSection = true;
                            }                            
                break;
            default:
                            this.detailSection = false;                            
                            this.woSection = false;
                            this.hybrisSection = false;
                            this.productSection = false;
                            this.wrapSection = false;
        }
    }    
        
}