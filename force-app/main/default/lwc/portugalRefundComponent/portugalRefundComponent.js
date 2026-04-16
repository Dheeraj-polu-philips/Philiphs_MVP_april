import { LightningElement,track,wire } from 'lwc';
import emailVerification from '@salesforce/apex/PortugalRefundController.emailVerification';
import otpVerification from '@salesforce/apex/PortugalRefundController.otpVerification';
import { CurrentPageReference } from 'lightning/navigation';
import isLinkExpired from '@salesforce/apex/PortugalRefundController.isLinkExpired';
import insertIBAN from '@salesforce/apex/PortugalRefundController.insertIBAN';
import siteURL from '@salesforce/label/c.siteURL';
import getProductAndRefundInfo from '@salesforce/apex/PortugalRefundController.getProductAndRefundInfo';
import philipsLogo from '@salesforce/resourceUrl/philipsLogo';
import emailVerificationLogo from '@salesforce/resourceUrl/emailVerificationLogo';
import OTPLogo2 from '@salesforce/resourceUrl/OTPLogo2';
import bankLogo from '@salesforce/resourceUrl/bankLogo';
import brokenLink from '@salesforce/resourceUrl/brokenLink';
import ThankYouCheckMark from '@salesforce/resourceUrl/ThankYouCheckMark';


export default class PortugalRefundComponent extends LightningElement {
    @track email;
    @wire(CurrentPageReference) currentPageReference;
    @track serialNumber;
    @track otp;
    @track showPage1 = false;
    @track showPage2 = false;
    @track showPage3 = false;
    @track showPage4 = false;
    @track emailError;
    @track otpError;
    @track IBANError;
    @track iban;
    @track reiban;
    @track input;
    @track isLinkExpired = false;
    @track isLoading = false;
    @track productName;
    @track refund;
    @track checkboxVal= false;

    philipslogoUrl = philipsLogo;
    emailverificationlogo = emailVerificationLogo;
    otpverificationlogo = OTPLogo2;
    ibanlogo = bankLogo;
    thankyoulogo = ThankYouCheckMark;
    expiredlinklogo = brokenLink;



    connectedCallback() {
        this.isLoading = true;
        this.serialNumber = new URLSearchParams(window.location.search).get('rtsn');
        console.log('connectedCallback method'+this.serialNumber);
        isLinkExpired({serialNo: this.serialNumber})
        .then(result => {
            if(result == false) {
                this.isLoading = false;
                this.showPage1 = true;
                this.showPage2 = false;
                this.showPage3 = false;
                this.showPage4 = false;
            }
            else {
                this.isLoading = false;
                this.isLinkExpired = result;
                this.showPage1 = false;
                this.showPage2 = false;
                this.showPage3 = false;
                this.showPage4 = false;
            }
            console.log(result);
            //this.error = undefined;
        })
        .catch(error => {
            this.isLoading = false;
            //this.error = error;
            //this.contacts = undefined;
        });
    }

    verifyEmailHandler(event) {
        this.email = event.target.value;
    }

    onEmailSubmitHandler(event) {
        this.isLoading = true;
        console.log(this.email);
        console.log(new URLSearchParams(window.location.search).get('rtsn'));
        this.serialNumber = new URLSearchParams(window.location.search).get('rtsn');
        emailVerification({emailId: this.email, serialNo: this.serialNumber})
            .then(result => {
                if(result == false) {
                    this.isLoading = false;
                    this.emailError = 'O e-mail não é válido';
                    this.showPage1 = true;
                    this.showPage2 = false;
                    this.showPage3 = false;
                    this.showPage4 = false;
                }
                else {
                    this.isLoading = false;
                    this.showPage2 = result;
                    this.showPage1 = false;
                    this.showPage3 = false;
                    this.showPage4 = false;
                }
                console.log(result);
                //this.error = undefined;
            })
            .catch(error => {
                this.isLoading = false;
                //this.error = error;
                //this.contacts = undefined;
            });

            getProductAndRefundInfo({serialNo: this.serialNumber})
            .then(result => {
                console.log('result--'+result+'--'+result.refundAmount+'--'+result.product);
                this.productName = result.product;
                this.refund = result.refundAmount;
            })
            .catch(error => {
                //this.error = error;
                //this.contacts = undefined;
            });
    }

    emailHandleEnter(event) {
        if(event.key ==="Enter") {
            this.onEmailSubmitHandler(event);
        }
    }

    verifyOTPHandler(event) {
        this.otp = event.target.value;
    }

    onOTPSubmitHandler(event) {
        this.isLoading = true;
        console.log(this.otp);
        this.serialNumber = new URLSearchParams(window.location.search).get('rtsn');
        otpVerification({otp: this.otp, serialNo: this.serialNumber})
            .then(result => {
                if(result == false) {
                    this.isLoading = false;
                    this.otpError = 'O código OTP não é válido ou expirou.';
                    this.showPage1 = false;
                    this.showPage2 = true;
                    this.showPage3 = false;
                    this.showPage4 = false;
                }
                else {
                    this.isLoading = false;
                    this.showPage3 = result;
                    this.showPage2 = false;
                    this.showPage1 = false;
                    this.showPage4 = false;
                }
                //this.error = undefined;
            })
            .catch(error => {
                this.isLoading = false;
                //this.error = error;
                //this.contacts = undefined;
            });
    }

    otpHandleEnter(event) {
        if(event.key ==="Enter") {
            this.onOTPSubmitHandler(event);
        }
    }

    verifyIBANHandler(event) {
        console.log('inside verifyIBANHandler');
        this.iban = event.target.value;
        console.log('iban--'+this.iban);
    }

    reVerifyIBANHandler(event) {
        console.log('inside reverifyIBANHandler');
        this.reiban = event.target.value;
        console.log('reiban--'+this.reiban);
    }

    onIBANSubmitHandler(event) {
        this.isLoading = false;
        this.serialNumber = new URLSearchParams(window.location.search).get('rtsn');
        var ibanLength = 25;
        let updatedIBAN;
        
        if(this.iban != '' && this.iban != null){
            updatedIBAN = this.iban.replaceAll(' ','');

            if (updatedIBAN.length < ibanLength || updatedIBAN.length > ibanLength) {
                console.log('length not 25');
                this.IBANError = 'O IBAN deve conter 25 dígitos';
                this.isLoading = false;
            }
            else {
                if(this.iban != this.reiban) {
                    this.IBANError = 'O IBAN não coincide';
                    this.isLoading = false;
                }
                else if(this.checkboxVal == false) {
                    console.log('checkbox not checked');
                    this.IBANError = 'Por favor leia e concorde com os termos de utilização.';
                    this.isLoading = false;
                }
                else {
                    this.isLoading = true;
                    insertIBAN({IBAN: this.iban, serialNo: this.serialNumber})
                    .then(result => {
                        if(result == false) {
                            this.isLoading = false;
                            this.IBANError = 'Something went wrong..';
                            this.showPage1 = false;
                            this.showPage2 = false;
                            this.showPage3 = true;
                            this.showPage4 = false;
                        }
                        else {
                            this.isLoading = false;
                            this.showPage4 = result;
                            this.showPage2 = false;
                            this.showPage1 = false;
                            this.showPage3 = false;
                        }
                        //this.error = undefined;
                    })
                    .catch(error => {
                        this.isLoading = false;
                        //this.error = error;
                        //this.contacts = undefined;
                    });
                } 
            }
        } 
    }

    IBANHandleEnter(event) {
        if(event.key ==="Enter") {
            this.onIBANSubmitHandler(event);
        }
    }

    handleOnPaste(event) {
        event.preventDefault();
    }

    checkboxHandler(event) {
        console.log('inside checkboxHandler');
        this.checkboxVal = event.target.checked;
        console.log('checkboxvalue--'+this.checkboxVal);
    }
}