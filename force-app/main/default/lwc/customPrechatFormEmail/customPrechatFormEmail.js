import { LightningElement, api, track } from 'lwc';
import insertCase from '@salesforce/apex/B2C_CustomPrechatFormController.insertCase';

export default class CustomPrechatForm_Email extends LightningElement {
    @api miawTranslationData;
    @api reasonForContactOptions = [];
    @api domainOptions = [];
    @api emailpage1;
    @api emailpage2;
    @api emailpage3;
    @track input1value;
    @track input2value;
    @track areEqual = true;
    @track showerror = false;
    @track reason;
    @track domain;
    @track description;
    @track email;
    @track name;
    casenumber;
    @api isloading;
    @api errorpage;
    @api country;
    @api language;
    @api validationerror;

    connectedCallback() {
        this.emailpage1 = true;
        this.emailpage2 = false;
        this.emailpage3 = false;
        this.isloading = false;
        this.showerror = false;
    }
    onNextButton1Click(event) {
        this.emailpage2 = true;
        this.emailpage1 = false;
        this.emailpage3 = false;
        this.isloading = false;
    }    
    onBackButton1Click(event) {
        const selectEvent = new CustomEvent('backbuttonclickevent', {detail:true});
        this.dispatchEvent(selectEvent);
    }
    onNextButton2Click(event) {
        this.emailpage1 = false;
        this.emailpage2 = false;
        this.emailpage3 = true;
        this.isloading = false; 
    }
    onBackButton2Click(event) {
        this.emailpage1 = true;
        this.emailpage2 = false;
        this.emailpage3 = false;
        this.isloading = false;
    }
    onNextButton3Click(event) {
        this.emailpage1 = false;
        this.emailpage2 = true;
        this.emailpage3 = false; 
        this.isloading = false;
    }
    onBackButton3Click(event) {
        this.emailpage1 = false;
        this.emailpage2 = true;
        this.emailpage3 = false;
        this.isloading = false;
    }
    compareEmail(event) {
        const inputId = event.target.dataset.id;
            if (inputId === 'input1') {
                this.input1Value = event.target.value;
                this.email = event.target.value;
            } else if (inputId === 'input2') {
                this.input2Value = event.target.value;
            }
            if(this.input1Value!= undefined && this.input2Value!=undefined) {
                this.compareValues();
            }
    }
    get areEqual() {
        if(this.input1Value === this.input2Value)
            return true;
        else
            return false;
    }
    compareValues() {
        this.areEqual = this.input1Value === this.input2Value;
    }
    handlesubmit(event) {
        console.log('data-'+this.reason, this.domain, this.email, this.description, this.name);
        if(this.email !=undefined) {
            this.insertcase(); 
        }
        else {
            this.validationerror = this.validationerror;
            this.showerror = true;
        }
        
    }
    handleReasonChange(event) {
        this.reason = event.target.value;
    }
    handleDomainChange(event) {
        this.domain = event.target.value;
    }
    handleMsgChange(event) {
        this.description = event.target.value;
    }
    handleNameChange(event) {
        this.name = event.target.value;
    }
    async insertcase() {
        console.log('inside insertcasemethod');
        this.isloading = true;
        try {
            this.casenumber = await insertCase({
                reasonForContact: this.reason,
                domain: this.domain,
                description:this.description,
                email: this.email,
                lname: this.name,
                country: this.country,
                language: this.language});
            this.error = undefined; // Clear any previous errors
            this.isloading = false;
            this.emailpage1 = false;
            this.emailpage2 = false;
            this.emailpage3 = true;
        } catch (error) {
            this.error = error.message; 
            this.casenumber = undefined; // Clear any previous data
            console.log('error-'+this.error);
            this.errorpage = true;
            this.isloading = false;
            this.emailpage1 = false;
            this.emailpage2 = false;
            this.emailpage3 = false;
        }
    }
}