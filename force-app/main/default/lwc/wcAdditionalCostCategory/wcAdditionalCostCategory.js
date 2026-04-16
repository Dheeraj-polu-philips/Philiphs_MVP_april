import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import fecthaddcostcategory from '@salesforce/apex/WC_claimscreen_utlityClass.fecthaddcostcategory';
import deleteRec from '@salesforce/apex/WC_claimscreen_utlityClass.deleteRec';
import CLAIM_ADD_OBJECT from '@salesforce/schema/WC_Claim_Additional_Cost_Category__c';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import WC_CHARGING_TYPE_FIELD from '@salesforce/schema/WC_Claim_Additional_Cost_Category__c.WC_Charging_Type__c';

export default class WcAdditionalCostCategory extends LightningElement {
    label = {
        Type: '',
        Quantity: '',
    };
    @api
    checkValidity() {

        let isValid = true;
        for (let i = 0; i < this.additionalcostcategorylist.length; i++) {
            if (this.additionalcostcategorylist[i].WC_Quantity != 0 && this.additionalcostcategorylist[i].WC_Quantity != null
                && this.additionalcostcategorylist[i].WC_Quantity != 'undefined' && this.additionalcostcategorylist[i].error) {
                isValid = false;
            }
        }
        return isValid;
    }

    @track pgId;
    @wire(getObjectInfo, { objectApiName: CLAIM_ADD_OBJECT })
    claimAddItemMetadata;

    @track ChargingTypeOptions = [];
    @wire(getPicklistValues, {
        recordTypeId: '$claimAddItemMetadata.data.defaultRecordTypeId',
        fieldApiName: WC_CHARGING_TYPE_FIELD
    })
    picklistValues({ error, data }) {
        if (data) {
            this.ChargingTypeOptions = data.values.map(option => ({
                label: option.label,
                value: option.value
            }));
            this.fecthaddcostcategory(this.pgId);
        } else if (error) {
            console.error('Error fetching picklist values: ', error);
        }
    }
    @wire(getObjectInfo, { objectApiName: CLAIM_ADD_OBJECT })
    claimInfo({ data, error }) {
        if (data) {
            this.label = {
                Type: data.fields.WC_Charging_Type__c.label,
                Quantity: data.fields.WC_Quantity__c.label,

            };
        }
    }
    types = [];
    @api acctId;
    @api editClaim;
    @api isCommunityUser;
    @api additionalSection;
    @api userInfo;
    @api accError;
    @track additionalcostcategorylist = [];
    @track noRecords = true;
    // @track bothVendorCustomer = true;
    claimcostcategory = [];
    connectedCallback() {
        if (this.editClaim != null) {
            this.pgId = this.editClaim.WC_Associated_Product_Group_Vendor__c;
            this.claimcostcategory = this.editClaim.ClaimAddCostCategory__r;
            this.fecthaddcostcategory(this.pgId);
        }
        // this.noRecords = true;

    }
    renderedCallback() {
        if (this.userInfo != null && this.isCommunityUser) {
            this.bothVendorCustomer = (this.userInfo.Contact.Account.WC_Vendor_SAP_Id__c == null)
                || (this.userInfo.Contact.Account.WC_Claimer_Category__c == 'CA05' || this.userInfo.Contact.Account.WC_Claimer_Category__c == 'CA08');
        }
    }

    @api
    fecthaddcostcategory(pgId) {
        if (pgId != null) {
            this.fecthaddcostcategory(pgId);
        } else {
            this.noRecords = true;
            this.additionalcostcategorylist = [];
        }

    }
  
    fecthaddcostcategory(pgId) {
        fecthaddcostcategory({
            prdgpId: pgId
        })
            .then(result => {
                this.additionalcostcategorylist = []; // Reset the list
                const resultList = [];
                const resultMap = new Map(); // To track what's already included

                result.forEach(record => {
                    let additionalCostCategory;
                    let additionalCostCategorylabel;

                    const labelName = this.ChargingTypeOptions.find(picklist =>
                        picklist.value === record.WC_Additional_Cost_Category__c
                    );

                    if (labelName) {
                        additionalCostCategory = labelName.value;
                        additionalCostCategorylabel = labelName.label;
                    }

                    const matches = this.editClaim?.ClaimAddCostCategory__r?.filter(
                        item => item.WC_Charging_Type__c === record.WC_Additional_Cost_Category__c
                    ) || [];

                    console.log('## matches==>' + JSON.stringify(matches));

                    // First record (non-deletable)
                    let recId = null;
                    let quantity = null;

                    if (matches.length > 0) {
                        recId = matches[0].Id;
                        quantity = matches[0].WC_Quantity__c;
                    }

                    const mappedRecord = {
                        WC_Additional_Cost_Category: additionalCostCategory,
                        WC_Additional_Cost_CategoryLabel: additionalCostCategorylabel,
                        WC_Associated_Product_Group: record.WC_Associated_Product_Group__c,
                        WC_Max_No_of_Units: record.WC_Max_No_of_Units__c,
                        WC_Charging_Amount_Per_Unit: record.WC_Charging_Amount_Per_Unit__c,
                        CurrencyIsoCode: record.CurrencyIsoCode,
                        WC_Quantity: quantity,
                        Id: recId,
                        ShowDelete: false
                    };

                    resultList.push(mappedRecord);
                    resultMap.set(record.WC_Additional_Cost_Category__c, true);

                    // Remaining duplicates (deletable)
                    for (let i = 1; i < matches.length; i++) {
                        resultList.push({
                            WC_Additional_Cost_Category: additionalCostCategory,
                            WC_Additional_Cost_CategoryLabel: additionalCostCategorylabel,
                            WC_Associated_Product_Group: record.WC_Associated_Product_Group__c,
                            WC_Max_No_of_Units: record.WC_Max_No_of_Units__c,
                            WC_Charging_Amount_Per_Unit: record.WC_Charging_Amount_Per_Unit__c,
                            CurrencyIsoCode: record.CurrencyIsoCode,
                            WC_Quantity: matches[i].WC_Quantity__c,
                            Id: matches[i].Id,
                            ShowDelete: true
                        });
                    }
                });

                // Add missing claim categories not in result
                if (this.editClaim?.ClaimAddCostCategory__r) {
                    this.editClaim.ClaimAddCostCategory__r.forEach(editRec => {
                        if (!resultMap.has(editRec.WC_Charging_Type__c)) {
                            const labelName = this.ChargingTypeOptions.find(picklist =>
                                picklist.value === editRec.WC_Charging_Type__c
                            );
                            const additionalCostCategorylabel = labelName?.label;
                            const additionalCostCategory = labelName?.value;

                            resultList.push({
                                WC_Additional_Cost_Category: additionalCostCategory,
                                WC_Additional_Cost_CategoryLabel: additionalCostCategorylabel,
                                WC_Associated_Product_Group: null,
                                WC_Max_No_of_Units: null,
                                WC_Charging_Amount_Per_Unit: null,
                                CurrencyIsoCode: null,
                                WC_Quantity: editRec.WC_Quantity__c,
                                Id: editRec.Id,
                                ShowDelete: true
                            });
                        }
                    });
                }

                this.additionalcostcategorylist = resultList;
                console.log('## this.additionalcostcategorylist==>' + JSON.stringify(this.additionalcostcategorylist));
                this.noRecords = this.additionalcostcategorylist.length === 0;

            })
            .catch(error => {
                console.log(error);
                this.noRecords = true;
            });
    }



    handleInputChange(event) {
        const maxvalue = event.target.max;
        const allInputs = this.template.querySelectorAll('lightning-input');
        this.additionalcostcategorylist[event.target.dataset.index].WC_Quantity = event.detail.value;
        let isValid = true;
        allInputs.forEach(input => {
            if (input.required && !input.reportValidity()) {
                isValid = false;
            }
        });

        if (event.detail.value > maxvalue) {
            this.additionalcostcategorylist[event.target.dataset.index].error = true;
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: this.accError + ' ' + maxvalue,
                variant: 'Error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
        }
        else {
            this.additionalcostcategorylist[event.target.dataset.index].error = false;
        }
        
        this.callclaimadditionalcostcategory();
    }

    callclaimadditionalcostcategory(event) {
        const newArray = [];
        for (let i = 0; i < this.additionalcostcategorylist.length; i++) {
            if (this.additionalcostcategorylist[i].WC_Quantity != null && this.additionalcostcategorylist[i].WC_Quantity != 'undefined') {
                newArray.push(this.additionalcostcategorylist[i]);
            }
        }
        console.log('additional newArray==>' + JSON.stringify(newArray));

        const oEvent = new CustomEvent('listofcategory',
            {
                'detail': { acc: newArray }
            }
        );
        this.dispatchEvent(oEvent);
    }

    deleterow(event) {
        console.log('Row to delete : ', event.target.name);
        const recordId = event.target.name;
        const rowId = event.currentTarget.dataset.index;
        console.log('Row to delete : ', rowId);

        if (rowId !== undefined) {
            this.additionalcostcategorylist = this.additionalcostcategorylist.filter(row => row.Id !== event.target.name);
            console.log('## this.additionalcostcategorylist=>'+JSON.stringify(this.additionalcostcategorylist));
            try{
                deleteRec({ recordId }) 
                .then(() => {
                    this.callclaimadditionalcostcategory();
                    console.log('Record deleted successfully');
                })
                .catch(error => {
                    console.error('Error deleting record:', error);
                });
            }
            catch(error){
                console.log('Error in deletion');
            }
        }
    }
}