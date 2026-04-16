import { LightningElement, api, wire, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

/*import ACCOUNT_OBJECT from '@salesforce/schema/Account';
import ACCOUNT_PHONE_FIELD from '@salesforce/schema/Account.Phone';
import ACCOUNT_Name_FIELD from '@salesforce/schema/Account.Name';
import ACCOUNT_Email_FIELD from '@salesforce/schema/Account.WC_Email__c';
import ACCOUNT_HOME_ADDRESS_FIELD from '@salesforce/schema/Account.WC_Home_Address__c';
import ConsumerRefund_FIELD from '@salesforce/schema/Claim.WC_Consumer_Refund__c';
import ConsumerRefundAmount_FIELD from '@salesforce/schema/Claim.WC_Consumer_Refund_Amount__c';

import ClaimedProductPickup_FIELD from '@salesforce/schema/Claim.WC_Claimed_Product_Pickup__c';
import ConsumerComplaint_FIELD from '@salesforce/schema/Claim.Summary';
import ExchangeProductToConsumer_FIELD from '@salesforce/schema/Claim.WC_Exchange_Product_to_consumer__c';*/
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import getQRSymptomCodingRecords from '@salesforce/apex/WC_claimscreen_utlityClass.getQRSymptomCodingRecords';
import getQRSymptomCodingWithMAGC from '@salesforce/apex/WC_claimscreen_utlityClass.getQRSymptomCodingWithMAGC';
import editSymptomCoding from '@salesforce/apex/WC_claimscreen_utlityClass.editSymptomCoding';
import fetchJanrainConsumerData from '@salesforce/apex/WC_claimscreen_utlityClass.fetchJanrainConsumerData';
// import makeHttpCallout from '@salesforce/apex/WC_claimscreen_utlityClass.makeHttpCallout';
import CLAIM_OBJECT from '@salesforce/schema/WC_Claim__c';
// import msterproductDetails from '@salesforce/apex/WC_claimscreen_utlityClass.msterproductDetails';


export default class wcClaimConsumer extends LightningElement {

    @track productId = 'a2jKK000000KyjBYAS';// remove --> Added by Thanusha
    @api modelNumber;
    @api modelName;
    @api fetchSelectedValues;
    @api claimType;
    @api editClaim;
    @api showSympCodes;
    @api isCommunityUser;
    @api countryOptions;
    @api consumerSection;
    @api checkwarranty;
    @api clickCheck;
    @api maxCh;
    @api productNotRegi;
    @api emailNotFound;
    @api productReq;
    @api unableExten;
    @api isRefund;
    @api isCountryMand;
    
    @track consumerdetails = {
        Name: "",
        Phone: "",
        EmailAddress: "",
        ConsumerAddress: "",
        ConsumerName: "",
        ConsumerRefundAmount: "",
        ConsumerComplaint: ""
    };
    @track consumer = {
        ConName: '',
        ConAddress: '',
        ConPhone: '',
        ConPincode: '',
        ConCountry: '',
        ConExtended: '',
        ConCity: '',
        emailadd: ''
    };
    requiredValue = true;
    consumerEmailAddress = true;
    consumerPhone = true;
    claimedProductPickup = true;
    exchangeProduct = false;
    consumerName = true;
    consumerRefund = true;
    consumerAddress = true;
    consumerRefundAmount = true;
    consumerZip = true;
    consumerCity = true;
    consumerCountry = true;
    consumerComplaint = true;
    selectedClaimedProductPickup;
    selectedExeProdToConsumer;
    selectedCountry = '';
    consentForMarketing = true;
    consentDescription = true;
    consentProductQuality = true;
    consentDescriptionProduct = true;
    consentService = true;
    consentDescriptionService = true;
    @track isShowMarketModal = false;
    @track isShowProductQualityModal = false;
    @track isShowConsentServiceModal = false;
    consentRequire = false;
    CheckWarrantyButton = true;
    @api hasExtendedWarranty;
    extendedWarrantyValue;
    isWarranty = true;
    consumerEmail;
    ExchangeProductValue;
    IdentificationTExt;
    reqSympCoding = true;
    RequiredsymtomCoding;
    nosymcode = true;
    summarydetails;
    consumerProductList = [];

    yinRainAPICallout;
    calloutcheck;
    emailfetch = '';

    objectInfo;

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
    consumer = {};
    // Added by Thanusha
    

    label={
        Name:'',
        PhoneNumber:'',
        City:'',
        Country:'',
        Address :'',
        ZipCode:'',
        ExtendedWarrantyCode:'',
        EmailAddress:'',
        ConsumerComplaint:'',
        HasExtendedWarranty:''
    }
    @wire(getObjectInfo, { objectApiName: CLAIM_OBJECT })
    claimInfo({ data, error }) {
        if (data){
            this.label = {
                Name:data.fields.WC_Consumer_Name__c.label,
                PhoneNumber:data.fields.WC_Consumer_Phone_Number__c.label,
                City:data.fields.WC_Consumer_City__c.label,
                Country:data.fields.WC_Consumer_Country__c.label,
                Address :data.fields.WC_Consumer_Address__c.label,
                ZipCode:data.fields.WC_Consumer_Zip_Code__c.label,
                ExtendedWarrantyCode:data.fields.WC_Extended_Warranty_Identification__c.label,
                EmailAddress:data.fields.WC_Consumer_EmailAddr__c.label,
                ConsumerComplaint:data.fields.WC_Description__c.label,
                HasExtendedWarranty:data.fields.WC_Has_Extended_Warranty__c.label
                
            };
        }
    }

    @api
    checkValidity() {
        // Select all lightning-input elements in the child component
        const allInputs = this.template.querySelectorAll('lightning-input');
        const allTextArea = this.template.querySelectorAll('lightning-textarea');
        const allComboboxes = this.template.querySelectorAll('lightning-combobox');

        let isValid = true;

        // Loop through the inputs and check validity
        allInputs.forEach(input => {
            if (input.required && !input.reportValidity()) {
                isValid = false;
            }
        });
        allTextArea.forEach(input => {
            if (input.required && !input.reportValidity()) {
                isValid = false;
            }
        });
        allComboboxes.forEach(input => {
            if (input.required && !input.reportValidity()) {
                isValid = false;
            }
        });
    

        return isValid;
    }
    @api updatecss(typeofcl) {
        if (typeofcl) {
            const myDiv = this.template.querySelector('.slds-card');
            myDiv.classList.remove('addwidth');
        }
        else {
            const myDiv = this.template.querySelector('.slds-card');
            myDiv.classList.add('addwidth');
        }
    }

    connectedCallback() {
        console.log("this.editClaim in consumer==> " + JSON.stringify(this.editClaim));
        if (this.editClaim != null) {
            this.summarydetails = this.editClaim.WC_Description__c;
            this.modelNumber = this.editClaim.WC_Product_Model__c;
            this.modelName = this.editClaim.WC_Product_Model__r.Name;
            this.consumer.ConName = this.editClaim.WC_Consumer_Name__c;
            this.consumer.ConAddress = this.editClaim.WC_Consumer_Address__c;
            this.consumer.ConPhone = this.editClaim.WC_Consumer_Phone_Number__c
            this.consumer.ConPincode = this.editClaim.WC_Consumer_Zip_Code__c;
            this.consumer.ConCountry = this.editClaim.WC_Consumer_Country__c
            this.consumer.ConCity = this.editClaim.WC_Consumer_City__c;
            this.consumer.emailadd = this.editClaim.WC_Consumer_EmailAddr__c;
            this.consumer.ConExtended = this.editClaim.WC_Extended_Warranty_Identification__c;
            
            if (this.editClaim.WC_Has_Extended_Warranty__c) {
                this.hasExtendedWarranty = true;
                this.extendedWarrantyValue = 'Yes';
            }
            if (this.editClaim.wc_With_Return__c == true) {
                const myDiv = this.template.querySelector('.slds-card');
                //myDiv.classList.add('addwidth');
            }
            else {
                const myDiv = this.template.querySelector('.slds-card');
                //myDiv.classList.remove('addwidth');
            }
           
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

    }
    

    @api
    updatewarranty() {
        if (this.extendedWarrantyValue != null || this.extendedWarrantyValue != undefined) {
            this.hasExtendedWarranty = false;
            this.extendedWarrantyValue = '';
            this.ExchangeProductValue = '';
            this.consumer.extendedWarranty = null;
            this.consumer.warrantyEndDate = null;
        }

    }

    @wire(getQRSymptomCodingRecords, { masterProduct: '$modelNumber' })
    wiredCode1({ error, data }) {
        

        if (this.modelNumber) {
            // Check if modelNumber is not null
            if (data) {
                console.log('symptom coding : ', JSON.stringify(data));
                if (data != null && data != '' && data != undefined) {
                    this.qRSymptomCodingRecords = data;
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


                }

            } else if (error) {
                this.RequiredsymtomCoding = false;
                this.isCode1Req = false;
                this.isCode2Req = false;
                this.isCode3Req = false;
                this.nosymcode = true;
                console.error('Error fetching code1: ', error);
            }

        } else {

            this.qRSymptomCodingRecords = [];
            this.code1List = [];
            this.RequiredsymtomCoding = false;
            this.isCode1Req = false;
            this.isCode2Req = false;
            this.isCode3Req = false;
            this.nosymcode = true;
        }

        this.code2List = [];
        this.code3List = [];
        this.isRenderCode2 = true;
        this.isRenderCode3 = true;
        this.selectedCode1 = '';
        this.selectedCode2 = '';
        this.selectedCode3 = '';
        // }
        setTimeout(() => {
            // action2.loadspinner(false);
            //this.callspinner(false);
            this.isLoading = false;
        }, 500);
    }

    handleConsumerComplaint(event) {
        this.consumer.summarydetails = event.target.value;
        this.callConsumer();
    }
    handleButtomClick(event){
        // if(this.consumer.ConExtended.length > 0){
        //     this.CheckContract();
        // }else{
            this.CheckEmail(event);
        // }
    }
    CheckEmail(event) {

        if (this.modelNumber == null) {
            const evt = new ShowToastEvent({
                title: 'Error!',
                message: this.productReq,
                variant: 'Error',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
            return;
        }
        const action2 = this.template.querySelector('c-wc-claim-action-2');
        //action2.loadspinner(true);
        this.isLoading = true;
        //this.callspinner(true);
        if (this.emailfetch == null) {
            this.emailfetch = this.consumer.emailadd;
            //this.yinRainAPICallout = true;
            this.isLoading = false;
            //action2.loadspinner(false);
            //this.callspinner(false);
            this.consumer.yinRainAPICallout = this.yinRainAPICallout;
        }
        else {
            if (this.emailfetch != this.consumer.emailadd) {
                this.emailfetch = this.consumer.emailadd;
                this.yinRainAPICallout = true;
                //action2.loadspinner(false);
                //this.callspinner(false);
                this.isLoading = false;
                this.consumer.yinRainAPICallout = this.yinRainAPICallout;
            } else {
                this.yinRainAPICallout = false;
                //action2.loadspinner(false);
                this.isLoading = false;
                //this.callspinner(false);
                this.consumer.yinRainAPICallout = this.yinRainAPICallout;
            }
        }

        // if(this.yinRainAPICallout){
        this.isLoading = true;
        this.calloutcheck = true;
        fetchJanrainConsumerData({
            email: this.consumer.emailadd,
            productName: this.modelName
        })
            .then(result => {
                this.isLoading = false;
                var resultparser = JSON.parse(result);

                if (resultparser.statusCode == 'NA') {
                    // this.consumer.extendedWarranty = '';
                    // this.consumer.warrantyEndDate = '';
                    const evt = new ShowToastEvent({
                        title: 'Error!',
                        message: this.emailNotFound,
                        variant: 'Error',
                        mode: 'dismissable'
                    });
                    this.dispatchEvent(evt);
                }
                else if (resultparser.statusCode == 'NP') {
                    // this.consumer.extendedWarranty = '';
                    // this.consumer.warrantyEndDate = '';
                    const evt = new ShowToastEvent({
                        title: 'Error!',
                        message: this.productNotRegi,
                        variant: 'Error',
                        mode: 'dismissable'
                    });
                    this.dispatchEvent(evt);
                }
                else if (resultparser.statusCode == 'YES') {
                    this.consumer.extendedWarranty = resultparser.extendedWarranty;
                    this.hasExtendedWarranty = true;
                    this.extendedWarrantyValue = 'Yes';
                    this.consumer.warrantyEndDate = resultparser.warrantyEndDate;
                    this.callConsumer();
                }
               
                this.callspinner(false);
                this.consumer.janrainCalloutresponse = true;
                this.callConsumer();
            })
            .catch(error => {
                this.consumer.janrainCalloutresponse = false;
                this.consumer.ErrorMsg = 'JANRAIN Callout Error  ', +error.message;
                const evt = new ShowToastEvent({
                    title: 'Error!',
                    message: this.unableExten,
                    variant: 'Error',
                    mode: 'dismissable'
                });
                this.dispatchEvent(evt);
                this.callConsumer();
            });
     

    }
    

    handleEmailChange(event) {
        this.consumer.emailadd = event.target.value;
        this.hasExtendedWarranty = false;
        this.consumer.extendedWarranty = null;
        this.consumer.warrantyEndDate = null;
        if ((this.consumer.janrainCalloutresponse == true || this.consumer.janrainCalloutresponse == false)
            && event.target.value != null) {
            this.consumer.janrainCalloutresponse = null;
        }

        if (this.consumer.emailadd != this.emailfetch || this.consumer.emailadd == null) {
            this.calloutcheck = false;
        }
        this.callConsumer();
        // const emailRegex = /^[^\s@]+@[^\s@]+\.$/; // need to check with Vinod
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/; // added by Thanusha Malave
        const email = event.target.value;
        const isValidEmail = emailRegex.test(email);

        this.isWarranty = isValidEmail ? false : true;
        if (event.target.value != '') {
            this.consentRequire = true;
        }
        else {
            this.consentRequire = false;
        }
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
        this.consumer.qrsymptomId = this.filteredQRSymptomCodingRecord.Id;
        this.consumer.symptomCoding1 = this.filteredQRSymptomCodingRecord.Code_1__c;
        this.consumer.symptomCoding2 = this.filteredQRSymptomCodingRecord.Code_2__c;
        this.consumer.symptomCoding3 = this.filteredQRSymptomCodingRecord.Code_3__c;
        this.callConsumer();
    }

    exeProdToConsumerOptions = [
        { label: 'Yes', value: 'Yes' },
        { label: 'No', value: 'No' }

    ];

    handleChange(event) {
        const field = event.target.dataset.field;
    }
    handleFieldChange(event){
        const fieldName = event.target.name;
        const fieldValue = event.target.value;

        this.consumer = {
            ...this.consumer, 
            [fieldName]: fieldValue 
        };
      
        this.callConsumer();
    }

    handlefocus(event) {
        const myDiv = this.template.querySelector('.slds-docked-composer__body_form');
        myDiv.classList.add('incheight');
    }

    handleBlur(event) {
        const myDiv = this.template.querySelector('.slds-docked-composer__body_form');
        myDiv.classList.remove('incheight');
    }

    handlefocus2(event) {
        const myDiv = this.template.querySelector('.slds-docked-composer__body_form');
        myDiv.classList.add('incheight2');
    }

    handleBlur2(event) {
        const myDiv = this.template.querySelector('.slds-docked-composer__body_form');
        myDiv.classList.remove('incheight2');
    }

    handlefocus3(event) {
        const myDiv = this.template.querySelector('.slds-docked-composer__body_form');
        myDiv.classList.add('incheight3');
    }

    handleBlur3(event) {
        const myDiv = this.template.querySelector('.slds-docked-composer__body_form');
        myDiv.classList.remove('incheight3');
    }

    callConsumer() {
        console.log('this.consumer final===> ' + JSON.stringify(this.consumer));
        const oEvent = new CustomEvent('consumer',
            {
                'detail': { con: this.consumer }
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