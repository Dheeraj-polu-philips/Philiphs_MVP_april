import { LightningElement, api, track,wire } from 'lwc';
// import privacystaticText from '@salesforce/label/c.WC_Privacy_URL';
// import Type_of_Claim from '@salesforce/label/c.Type_of_Claim';
import Consent_for_Product_Quality from '@salesforce/label/c.Consent_for_Product_Quality_Safety_Issue';
import Consent_description_for_Product_Quality from '@salesforce/label/c.Consent_description_for_Product_Quality';
import Privacy_notice from '@salesforce/label/c.Privacy_notice_Philips';
import Physical_Exchange_with_return from '@salesforce/label/c.Physical_Exchange_with_return';
import Physical_Exchange_without_return from '@salesforce/label/c.Physical_Exchange_without_return';
import Credit_Exchange_with_return from '@salesforce/label/c.Credit_Exchange_with_return';
import Credit_Exchange_without_return from '@salesforce/label/c.Credit_Exchange_without_return';
import Voucher_Request from '@salesforce/label/c.Voucher_Request';
import Collection_Point from '@salesforce/label/c.Collection_Point';
import Repair_request from '@salesforce/label/c.Repair_request';
import Transport from '@salesforce/label/c.Transport';
import Refund from '@salesforce/label/c.Refund';
import CLAIM_OBJECT from '@salesforce/schema/WC_Claim__c';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';

export default class wcClaimClaimIdentification extends LightningElement {
    label = {
        Your_Reference:'',
        Batch_Identification: '',
        ClaimIdentification: '',
        Type_of_Claim: '',
        Consent_for_Product_Quality: '',
        Consent_description_for_Product_Quality: '',
        Privacy_notice: ''
    }
    @wire(getObjectInfo, { objectApiName: CLAIM_OBJECT })
    claimInfo({ data, error }) {
        if (data){
            this.label = {
                Batch_Identification: data.fields.WC_Batch_Identification__c.label,
                ClaimIdentification: data.fields.WC_Claim_Id__c.label,
                ClaimNumber: data.fields.Name.label,
                Your_Reference: data.fields.WC_Your_Reference__c.label,
                Type_of_Claim: data.fields.WC_ClaimType__c.label,
                Consent_for_Product_Quality: Consent_for_Product_Quality,
                Consent_description_for_Product_Quality: Consent_description_for_Product_Quality,
                Privacy_notice: Privacy_notice
                
            };
        }
    }
    @api fetchSelectedValues;
    @api claimId;
    @api editClaim;
    @api actinfo;
    @api selectedOption;
    @api isCommunityUser;
    @api claimantIde;
    @track yourRefMandatory;
    fetchSelectedValue;
    productqualitystatictext;
    claimIdentification = false;
    batchIdentification = true;
    systemClaimIdentification = true;
    yourReference = true;
    claimOrigin = true;
    status = true;
    kindOfClaim = true;
    customerMaterialNumber = true;
    consentForMarketing = true;
    consentDescription = true;
    consentProductQuality = true;
    consentDescriptionProduct = true;
    consentService = false;
    consentDescriptionService = true;

    batchIdentificationValue = '';
    claimIdentificationValue = '';
    yourReferenceValue = '';
    claimOriginValue = '';
    customerMaterialNumberValue = '';

    cifield = false;

    claimIdentification = {};

    get options() {
        return this.fetchSelectedValues;
    }

    @api
    checkValidity() {
        // Select all lightning-input elements in the child component
        const allInputs = this.template.querySelectorAll('lightning-input');
        let isValid = true;

        // Loop through the inputs and check validity
        allInputs.forEach(input => {
            if (input.required && !input.reportValidity()) {
                isValid = false;
            }
        });

        return isValid;
    }


    connectedCallback() {
        this.productqualitystatictext = "In view of Medical Device regulation Philips will be using information relating to this claimed product for product quality and/or safety";
        this.privacystaticText = "https://www.usa.philips.com/a-w/privacy-notice";
       
        this.fetchSelectedValue = this.selectedOption;
        this.yourRefMandatory = !this.isCommunityUser;
        if (this.editClaim != null) {
            this.cifield = true;
            this.claimnumber = this.editClaim.Name;
            this.yourReferenceValue = this.editClaim.WC_Your_Reference__c;
            this.claimIdentificationValue = this.editClaim.WC_Claim_Id__c;
            this.batchIdentificationValue = this.editClaim.WC_Batch_Identification__c;
            this.claimIdentification.Withreturn = this.editClaim.wc_With_Return__c;
            // this.claimIdentification.typeofClaim = 'Physical Exchange';
            this.claimIdentification.typeofClaimCode = this.editClaim.WC_ClaimType__c;
            if (this.editClaim.wc_With_Return__c == true) {
                if (this.editClaim.WC_ClaimType__c == 'E') {
                    this.fetchSelectedValue = Physical_Exchange_with_return;
                }
                else {
                    this.fetchSelectedValue = Credit_Exchange_with_return;
                }
            }
            else {
                if (this.editClaim.WC_ClaimType__c == 'E') {
                    this.fetchSelectedValue = Physical_Exchange_without_return;
                }
                else if(this.editClaim.WC_ClaimType__c == '1'){
                    this.fetchSelectedValue = Credit_Exchange_without_return;
                }
                else if (this.editClaim.WC_ClaimType__c == 'R') {
                    this.fetchSelectedValue = Repair_request;
                }
                else if(this.editClaim.WC_ClaimType__c == '1'){
                    this.fetchSelectedValue = Credit_Exchange_without_return;
                }
                else if(this.editClaim.WC_ClaimType__c == 'A'){
                    this.fetchSelectedValue = Voucher_Request;
                }
                else if(this.editClaim.WC_ClaimType__c == 'F'){
                    this.fetchSelectedValue = Refund;
                }
                else if(this.editClaim.WC_ClaimType__c == 'T'){
                    this.fetchSelectedValue = Transport;
                }
                else if(this.editClaim.WC_ClaimType__c == 'C'){
                    this.fetchSelectedValue = Collection_Point;
                }
            }
        }
        else {
            if (this.selectedOption == Physical_Exchange_with_return) {
                this.claimIdentification.typeofClaim = 'Physical Exchange';
                this.claimIdentification.typeofClaimCode = 'E';
                this.claimIdentification.Withreturn = true;
            }
            else if (this.selectedOption == Physical_Exchange_without_return) {
                this.claimIdentification.typeofClaim = 'Physical Exchange';
                this.claimIdentification.typeofClaimCode = 'E';
                this.claimIdentification.Withreturn = false;
            }
            else if (this.selectedOption == Credit_Exchange_with_return) {
                this.claimIdentification.typeofClaim = 'Credit Exchange';
                this.claimIdentification.typeofClaimCode = '1';
                this.claimIdentification.Withreturn = true;
            }
            else if (this.selectedOption == Credit_Exchange_without_return) {
                this.claimIdentification.typeofClaim = 'Credit Exchange';
                this.claimIdentification.typeofClaimCode = '1';
                this.claimIdentification.Withreturn = false;
            }
            else if (this.selectedOption == Repair_request) {
                this.claimIdentification.typeofClaim = Repair_request;
                this.claimIdentification.typeofClaimCode = 'R';
                this.claimIdentification.Withreturn = false;
            }
            else if (this.selectedOption == Refund) {
                this.claimIdentification.typeofClaim = Refund;
                this.claimIdentification.typeofClaimCode = 'F';
                this.claimIdentification.Withreturn = false;
            }
            else if (this.selectedOption == Transport) {
                this.claimIdentification.typeofClaim = Transport;
                this.claimIdentification.typeofClaimCode = 'T';
                this.claimIdentification.Withreturn = false;
            }
            else if (this.selectedOption == Collection_Point) {
                this.claimIdentification.typeofClaim = Collection_Point;
                this.claimIdentification.typeofClaimCode = 'C';
                this.claimIdentification.Withreturn = false;
            }
            else if (this.selectedOption == Voucher_Request) {
                this.claimIdentification.typeofClaim = Voucher_Request;
                this.claimIdentification.typeofClaimCode = 'A';
                this.claimIdentification.Withreturn = false;
            }
            
        }
        this.callcustomEvent();
    }


    handleYourReference(event) {
        this.claimIdentification.reference = event.target.value;
        this.callcustomEvent();
    }
    handleFieldChange(event){
        const fieldName = event.target.name;
        const fieldValue = event.target.value;

        this.claimIdentification = {
            ...this.claimIdentification, 
            [fieldName]: fieldValue 
        };
        this.callcustomEvent();
    }

    handleClaimtype(event) {
        if (event.detail.value == Physical_Exchange_with_return) {
            this.claimIdentification.typeofClaim = 'Physical Exchange';
            this.claimIdentification.typeofClaimCode = 'E';
            this.claimIdentification.Withreturn = true;
        }
        else if (event.detail.value == Physical_Exchange_without_return) {
            this.claimIdentification.typeofClaim = 'Physical Exchange';
            this.claimIdentification.typeofClaimCode = 'E';
            this.claimIdentification.Withreturn = false;
        }
        else if (event.detail.value == Credit_Exchange_with_return) {
            this.claimIdentification.typeofClaim = 'Credit Exchange';
            this.claimIdentification.typeofClaimCode = '1';
            this.claimIdentification.Withreturn = true;
        }
        else if (event.detail.value == Credit_Exchange_without_return) {
            this.claimIdentification.typeofClaim = 'Credit Exchange';
            this.claimIdentification.typeofClaimCode = '1';
            this.claimIdentification.Withreturn = false;
        }
        else if (event.detail.value == Repair_request) {
            this.claimIdentification.typeofClaim = Repair_request;
            this.claimIdentification.typeofClaimCode = 'R';
            this.claimIdentification.Withreturn = false;
        }
        else if (event.detail.value == Refund) {
            this.claimIdentification.typeofClaim = Refund;
            this.claimIdentification.typeofClaimCode = 'F';
            this.claimIdentification.Withreturn = false;
        }
        else if (event.detail.value == Transport) {
            this.claimIdentification.typeofClaim = Transport;
            this.claimIdentification.typeofClaimCode = 'T';
            this.claimIdentification.Withreturn = false;
        }
        else if (event.detail.value == Collection_Point) {
            this.claimIdentification.typeofClaim = Collection_Point;
            this.claimIdentification.typeofClaimCode = 'C';
            this.claimIdentification.Withreturn = false;
        }
        else if (event.detail.value == Voucher_Request) {
            this.claimIdentification.typeofClaim = Voucher_Request;
            this.claimIdentification.typeofClaimCode = 'A';
            this.claimIdentification.Withreturn = false;
        }
        this.claimIdentification.selectedClaimType = this.fetchSelectedValue;
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.remove('claimTypeOpt');
        this.callcustomEvent();
    }
    
    handleClaimTypeClick(event) {
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.add('claimTypeOpt');
    }
    handleClaimTypeBlur(event) {
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.remove('claimTypeOpt');
    }

    handleconsentSurvey(event) {
        this.claimIdentification.consentsurvey = event.target.checked;
        this.callcustomEvent();
    }

    callcustomEvent() {
        console.log('this.claimIdentification==> '+JSON.stringify(this.claimIdentification));
        const oEvent = new CustomEvent('claimidentification',
            {
                'detail': { ci: this.claimIdentification }
            }
        );
        this.dispatchEvent(oEvent);
    }
}