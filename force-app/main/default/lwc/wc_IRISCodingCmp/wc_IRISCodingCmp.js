import { LightningElement, wire, track, api } from 'lwc';
import getIRISCode from '@salesforce/apex/WC_CommunityUtility.getIRISCode';
// import Symptom from '@salesforce/label/c.Symptom';
// import Condition from '@salesforce/label/c.Condition';
// import Section from '@salesforce/label/c.Section';
// import Defect from '@salesforce/label/c.Defect';
// import Repair from '@salesforce/label/c.Repair';
import CLAIM_OBJECT from '@salesforce/schema/WC_Claim__c';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';

export default class Wc_IRISCodingCmp extends LightningElement {
    label = {
        Symptom: '',
        Condition: '',
        Section: '',
        Defect: '',
        Repair: ''
    };
    @wire(getObjectInfo, { objectApiName: CLAIM_OBJECT })
    claimInfo({ data, error }) {
        if (data) {
            this.label = {
                Symptom: data.fields.WC_Symptom__c.label,
                Condition: data.fields.WC_Condition__c.label,
                Section: data.fields.WC_Section__c.label,
                Defect: data.fields.WC_Defect__c.label,
                Repair: data.fields.WC_Repair__c.label

            };
            console.log('iris label==> ', JSON.stringify(this.label));
        }
    }

    @api fetchSelectedValues;
    @api shipTo;
    @api claimType;
    @api editClaim;
    @api irisCodeSection;
    // @api IRISCodes;

    @track IRISCodes = [];
    @track error;
    @track symptomListArray = [];
    @track condtionListArray = [];
    @track symptomOptions = [];
    @track conditionOptions = [];
    @track sectionCodeOptions = [];
    @track repairCodeOptions = [];
    @track defectCodeOptions = [];
    @track sectionCodeId;
    @track repairCodeId;
    @track defectCodeId;
    @track codeComments = [];
    // @track isLoading =true;

    selectedValue = {};
    conditionCodeId;
    symptompCodeId;
    isComment = false;
    isConditionComment = false;
    isRepairComment = false;
    isSectionComment = false;
    isDefectComment = false;
    symptomComments;
    condtionComments;
    repairComment;
    defectComment;
    sectionComment;

    symptomCodeValue;
    conditionCodeValue;
    sectionCodeValue;
    repairCodeValue;
    defectCodeValue;

    @api
    checkValidity() {
        const allCombos = this.template.querySelectorAll('lightning-combobox');

        let isValid = true;
        allCombos.forEach(input => {
            if (input.required && !input.reportValidity()) {
                isValid = false;
            }
        });
        return isValid;
    }
    connectedCallback() {
        console.log('this.IRISCodes in connected callback==> in iris' + JSON.stringify(this.IRISCodes));
        this.getIRISCodes();
        if (this.editClaim != null) {
            this.symptomCodeValue = this.editClaim.WC_Symptom__c;
            this.sectionCodeValue = this.editClaim.WC_Section__c;
            this.defectCodeValue = this.editClaim.WC_Defect__c;
            this.repairCodeValue = this.editClaim.WC_Repair__c;
            this.conditionCodeValue = this.editClaim.WC_Condition__c;
        }

    }
    getIRISCodes() {
        getIRISCode()
            .then(result => {
                // this.isLoading = true;
                this.IRISCodes = result;
                console.log('this.IRISCodes----' + JSON.stringify(this.IRISCodes));
                // this.IRISCodes =result;
                // console.log('this.IRISCodes----'+JSON.stringify(this.IRISCodes));
                if (this.IRISCodes != null && this.IRISCodes != undefined) {

                    // this.codeComments = this.IRISCodes.map(code => ({
                    //     label: code.WC_Code__c,
                    //     value: code.WC_Comments__c,
                    // }));

                    this.codeComments = [];
                    this.conditionOptions = [];
                    this.symptomOptions = [];
                    this.sectionCodeOptions = [];
                    this.defectCodeOptions = [];
                    this.repairCodeOptions = [];

                    this.IRISCodes.map(code => {

                        const codeComments = {
                            label: code.WC_Code__c,
                            value: code.WC_Comments__c,
                        };
                        this.codeComments.push(codeComments);

                        const option = {
                            label: `${code.WC_Code__c}-${code.WC_Code_Description__c}`,
                            value: code.WC_Code__c,
                            description: code.WC_Comments__c
                        };

                        if (code.WC_Code_Type__c === 'Condition Code') {
                            this.conditionOptions.push(option);
                        } else if (code.WC_Code_Type__c === 'Symptom Code') {
                            this.symptomOptions.push(option);
                        } else if (code.WC_Code_Type__c === 'Section Code') {
                            this.sectionCodeOptions.push(option);
                        } else if (code.WC_Code_Type__c === 'Defect Code') {
                            this.defectCodeOptions.push(option);
                        } else if (code.WC_Code_Type__c === 'Repair Code') {
                            this.repairCodeOptions.push(option);
                        }
                    });
                }
                this.error = undefined;
                console.log('called spare parts');
            })
            .catch(error => {
                this.error = error;
                this.IRISCodes = undefined;
            })
    }
    //    renderedCallback(){
    //     this.getIRISCodes();
    //    }
    // @api
    // getIRISCodes(result){
    //     // this.isLoading = true;
    //     console.log('this.isLoading==> in iris'+JSON.stringify(this.result));
    // 	// getIRISCode()
    // 	// .then(result => {
    // 		this.IRISCodes =result;
    //         // console.log('this.IRISCodes----'+JSON.stringify(this.IRISCodes));
    //         if(this.IRISCodes != null && this.IRISCodes !=undefined ){

    //             // this.codeComments = this.IRISCodes.map(code => ({
    //             //     label: code.WC_Code__c,
    //             //     value: code.WC_Comments__c,
    //             // }));

    //             this.codeComments = [];
    //             this.conditionOptions = [];
    //             this.symptomOptions = [];
    //             this.sectionCodeOptions = [];
    //             this.defectCodeOptions = [];
    //             this.repairCodeOptions = [];

    //             this.IRISCodes.map(code => {

    //                 const codeComments = {
    //                     label: code.WC_Code__c,
    //                     value: code.WC_Comments__c,
    //                 };
    //                 this.codeComments.push(codeComments);

    //                 const option = {
    //                     label: `${code.WC_Code__c}-${code.WC_Code_Description__c}`,
    //                     value: code.WC_Code__c,
    //                     description: code.WC_Comments__c
    //                 };

    //                 if (code.WC_Code_Type__c === 'Condition Code') {
    //                     this.conditionOptions.push(option);
    //                 } else if (code.WC_Code_Type__c === 'Symptom Code') {
    //                     this.symptomOptions.push(option);
    //                 } else if (code.WC_Code_Type__c === 'Section Code') {
    //                     this.sectionCodeOptions.push(option);
    //                 } else if (code.WC_Code_Type__c === 'Defect Code') {
    //                     this.defectCodeOptions.push(option);
    //                 } else if (code.WC_Code_Type__c === 'Repair Code') {
    //                     this.repairCodeOptions.push(option);
    //                 }
    //             });
    //         }
    // 		this.error = undefined;
    //         // this.isLoading = false;
    //         // this.selectedValue.IRISCodes=this.IRISCodes;
    //         // this.callIRISCode();
    //         // console.log('this.IRISCodes[i].WC_Code_Type__c---'+this.sectionCodeOptions);

    // 	// })
    // 	// .catch(error => {
    // 	// 	this.error = error;
    // 	// 	this.IRISCodes = undefined;
    // 	// })
    // } 
    getSymptompCode(event) {
        this.symptompCodeId = event.detail.value;
        this.selectedValue.symptomCode = this.symptompCodeId;
        this.callIRISCode();
        const targetObj = this.codeComments.find(obj => obj.label === this.symptompCodeId);
        this.isComment = true;
        this.symptomComments = targetObj.value;
    }
    getConditionCode(event) {
        this.conditionCodeId = event.detail.value;
        this.selectedValue.conditionCode = this.conditionCodeId;
        this.callIRISCode();
        const targetObj = this.codeComments.find(obj => obj.label === this.conditionCodeId);
        this.isConditionComment = true;
        this.condtionComments = targetObj.value;
    }

    getRepairCode(event) {
        this.repairCodeId = event.detail.value;
        this.selectedValue.repairCode = this.repairCodeId;
        this.callIRISCode();
        const targetObj = this.codeComments.find(obj => obj.label === this.repairCodeId);
        this.isRepairComment = true;
        this.repairComment = targetObj.value;
    }
    getDefectCode(event) {
        this.defectCodeId = event.detail.value;
        this.selectedValue.defectCode = this.defectCodeId;
        this.callIRISCode();
        const targetObj = this.codeComments.find(obj => obj.label === this.defectCodeId);
        this.isDefectComment = true;
        this.defectComment = targetObj.value;
    }
    getSectionCode(event) {
        this.sectionCodeId = event.detail.value;
        this.selectedValue.sectionCode = this.sectionCodeId;
        this.callIRISCode();
        const targetObj = this.codeComments.find(obj => obj.label === this.sectionCodeId);
        this.isSectionComment = true;
        this.sectionComment = targetObj.value;
    }
    callIRISCode() {
        console.log('this.selectedValue : ', JSON.stringify(this.selectedValue));
        const oEvent = new CustomEvent('getiriscode',
            {
                'detail': { code: this.selectedValue }
            }
        );
        this.dispatchEvent(oEvent);
    }


}