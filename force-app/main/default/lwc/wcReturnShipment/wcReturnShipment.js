import { LightningElement, track, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import CLAIM_OBJECT from '@salesforce/schema/WC_Claim__c';
import WC_UNIT_OF_MEASURE from '@salesforce/schema/WC_Claim__c.WC_Unit_of_measure__c';
import Drop_Off from '@salesforce/label/c.Drop_Off';
import ReturmWeightError from '@salesforce/label/c.ReturmWeightError';

export default class wcClaimSafetyIdentification extends LightningElement {
    picklistValues = [
        { label: 'Pickup', value: 'Pickup' },
        { label: 'DropOff', value: 'DropOff' }

    ];
     label={
        WC_Unit_of_measure__c:'',
        WC_Weight__c:'',
        Drop_Off:'',
        ReturmWeightError:''
    }
    @wire(getObjectInfo, { objectApiName: CLAIM_OBJECT })
    claimInfo({ data, error }) {
        if (data){
            this.label = {
                WC_Unit_of_measure__c:data.fields.WC_Unit_of_measure__c.label,
                WC_Weight__c:data.fields.WC_Weight__c.label,
                Drop_Off:Drop_Off,
                ReturmWeightError:ReturmWeightError
                
            };
            console.log(' consumer label==> ', JSON.stringify(this.label));
        }
    }

    @wire(getObjectInfo, { objectApiName: CLAIM_OBJECT })
    claimItemMetadata;

    @track packageOptions = [];
    @wire(getPicklistValues, {
        recordTypeId: '$claimItemMetadata.data.defaultRecordTypeId',
        fieldApiName: WC_UNIT_OF_MEASURE
    })
    picklistValues({ error, data }) {
        if (data) {
            this.packageOptions = data.values.map(option => ({
                label: option.label,
                value: option.value
            }));
        } else if (error) {
            console.error('Error fetching picklist values: ', error);
        }
    }

    @track type;
    @track pickup;
    dropOff = true;
    @track pickupDate;
    @track pickupTime;
    @track weight;
    @track valueUSD;
    @track unit = 1;
    weightcheck = false;
    @api editClaim;
    @api returnShipment;
    @api dateerror;

    @api
    checkValidity() {
        const allInputs = this.template.querySelectorAll('lightning-input');
        const allComboboxes = this.template.querySelectorAll('lightning-combobox');
        let isValid = true;

        allInputs.forEach(input => {
            if (input.required && !input.reportValidity()) {
                isValid = false;
            }
        });
        allComboboxes.forEach(input => {
            if (input.required && !input.reportValidity()) {
                isValid = false;
            }
        });
        if (this.weightcheck == true) {
            isValid = this.dateerror;
        }

        return isValid;
    }
    returnDetails = {};
    connectedCallback() {
        console.log('Return Value : ', JSON.stringify(this.editClaim));
        if (this.editClaim != null) {

            this.weight = this.editClaim.WC_Weight__c;
            this.pckgtypvalue = this.editClaim.WC_Package_Type__c;
            /*if(this.editClaim.WC_Package_Type__c == 'Pickup'){
                this.pickupDate = this.editClaim.WC_Pickup_Date__c;
                this.pickupTime = this.editClaim.WC_Pickup_Time__c;
            }*/
            this.valueUSD = this.editClaim.WC_Value__c;
            this.unit = this.editClaim.WC_of_Units__c;
        }
        this.pckgtypvalue = 'Lbs';
        this.returnDetails.packageType = 'Lbs';
        this.callReturnShipment();
    }
    pickupAvail = false;

    handleFieldChange(event) {
        let name = event.target.name;
        this.returnDetails.unit = '1';
        if (name === 'type') {
            this.type = event.target.value;
        }
        if (name === 'pickup') {
            this.pickup = event.target.checked;
            if (this.pickup) {
                this.returnDetails.returnType = 'pickup';
                const myDiv = this.template.querySelector('.slds-form_compound');
                myDiv.classList.add('incheight');
                this.dropOff = false;
            }
            else {
                this.dropOff = true;
            }
        }
        if (name === 'dropOff') {
            this.dropOff = event.target.checked;
            if (this.dropOff) {
                const myDiv = this.template.querySelector('.slds-form_compound');
                myDiv.classList.remove('incheight');
                this.pickup = false;
                this.returnDetails.returnType = 'dropoff';
                this.returnDetails.pickupDate = '';
                this.returnDetails.pickupTime = '';
            }
            else {
                this.pickup = true;
            }
        }
        /*if (name === 'pickupDate') {
            this.pickupDate = event.target.value;
            this.returnDetails.pickupDate = event.target.value;
        }
        if (name === 'pickupTime') {
            this.pickupTime = event.target.value;
            this.returnDetails.pickupTime = event.target.value;
        }*/
        if (name === 'weight') {
            this.weight = event.target.value;
            if (event.target.value <= 0) {
                this.weightcheck = true;
            }
            else {
                this.weightcheck = false;
                this.returnDetails.weight = event.target.value;
            }

        }
        if (name === 'pcktype') {
            this.pcktype = event.target.value;
            ths.returnDetails.weight = event.target.value;
        }        /*if (name === 'valueUSD') {
            this.valueUSD = event.target.value;
            this.returnDetails.valueUSD = event.target.value;
        }
        if (name === 'unit') {
            this.unit = event.target.value;
            this.returnDetails.unit = event.target.value;
        }*/
        this.callReturnShipment();
    }

    handlePackageType(event) {
        var packageType = event.target.value;
        console.log('package type : ', packageType);
        this.returnDetails.packageType = packageType;
        this.callReturnShipment();
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.remove('dropdownheightincrease');

    }

    handlepckgtypeBlur(event) {
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.remove('dropdownheightincrease');
    }
    handlepckgtypeClick(event) {
        const myDiv = this.template.querySelector('.slds-form_compound');
        myDiv.classList.add('dropdownheightincrease');
    }

    callReturnShipment() {
        const iEvent = new CustomEvent('callreturn',
            {
                'detail': { rs: this.returnDetails }
            }
        );
        this.dispatchEvent(iEvent);
    }

}