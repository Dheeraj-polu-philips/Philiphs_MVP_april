import { LightningElement, api, wire, track } from 'lwc';
import checkPersonAccount from '@salesforce/apex/B2C_CustomPrechatFormController.checkPersonAccount';
import updateCaseDescription  from '@salesforce/apex/B2C_CustomPrechatFormController.updateCaseDescription';
import fetchDCFRecords  from '@salesforce/apex/B2C_CustomPrechatFormController.fetchDCFRecords';//Added by Nithin
import createNewCase from '@salesforce/apex/B2C_CustomPrechatFormController.createNewCase';

export default class CustomPrechatFormCall extends LightningElement {
    @api miawTranslationData;
    @api domainPicklist = [];
    @api productCategoryPicklist = [];
    @api caseTypePicklist1 = [];
    @api caseTypePicklist2 = [];
    @api caseTypePicklist3 = [];
    @api caseTypePicklist4 = [];
    @api country;
    selectedDomain;
    selectedProductCategory;
    selectedCaseType;
    selectedFname;
    selectedLname;
    selectedEmail;
    selectedPhone;
    selectedSub;
    modifiedSub;
    selectedDesc;
    showEmailField = false;
    showEmailFieldRequired;
    callpage1 = true;
    callpage2;
    callpage3;
    isloading = false;
    showPhoneNumberPage;
    showExistingOpenCasePage;
    showExistingClosedCasePage;
    emailError;
    validationerror;
    casenumber;
    showCareNumber;
    showDeflectedPage;
    showProductCategory = false;
    showCaseType1 = false;
    showCaseType2 = false;
    showCaseType3 = false;
    showCaseType4 = false;
    validEmail = false;
    showHouseholdUrl = false;;
    showLightningUrl = false;
    showBothUrls = false;
    domain;
    productcategory;
    casetype;
    email;
    //Added by Nithin
    dcfRecords = [];
    selectedDomainRecord;
    @track caseTypesForOptionalEmail = [];
    householdCategories = [];
    LightningUrlCategories = [];
    excludedProdCategories = []
    submitCase = false;
    onlineshopnumber;
    carenumber;
    careNumberObj;

    // Fetch records when component loads
    @wire(fetchDCFRecords, { countryCode: '$country', domain:null })
    wiredRecords({ error, data }) {
        if (data) {
            this.dcfRecords = data;
        } else if (error) {
            console.error('Error fetching DCF records:', error);
        }
    }
    //End

    onBackButtonPage1Click() {
        
        const backbuttonEvent = new CustomEvent('callpagebackbuttonevent', {detail:true});
        this.dispatchEvent(backbuttonEvent);
    }
    onBackButtonPage2Click() {
        
        this.callpage1 = true;
        this.callpage2 = false;
        //this.showProductCategory = false;
        //this.showCaseType = false;
        //this.showEmailFieldRequired = false;
        this.domain = this.selectedDomain;
        this.productcategory = this.selectedProductCategory;
        this.casetype = this.selectedCaseType;
        this.email = this.selectedEmail;
        
    }

    handleDomainChange(event) {
        
        this.selectedDomain = event.target.value;
        this.selectedCaseType = undefined;
        this.selectedEmail = undefined;
        //Added by Nithin
        this.selectedProductCategory = '';
        this.productcategory = '';
        this.casetype = '';
        this.email = this.selectedEmail;
        this.selectedPhone = '';
        this.selectedFname = '';
        this.selectedLname = '';
        this.selectedSub = '';
        this.modifiedSub = '';
        this.showEmailField = false;
        this.showEmailFieldRequired = false;
        this.careNumberObj = this.miawTranslationData.find(item => item.isNewCallPage === true);
        this.carenumber =this.careNumberObj?.carenumber || null;
        this.onlineshopnumber = this.careNumberObj?.onlineshopnumber || null; 
        console.log('this.careNumberObj-->'+this.carenumber+'onlineshop number-->'+this.onlineshopnumber);
        //End
        
        this.selectedDomainRecord = this.dcfRecords.find(
            record => record.B2C_Domain__c === this.selectedDomain
        );
        
        if(this.selectedDomainRecord){
            this.showProductCategory = this.selectedDomainRecord.B2C_Show_Product_Category__c;
            this.showCaseType1 = this.selectedDomainRecord.B2C_Show_Case_Type1__c;
            this.showCaseType2 = this.selectedDomainRecord.B2C_Show_Case_Type2__c;
            this.showCaseType3 = this.selectedDomainRecord.B2C_Show_Case_Type3__c;
            this.showCaseType4 = this.selectedDomainRecord.B2C_Show_Case_Type4__c;
            
            //this.showEmailFieldRequired = false;//Added by Nithin
            //this.showEmailField = false;//Added by Nithin
            this.showCareNumber = this.selectedDomainRecord.B2C_Show_Care_Number__c;
            this.caseTypesForOptionalEmail = (this.selectedDomainRecord.B2C_Case_Types_For_Optional_Email__c)?this.selectedDomainRecord.B2C_Case_Types_For_Optional_Email__c.split(',').map(item => item.trim()):[];
            this.householdCategories = (this.selectedDomainRecord.B2C_Household_ProdCategories__c)?this.selectedDomainRecord.B2C_Household_ProdCategories__c.split(',').map(item => item.trim()):[];
            this.LightningUrlCategories = (this.selectedDomainRecord.B2C_LightningUrl_ProdCategories__c)?this.selectedDomainRecord.B2C_LightningUrl_ProdCategories__c.split(',').map(item => item.trim()):[];
            this.excludedProdCategories = (this.selectedDomainRecord.B2C_PC_Not_Requiring_CaseType__c)?this.selectedDomainRecord.B2C_PC_Not_Requiring_CaseType__c.split(',').map(item => item.trim()):[];
        }
        //End

    }
    handleProductCategoryChange(event) {
        
        this.selectedProductCategory = event.target.value;
        //Added By Nithin
        if(this.selectedProductCategory != undefined && this.excludedProdCategories && !this.excludedProdCategories.includes(this.selectedProductCategory)){
            this.showCaseType1 = true;
            //this.showEmailField = false;//Added by Nithin
            //this.showEmailFieldRequired = false;//Added by Nithin
            this.showCaseType2 = false;
            this.showCaseType3 = false;
        }//End

        else {
            this.selectedEmail = undefined; //Added by Nithin
            this.showCaseType1 = false;
            this.showEmailFieldRequired = false;
            this.showEmailField = false;
            this.selectedCaseType = undefined;
            this.casetype = this.selectedCaseType;
        }
    }
    handleCaseTypeChange(event){
        this.selectedCaseType = event.target.value;
        
        this.email = this.selectedEmail;
        //Added by nithin
        if(this.selectedCaseType && this.caseTypesForOptionalEmail && this.caseTypesForOptionalEmail.includes(this.selectedCaseType)){
            this.showEmailField = true; 
            this.showEmailFieldRequired = false;
        }
        //End
        else {
            this.showEmailField = true;
            this.showEmailFieldRequired = true;
        }
    }
    handleEmailChange(event) {
        this.selectedEmail = event.target.value;
    }
    handleFnameChange(event) {
        this.selectedFname = event.target.value;
    }
    handleLnameChange(event) {
        this.selectedLname = event.target.value;
    }
    handlePhoneChange(event) {
        this.selectedPhone = event.target.value;
        //this.selectedPhone = this.selectedPhone.replace(/\D/g, '');
    }
    handleSubChange(event) {
        this.selectedSub = event.target.value;
        this.modifiedSub = this.selectedSub.length > 255 ? this.selectedSub.substring(0, 255) : this.selectedSub;
    }

    valid(email) {
        const pattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        return pattern.test(email);
    }
    
    handleSubmitCheckAccount(event) {
        this.validationerror = false;
        this.emailError = false;
        console.log(' @ inside handleSubmitCheckAccount--domain--'+this.selectedDomain+'--casetype--'+this.selectedCaseType+'--email-'+this.selectedEmail
            +'--fname--'+this.selectedFname+'--lname--'+this.selectedLname+'--phone--'+this.selectedPhone+'--sub--'+this.selectedSub);
        //Added By Nithin
        
        if ((this.householdCategories && this.householdCategories.includes(this.selectedProductCategory)) || 
        (this.LightningUrlCategories && this.LightningUrlCategories.includes(this.selectedProductCategory)) )
        {
            this.showDeflectedPage = true;
            this.callpage1 = false;
            if(this.householdCategories && this.householdCategories.includes(this.selectedProductCategory)){
                this.showHouseholdUrl = true;
            }
            else if(this.LightningUrlCategories && this.LightningUrlCategories.includes(this.selectedProductCategory)){
                this.showLightningUrl = true;
                //this.showBothUrls = true;
            }
            this.createNewCase();
        }

        //End
        else if (this.selectedEmail && !this.valid(this.selectedEmail)) {
            this.emailError = true;
        }
        else if(!this.selectedDomain || !this.selectedCaseType || (this.showEmailFieldRequired == true && !this.selectedEmail)) {
           this.validationerror = true;
        }
        else if((!this.selectedEmail  && this.showEmailFieldRequired == false)) {
            this.showPhoneNumberPage = true;
            this.callpage1 = false;
        }
        else if(this.selectedEmail && this.showEmailFieldRequired == false && this.valid(this.selectedEmail) ) {
            this.checkExistingAccountCaseDetails();
        }
        else {
            this.checkExistingAccountCaseDetails();
        }
    }

    handleSubmit(event) {
        console.log('form data--'+this.selectedDomain+'--'+this.selectedCaseType+'--'+this.selectedFname+'--'+this.selectedLname+'--'+this.selectedEmail+'--'+this.selectedPhone+'--'+this.modifiedSub);
        if(!this.selectedDomain || !this.selectedCaseType || !this.selectedLname || !this.selectedPhone || !this.selectedSub || (this.showEmailFieldRequired== true && !this.selectedEmail)) {
           this.validationerror = true;
        }
        else {
            this.submitCase=true;
            this.checkExistingAccountCaseDetails();
        }

    }

    wrapperdata
    async checkExistingAccountCaseDetails() {
        if(this.selectedPhone) {
            this.selectedPhone = this.selectedPhone.replace(/\D/g, '');
            this.selectedPhone = '+'+this.selectedPhone;
        }
        this.isloading = true;
        try {
            this.wrapperdata = await checkPersonAccount({
                domain: this.selectedDomain,
                reason: this.selectedCaseType,
                email: this.selectedEmail,
                fname: this.selectedFname,
                lname: this.selectedLname,
                phone: this.selectedPhone,
                subject: this.modifiedSub,
                description: this.selectedSub});
            
            this.isloading = false;
            this.callpage1 = false;
            this.callpage2 = false;
            
            if(this.wrapperdata.isCaseExists == false && this.wrapperdata.isAccountExists == false && this.selectedDomain != 'Household Products' && this.selectedDomain != 'Sound & Vision' && this.selectedDomain != 'Other products')  {
                this.callpage1 = false;
                this.selectedPhone = (!this.selectedPhone && this.careNumberObj)?.countryCode || this.selectedPhone;
                this.callpage2 = true;
                this.showPhoneNumberPage = false;
                this.showExistingCasePage = false;
                //this.selectedLname => Previous if condition
                if(this.submitCase) {
                    this.showPhoneNumberPage = true;
                    this.callpage2 = false;
                    this.createNewCase();
                }
            }
            else if(this.wrapperdata.isCaseExists == true && this.wrapperdata.isAccountExists == true && this.wrapperdata.isClosedCase == false && this.selectedDomain != 'House Hold products' && this.selectedDomain != 'Sound & Vision' && this.selectedDomain != 'Other products') {
                this.showExistingCasePage = true;
            }
            /*else if(this.wrapperdata.isCaseExists == true && this.wrapperdata.isClosedCase == true  && this.wrapperdata.isAccountExists == true && this.selectedDomain != 'House Hold products' && this.selectedDomain != 'Sound & Vision' && this.selectedDomain != 'Other products') {
                this.showExistingClosedCasePage = true;
            }*/
            
        }
        catch(error) {
            this.error = error.message;
            console.log('error block--'+JSON.stringify(this.error));
        }
    }

    yesExistingCaseHandler(event) {
        this.updateExistingCaseDescription();
        this.showExistingCasePage = false;
        this.showExistingClosedCasePage = false;
        this.callpage1 = false;
        this.showPhoneNumberPage = true;
    }

    async updateExistingCaseDescription() {
        try {
            await updateCaseDescription({email: this.selectedEmail, description:this.selectedSub, country: this.country, domain: this.selectedDomain});
        }
        catch(error) {
            this.error = error.message;
        }  
    }

    noExistingCaseHandler(event) {
        this.showExistingCasePage = false;
        this.showExistingClosedCasePage = false;
        this.showPhoneNumberPage = true;
        this.callpage1 = false;
        this.createNewCase();
    }

    async createNewCase() {
        try {
            this.casenumber = await createNewCase({
                phone: this.selectedPhone,
                email: this.selectedEmail,
                fname: this.selectedFname,
                lname: this.selectedLname,
                domain: this.selectedDomain,
                casetype: this.selectedCaseType,
                productCategory: this.selectedProductCategory,
                subject: this.modifiedSub,
                description: this.selectedSub, 
                country: this.country, 
            });
            console.log('new casenumber--'+this.casenumber);
        }
        catch(error) {
            this.error = error.message;
        }
    }

    get carephonelink() {
        return 'tel://'+this.carenumber;
    }
    get onlineshopphonelink() {
        return 'tel://'+this.onlineshopnumber;
    }

     closeHandler(event) {
        const backbuttonEvent = new CustomEvent('callpagebackbuttonevent', {detail:true});
        this.dispatchEvent(backbuttonEvent);
    }


}