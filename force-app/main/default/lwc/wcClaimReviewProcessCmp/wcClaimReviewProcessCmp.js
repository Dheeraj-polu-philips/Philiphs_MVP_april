import { LightningElement,wire } from 'lwc';
import getToBeRevieiwedClaim from '@salesforce/apex/WC_Claim_ReviewScreen.getToBeRevieiwedClaims';
import getColoumnLabel from '@salesforce/apex/WC_Claim_ReviewScreen.getColoumnLabel';
import { getRecord} from "lightning/uiRecordApi";
import CONTACT_ID from "@salesforce/schema/User.ContactId";
import USER_ID from '@salesforce/user/Id';

export default class WcClaimReviewProcessCmp extends LightningElement {
    tableList=[];
    claimList=[];
    visibleRecords=[];

    claimname;
    type;
    Product;
    ClaimntIdent;
    CreatedBy;
    lastmodfiedDate;
    hasLabel= false;

    currentPage = 1;
    totalRecords = 0;
    recordSize = 10;
    totalPage = 0;
    hasConatctId=false;
    userContactId;

    
    @wire(getRecord, { recordId: USER_ID, fields: [CONTACT_ID] })
    wireuser({error,data}){
        if(error){
            this.error;
        }else if(data){
            this.userContactId=data.fields.ContactId.value;
            this.hasConatctId=true;
        }
    }
      
     @wire(getToBeRevieiwedClaim)
        tobeReviewedClaims({error,data}) {
            if (data) {
               // this.tableList= data
                let rows = JSON.parse(JSON.stringify(data));
                if (rows != null && rows != undefined && this.hasConatctId) {
                    for(let i = 0; i < rows.length; i++){
                        let dataParse = rows[i];
                        if(this.userContactId == null){  
                            dataParse.nameURL = "/" + dataParse.Id;
                        }else{
                           dataParse.nameURL = "/philipsclaims/s/wc-claim/" + dataParse.Id;
                        }
                        var obj = {
                            'claimValue':(dataParse.Name) ? dataParse.Name : ' ',
                            'claimantVlaue':(dataParse.WC_Claimant_Name__c) ? dataParse.WC_Claimant_Name__c:' ',
                            'typeValue':(dataParse.WC_ClaimType__c) ? dataParse.WC_ClaimType__c :' ',
                            'ProductValue':(dataParse && dataParse.WC_Product_Model__r && dataParse.WC_Product_Model__r.Name) ? dataParse.WC_Product_Model__r.Name:' ',
                            'lastModifiedValue':(dataParse.LastModifiedDate) ? dataParse.LastModifiedDate : ' ',
                            'nameURL':dataParse.nameURL
                           }
                           var temp={...obj};
                           this.tableList.push(temp);
                           console.log('this.tableLiat--'+JSON.stringify(this.tableList.length));

                    }
                    this.totalPage = Math.ceil(this.tableList.length/Number(this.recordSize));
                    this.updateRecords();
                    console.log('this.tableLiat--'+JSON.stringify(this.tableList));
                    //this.tableList = rows;
                }
                console.log('tablelist----'+JSON.stringify(this.tableList));
                this.error = undefined;
            } else if (error) {
                this.error = error;
                this.record = undefined;
            }
        }
   @wire(getColoumnLabel)
       wiredColoumlabel({error,data}) {
           if (data) {
               this.record = data;
               console.log('this.record--'+JSON.stringify(this.record));
               this.claimname = this.record.Name;
               this.type = this.record.WC_ClaimType__c;
               this.Product = this.record.WC_Product_Model__c;
               this.ClaimntIdent = this.record.WC_Claimant_Name__c;
               this.lastmodfiedDate = this.record.LastModifiedDate;
               this.hasLabel = true;
               this.error = undefined;
           } else if (error) {
               this.error = error;
               this.record = undefined;
           }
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

}