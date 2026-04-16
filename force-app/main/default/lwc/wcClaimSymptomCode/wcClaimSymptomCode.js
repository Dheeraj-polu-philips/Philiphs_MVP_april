import { LightningElement,api ,track,wire } from 'lwc';
import getQRSymptomCodingRecords from '@salesforce/apex/WC_claimscreen_utlityClass.getQRSymptomCodingRecords';
import getQRSymptomCodingWithMAGC from '@salesforce/apex/WC_claimscreen_utlityClass.getQRSymptomCodingWithMAGC';
import editSymptomCoding from '@salesforce/apex/WC_claimscreen_utlityClass.editSymptomCoding';
import CLAIM_OBJECT from '@salesforce/schema/WC_Claim__c';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';

export default class WcClaimSymptomCode extends LightningElement {
    label={
        Symptom1:'',
        Symptom2:'',
        Symptom3:'',
    }
    @wire(getObjectInfo, { objectApiName: CLAIM_OBJECT })
    claimInfo({ data, error }) {
        if (data){
            this.label = {
                Symptom1:data.fields.WC_Symptom_Code_1__c.label,
                Symptom2:data.fields.WC_Symptom_Code_2__c.label,
                Symptom3:data.fields.WC_Symptom_Code_3__c.label,
                
            };
          //  console.log(' consumer label==> ', JSON.stringify(this.label));
        }
    }

    @api modelNumber;
    @api modelName;
    @api editClaim;
    @api symptomlabel;
    @api showSympCodes;
    @track qRSymptomCodingRecords;
    @track filteredCode2Records;
    @track filteredCode3Records;
    @track filteredQRSymptomCodingRecord;
    @track isRenderCode2 = true;
    @track isRenderCode3 = true;
    @track isCode1Req = true;
    @track isCode2Req = false;
    @track isCode3Req = false;
    @track code1List = [];
    @track code2List = [];
    @track code3List = [];
    @track selectedCode1;
    @track selectedCode2;
    @track selectedCode3;
    @track isLoading;
    RequiredsymtomCoding = false;
    symptom ={
        qrsymptomId : null,
        symptomCoding1 : null,
        symptomCoding2 : null,
        symptomCoding3 : null,
    };

    @api
    checkValidity() {
        // Select all lightning-input elements in the child component
        const allComboboxes = this.template.querySelectorAll('lightning-combobox');
        let isValid = true;
        

        allComboboxes.forEach(input => {
            if (input.required && !input.reportValidity()) {
                isValid = false;
            }
        });
       
        return isValid;
    }
    

    connectedCallback() {
        console.log("this.editClaim");
       // console.log("this.editClaim" + JSON.stringify(this.editClaim));
        if (this.editClaim != null) {
            this.modelNumber = this.editClaim.WC_Product_Model__c;
            this.modelName = this.editClaim.WC_Product_Model__r.Name;
            
            console.log('this.modelNumber===> in edit' + this.modelNumber);
            console.log('this.modelName===> in edit' + this.modelName);
            console.log('this.editClaim.WC_Q_R_Symptom_Coding_Id__c' + this.editClaim.WC_Q_R_Symptom_Coding_Id__c);
            if (this.editClaim.WC_Q_R_Symptom_Coding_Id__c != null &&
                this.editClaim.WC_Q_R_Symptom_Coding_Id__c != undefined &&
                this.editClaim.WC_Q_R_Symptom_Coding_Id__c != '') {
                this.RequiredsymtomCoding = true;
                this.isCode1Req = true;
                this.isCode2Req = true;
                this.isCode3Req = true;
                this.nosymcode = false;
                editSymptomCoding({
                    qRid: this.editClaim.WC_Q_R_Symptom_Coding_Id__c
                }).then((result) => {
                    console.log("result in QRId" + JSON.stringify(result));
                    console.log('this.editClaim.WC_Q_R_Symptom_Coding_Id__c' + this.editClaim.WC_Q_R_Symptom_Coding_Id__c);
                    console.log('result.Main_Article_Group_Code__c' + result.Main_Article_Group_Code__c);

                    getQRSymptomCodingWithMAGC({ magc: result.Main_Article_Group_Code__c })
                        .then((data) => {
                            if (data != null && data != '' && data != undefined) {
                                this.qRSymptomCodingRecords = data;

                                this.RequiredsymtomCoding = true;
                                this.isCode1Req = true;
                                this.isCode2Req = true;
                                this.isCode3Req = true;
                                this.nosymcode = false;

                                let uniqueCodes = new Set();

                                data.forEach(record => {
                                    uniqueCodes.add(record.Code_1__c);
                                });
                                this.code1List = Array.from(uniqueCodes)
                                    .map(code => {
                                        return { label: code, value: code };
                                    })
                                    .sort((a, b) => {
                                        if (a.label < b.label) { return -1; }
                                        if (a.label > b.label) { return 1; }
                                        return 0;
                                    });
                                this.filteredCode2Records = this.qRSymptomCodingRecords.filter(record => record.Code_1__c === result.Code_1__c);
                                let uniqueCodes2 = new Set();

                                this.filteredCode2Records.forEach(record => {
                                    uniqueCodes2.add(record.Code_2__c);
                                });
                                this.code2List = Array.from(uniqueCodes2)
                                    .map(code => {
                                        return { label: code, value: code };
                                    })
                                    .sort((a, b) => {
                                        if (a.label < b.label) { return -1; }
                                        if (a.label > b.label) { return 1; }
                                        return 0;
                                    });
                                this.filteredCode3Records = this.filteredCode2Records.filter(record => record.Code_2__c === result.Code_2__c);
                                let uniqueCodes3 = new Set();

                                this.filteredCode3Records.forEach(record => {
                                    uniqueCodes3.add(record.Code_3__c);
                                });

                                this.code3List = Array.from(uniqueCodes3)
                                    .map(code => {
                                        return { label: code, value: code };
                                    })
                                    .sort((a, b) => {
                                        if (a.label < b.label) { return -1; }
                                        if (a.label > b.label) { return 1; }
                                        return 0;
                                    });


                            }

                            this.selectedCode1 = result.Code_1__c;
                            this.selectedCode2 = result.Code_2__c;
                            this.selectedCode3 = result.Code_3__c;
                            this.nosymcode = false;
                            this.isRenderCode2 = false;
                            this.isRenderCode3 = false;
                        })
                })
            }
        }

        console.log('&&Claimtype : ', this.claimType);
        console.log('&&fetchSelectedValues : ', this.fetchSelectedValues);
    }

    

    @wire(getQRSymptomCodingRecords, { masterProduct: '$modelNumber' })
    wiredCode1({ error, data }) {
        console.log('Start Model Number : ', this.modelNumber);
        //console.log('this.editClaim inconsumer', JSON.stringify(this.editClaim));

        console.log('this.modelNumber===> new' + this.modelNumber);
        // if (this.editClaim == null) {
        console.log('Model Number : ', this.modelNumber);
        // if(!data){
        //     this.RequiredsymtomCoding = false;
        //     this.symptom.qrsymptomId = null;
        //     this.symptom.symptomCoding1 = null;
        //     this.symptom.symptomCoding2 = null;
        //     this.symptom.symptomCoding3 = null;
        //     console.log('this.editClaim inconsumer if no data==>', JSON.stringify(this.symptom));
        //     this.callConsumer();
        // }
        if (this.modelNumber) {
            // Check if modelNumber is not null
            if (data) {
                console.log('symptom coding : ', JSON.stringify(data));
                if (data != null && data != '' && data != undefined) {
                    this.qRSymptomCodingRecords = data;
                    console.log('## this.qRSymptomCodingRecords==>' + this.qRSymptomCodingRecords);
                    this.RequiredsymtomCoding = true;
                    this.isCode1Req = true;
                    this.isCode2Req = true;
                    this.isCode3Req = true;
                    this.nosymcode = false;

                    let uniqueCodes = new Set();

                    this.qRSymptomCodingRecords.forEach(record => {
                        uniqueCodes.add(record.Code_1__c);
                    });

                    this.code1List = Array.from(uniqueCodes)
                        .map(code => {
                            return { label: code, value: code };
                        })
                        .sort((a, b) => {
                            if (a.label < b.label) { return -1; }
                            if (a.label > b.label) { return 1; }
                            return 0;
                        });


                }else{
                    this.RequiredsymtomCoding = false;
                    this.symptom.qrsymptomId = null;
                    this.symptom.symptomCoding1 = null;
                    this.symptom.symptomCoding2 = null;
                    this.symptom.symptomCoding3 = null;
                    this.isCode1Req = false;
                    this.isCode2Req = false;
                    this.isCode3Req = false;
                    this.nosymcode = true;
                  //  console.log('this.editClaim inconsumer if no data==>', JSON.stringify(this.symptom));
                    this.callConsumer();
                }

            } else if (error) {
                this.RequiredsymtomCoding = false;
                this.isCode1Req = false;
                this.isCode2Req = false;
                this.isCode3Req = false;
                this.nosymcode = true;
                this.symptom.qrsymptomId = null;
                this.symptom.symptomCoding1 = null;
                this.symptom.symptomCoding2 = null;
                this.symptom.symptomCoding3 = null;
                this.callConsumer();
                console.error('Error fetching code1: ', error);
            }

        } else {

            this.qRSymptomCodingRecords = [];
            this.code1List = [];
            this.RequiredsymtomCoding = false;
            this.isCode1Req = false;
            this.isCode2Req = false;
            this.isCode3Req = false;
            this.symptom.qrsymptomId = null;
            this.symptom.symptomCoding1 = null;
            this.symptom.symptomCoding2 = null;
            this.symptom.symptomCoding3 = null;
            this.callConsumer();
            this.nosymcode = true;
        }

        this.code2List = [];
        this.code3List = [];
        this.isRenderCode2 = true;
        this.isRenderCode3 = true;
        this.selectedCode1 = '';
        this.selectedCode2 = '';
        this.selectedCode3 = '';
        // this.symptom.symptomCoding1 = null;
        // this.symptom.symptomCoding2 = null;
        // this.symptom.symptomCoding3 = null;
        // }
        setTimeout(() => {
            // action2.loadspinner(false);
            //this.callspinner(false);
            this.isLoading = false;
        }, 500);
    }

    renderCode2(event) {
        this.selectedCode1 = event.detail.value;
        this.selectedCode2 = '';
        this.selectedCode3 = '';
        this.isRenderCode2 = this.selectedCode1 === '' || this.selectedCode1 === null ? true : false;
        this.isCode2Req = !this.isRenderCode2;
        this.isRenderCode3 = this.selectedCode2 === '' || this.selectedCode2 === null ? true : false;;
        this.filteredCode2Records = this.qRSymptomCodingRecords.filter(record => record.Code_1__c == this.selectedCode1);
        this.filteredCode3Records = [];
        let uniqueCodes = new Set();

        console.log('this.filteredCode2Records==>' + JSON.stringify(this.filteredCode2Records));
        this.filteredCode2Records.forEach(record => {
            uniqueCodes.add(record.Code_2__c);
        });
        this.code2List = Array.from(uniqueCodes).map(code => {
            return { label: code, value: code };
        });
        this.code2List = Array.from(uniqueCodes)
            .map(code => {
                return { label: code, value: code };
            })
            .sort((a, b) => {
                if (a.label < b.label) { return -1; }
                if (a.label > b.label) { return 1; }
                return 0;
            });
    }

    renderCode3(event) {
        this.selectedCode2 = event.detail.value;
        this.selectedCode3 = '';
        this.isRenderCode3 = this.selectedCode2 == '' || this.selectedCode2 == null ? true : false;
        this.isCode3Req = !this.isRenderCode3;
        this.filteredCode3Records = this.filteredCode2Records.filter(record => record.Code_2__c == this.selectedCode2);
        let uniqueCodes = new Set();
        console.log('this.filteredCode3Records==>' + JSON.stringify(this.filteredCode3Records));

        this.filteredCode3Records.forEach(record => {
            uniqueCodes.add(record.Code_3__c);
        });

        this.code3List = Array.from(uniqueCodes)
            .map(code => {
                return { label: code, value: code };
            })
            .sort((a, b) => {
                if (a.label < b.label) { return -1; }
                if (a.label > b.label) { return 1; }
                return 0;
            });
    }

    renderQRSymptomCoding(event) {
        this.selectedCode3 = event.detail.value;
        this.filteredQRSymptomCodingRecord = this.filteredCode3Records.filter(record => record.Code_3__c === this.selectedCode3)[0];
        console.log('filteredQRSymptomCodingRecord===> ' + this.filteredQRSymptomCodingRecord);
        this.symptom.qrsymptomId = this.filteredQRSymptomCodingRecord.Id;
        this.symptom.symptomCoding1 = this.filteredQRSymptomCodingRecord.Code_1__c;
        this.symptom.symptomCoding2 = this.filteredQRSymptomCodingRecord.Code_2__c;
        this.symptom.symptomCoding3 = this.filteredQRSymptomCodingRecord.Code_3__c;
        this.callConsumer();
    }

    callConsumer() {
        console.log('this.symptom final===> ' + JSON.stringify(this.symptom));
        const oEvent = new CustomEvent('symptom',
            {
                'detail': { con: this.symptom }
            }
        );
        this.dispatchEvent(oEvent);
    }

    callspinner(spn) {
        const oEvent = new CustomEvent('loading',
            {
                'detail': { value: spn }
            }
        );
        this.dispatchEvent(oEvent);
    }
}