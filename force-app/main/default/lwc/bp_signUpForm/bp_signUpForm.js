import { LightningElement, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
//import { NavigationMixin } from 'lightning/navigation';
import { loadStyle } from 'lightning/platformResourceLoader';
import customerSureStyle from '@salesforce/resourceUrl/customerSureStyle';
import us_link from '@salesforce/label/c.BP_CustomerSureSignUpLink_US';
import ca_link from '@salesforce/label/c.BP_CustomerSureSignUpLink_CA';
import checkAccountExists from '@salesforce/apex/BP_SignUpFormController.checkAccountExists';
import confirmMessage from '@salesforce/label/c.BP_CustomerSureSignUp_Confirmation_Message';
import confirmButtonLabel from '@salesforce/label/c.BP_CustomerSureSignUp_ConfirmationButton_label';

export default class Bp_signUpForm extends LightningElement  {

    @track customerId = '';
    @track isSubmit = false;
    @track isAccountExists;
    @track accInfo; 
    @track accName;
    @track showModal=false;
    @track isDisabled = true;
    // Add your static resource logo path here
    logoUrl = '/resource/Philips_Sonicare_SignUp_Logo'; // If you've uploaded it in Static Resources as 'samplingLogo'

    label = {
                confirmMessage,
                confirmButtonLabel
            };
    connectedCallback() {
            loadStyle(this, customerSureStyle)
                .then(() => {
                    console.log('Static resource loaded successfully.');
                })
                .catch(error => {
                    console.error('Error loading static resource:', error);
                });
        }
 
    handleCustomerId(event) {
        this.isSubmit = false;
        this.isAccountExists = false;
        this.customerId = event.target.value;
        console.log('this.customerId--',this.customerId);

    }
 
    
    handleCheck(event) {
        //All information is entered correctly.
        this.customerId = this.template.querySelector('[data-id="customerId"]').value;
        console.log('customerId-39-',this.customerId);
        let accInfo = [];     
        
        const allInputValid = [
            ...this.template.querySelectorAll('lightning-input'),
            ].reduce((validSoFar, inputCmp) => {
                inputCmp.reportValidity();
                return validSoFar && inputCmp.checkValidity();
            }, true);

        if (allInputValid ){
                console.log('inside isAccountExists--',this.customerId);
                //Check account exists
                checkAccountExists({customerId:this.customerId})
                .then(result => {
                    if(result != null){
                        this.isAccountExists = true;
                        this.showModal=true;
                        this.accInfo = result[0];
                        this.accName = result[0].Name;
                    }else{
                                this.isSubmit = true;    
                    }
                //this.isAccountExists = result;
                console.log('this.isAccountExists 62--',this.isAccountExists);
                
                 //window.setTimeout(() => { this.showLoading = false;}, 3000);
                }).catch(error => {
                     console.log('error --',error);
                            this.dispatchEvent(new ShowToastEvent({
                                title: 'Error',
                                message: error.body.message,
                                variant: 'error'
                            }));
                        });
            }
        }

       handleContinue(event) {
            //All information is entered correctly.
            let url = '';
            let accDetails = this.accInfo;
            if(accDetails.BillingCountryCode == 'US'){
                url = us_link+'?company_code='+this.customerId;
            }if(accDetails.BillingCountryCode == 'CA'){
                url= ca_link+'?company_code='+this.customerId;
            }
            window.open(url, '_self');
            
        }

        hideModalBox(){
            this.showModal=false;
            this.isSubmit=false;
            this.isDisabled = true;
        }

        handleCheckChange(event) {
            this.isDisabled = !event.target.checked;
        }

}