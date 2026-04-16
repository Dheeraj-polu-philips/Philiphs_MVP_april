import { track, api, LightningElement, wire } from "lwc";
import availableIcon from '@salesforce/resourceUrl/availableIcon';
import busyIcon from '@salesforce/resourceUrl/busyIcon';
import getMetadataRecords from '@salesforce/apex/B2C_CustomPrechatFormController.getMetadataRecords';
import getBusinessHours from '@salesforce/apex/B2C_CustomPrechatFormController.getBusinessHours';
import switchCountryURL from '@salesforce/label/c.switchCountryURLCode';
//import showNewCallPage from '@salesforce/label/c.showNewCallPage';
//import emailToCase from '@salesforce/label/c.emailToCase';

export default class CustomPreChatForm extends LightningElement {
    availableIcon = availableIcon;
    busyIcon = busyIcon;
    switchCountryURL = switchCountryURL;
    @track showNewCallPage;
    // emailToCase = emailToCase;
    @track lang;
    @track urlCountry;
    @track mymsg;
    @track isMobileDevice = false;
    @track olsPhNo;
    @track carePhNo;
    @track ProductDomain
    @track Reason;
    loadDataOnce = false;
   

    /**
    * Deployment configuration data.
    * @type {Object}
    */
    @api configuration = {};

    startConversationLabel;

    
    get prechatForm() {
        const forms = this.configuration.forms || [];
        return forms.find(form => form.formType === "PreChat") || {};
    }

    get prechatFormFields() {
        return this.prechatForm.formFields || [];
    }

    /**
    * Returns pre-chat form fields sorted by their display order.
    * @type {Object[]}
    */
    get fields() {
        let fields =  JSON.parse(JSON.stringify(this.prechatFormFields));       
        this.addChoiceListValues(fields);
        //this.handleFields(fields);
        return fields.sort((fieldA, fieldB) => fieldA.order - fieldB.order);
    }

    handleFields(fields) {   
        for ( let field of fields ) {
            if ( field.name === "Phone Number" ) {
                field.value = this.records[0].countryCode;
            }
        }
    }



    connectedCallback() { 
        // const calloutURI = 'https://apitest.free.beeceptor.com/api/test';
        // fetch(calloutURI, {
        //     method: "GET"
        // }).then((response) => response.json())
        //     .then(repos => {
        //         console.log(repos);
        //         this.mymsg = repos.message;
        //         console.log(this.mymsg);
        //     });

        this.loadDataOnce = true;
        
        var css = this.template.host.style;
        if('ontouchstart' in window || navigator.maxTouchPoints > 0) {
            this.isMobileDevice = true;
            css.setProperty('--toppadding', '2.8em');
        }
        else {
            this.isMobileDevice = false;
            css.setProperty('--toppadding', '1.5em');
        }

        this.startConversationLabel = "Start Conversation";
        this.submit = "Submit";
        let url = (window.location != window.parent.location)
            ? document.referrer
            : document.location.href;
        console.log('url--'+url);
        if(switchCountryURL == 'yes') {
            let modifiedurl = url.split('/');
            console.log('modifiedurl--'+modifiedurl);
            this.urlCountry = modifiedurl[2].slice(-2);
            if(modifiedurl[2].includes('usa')){
                this.urlCountry = 'us';
             }
            if(modifiedurl[2].includes('centralamerica')){
                this.urlCountry = 'pa';
            }
             /*add default language for dual country website*/
            /*if(this.urlCountry == 'ca') {
                this.language = 'EN';
            }*/
        }
       else {
            this.urlCountry = switchCountryURL;
            /*if(this.urlCountry == 'ca') {
                this.language = 'EN';
            }*/
        }
        if (this.urlCountry == 'pa') {
            this.showmenuoption = false;
            this.showhomepreviouspage = true;
            this.shownewhomepageflag = true;
        }
        console.log('urlcountry--'+this.urlCountry);
        console.log('language--'+this.language);
        console.log('country--'+switchCountryURL);
    }


    /**
    * Adds values to choiceList (dropdown) fields.
    */
    addChoiceListValues(fields) {
        for (let field of fields) {
            if (field.type === "ChoiceList") {
                const valueList = this.configuration.choiceListConfig.choiceList.find(list => list.choiceListId === field.choiceListId) || {};
                field.choiceListValues = valueList.choiceListValues || [];
            }
        }
    }

    /**
    * Iterates over and validates each form field. Returns true if all the fields are valid.
    * @type {boolean}
    */
    isValid() {
        let isFormValid = true;
        this.template.querySelectorAll("c-custom-pre-chat-form-field").forEach(formField => {
            if (!formField.reportValidity()) {
                isFormValid = false;
            }
        });
        return isFormValid;
    }

    /**
    * Gathers and submits pre-chat data to the app on start-conversation-button click.
    * @type {boolean}
    */
    onStartConversationClick() {
        const prechatData = {};
        if (this.isValid()) {
            this.template.querySelectorAll("c-custom-pre-chat-form-field").forEach(formField => {
                prechatData[formField.name] = String(formField.value);
            });
            //prechatData['ProductDomain'] = this.ProductDomain;
            //prechatData['Reason'] = this.Reason;
            //prechatData['domain'] = this.selectedUserDomain;
            //prechatData['language'] = this.language;
            //prechatData['country'] = this.urlCountry;
            
            this.dispatchEvent(new CustomEvent(
                "prechatsubmit",
                {
                    detail: { value: prechatData}
                }
            ));
            console.log(prechatData);
            //console.log('domain--'+prechatData.ProductDomain);
            //console.log('language--'+prechatData.language);
        }
    }

    onCallStartConversationClick() {
        const prechatData = {};
        if (this.isValid()) {
            this.template.querySelectorAll("c-custom-pre-chat-form-field").forEach(formField => {
                prechatData[formField.name] = String(formField.value);
            });
            //this.showCallPrechatForm = false;
            this.showcallmodal = true;
            this.showmenuoption = false;
            this.showPreChatForm = false;
            this.showwhatsappmodal = false;
            console.log(prechatData);
            console.log(prechatData.ProductDomain);
            insertNewAccount({'fname': prechatData._firstName, 
                                'lname': prechatData._lastName,
                                'email': prechatData._email,
                                'ph': prechatData.phoneNumber,
                                'permissionGranted': prechatData.permissionGranted,
                                'country': this.urlCountry

            })
            .then(result => {
                console.log('success'+result);
            })
            .catch(error => {
                console.log('error'+error);
            })

        }
    }
//------------------------------------------------------------------------------------------------------------------------------------------
    @track showmenuoption = true;
    @track showPreChatForm = false;
    @track showcallmodal = false;
    @track showwhatsappmodal = false;
    @track showCallPrechatForm = false;
    @track whatsappNumber;
    @track emailURL;
    @track sparepartsURL;
    @track facebookURL;
    @track lineURL;
    @track zaloURL;
    @track showemailmodal = false;
    @track showhomepreviouspage = false;
    reasonForContactData = [];
    domain = [];
    language = '';
    validationerror;
    @track emailnewLogic;
    @track countryPicklist = [];
    @track productTypePicklist = [];
    @track languagePicklist = [];
    @track showmenuoptionNew = false;
    shownewhomepageflag = false;
    selectedUserDomain;
    mainReason = [];
    option1 = [];
    option2 = [];
    option2_1 = [];
    option2_2 = [];
    option2_3 = [];


    @track records;
    wiredRecords;
    error;
    @wire(getMetadataRecords, {country:'$urlCountry', language: '$language'})  
    wiredRecs({ data, error }) {
        if ( data ) {                       
            this.records = data;
            this.error = undefined;
            console.log(JSON.stringify(data));

            for(let x in this.records) {
                if(this.records[x].isWhatsappPage == true)
                    this.whatsappNumber = this.records[x].label;
                if(this.records[x].emailURL != undefined) {
                    console.log(this.records[x].emailURL);
                    this.emailURL = this.records[x].emailURL;
                }
                 if(this.records[x].sparepartsURL != undefined) {
                    console.log(this.records[x].sparepartsURL);
                    this.sparepartsURL = this.records[x].sparepartsURL;
                }
                if(this.records[x].facebookURL != undefined) {
                    console.log(this.records[x].facebookURL);
                    this.facebookURL = this.records[x].facebookURL;
                }
                if(this.records[x].lineURL != undefined) {
                    console.log(this.records[x].lineURL);
                    this.lineURL = this.records[x].lineURL;
                }
                if(this.records[x].zaloURL != undefined) {
                    console.log(this.records[x].zaloURL);
                    this.zaloURL = this.records[x].zaloURL;
                }
                if(this.records[x].isEmailPage == true) {
                    for(const index in this.records[x].reasonForContact) {
                        this.reasonForContactData.push({label: this.records[x].reasonForContact[index] , value: this.records[x].reasonForContact[index]}); 
                    }
                    for(const index in this.records[x].domain) {
                        this.domain.push({label: this.records[x].domain[index] , value: this.records[x].domain[index]});
                    }
                    this.emailnewLogic = this.records[x].emailnewLogic;
                }
                if(this.records[x].language != undefined) {
                    this.language = this.records[x].language;
                }
                if(this.records[x].validationerror != undefined) {
                    this.validationerror = this.records[x].validationerror;
                }
                if(this.records[x].isCountryPicklistRequired == true) {
                    this.countryPicklist = [];
                    for(const index in this.records[x].countryPicklist) {
                        this.countryPicklist.push({label: this.records[x].countryPicklist[index] , value: this.records[x].countryPicklist[index]});
                    }
                }
                if(this.records[x].isDualCountry == true /*&& this.loadDataOnce == true*/) {
                    this.languagePicklist = [];
                    console.log('loading language data');
                    for(const index in this.records[x].languagePicklist) {
                        this.languagePicklist.push({label: this.records[x].languagePicklist[index] , value: this.records[x].languagePicklist[index]});  
                    }
                }
                if(this.records[x].isHomePreviousPage == true && this.records[x].isDualCountry == true) {
                    this.showmenuoption = false;
                    this.showhomepreviouspage = true;
                    this.shownewhomepageflag = true;
                }
                if(this.records[x].isNewCallPage == true) {
                    this.showNewCallPage = true;
                    for(const index in this.records[x].mainReasonList) {
                        this.mainReason.push({label: this.records[x].mainReasonList[index] , value: this.records[x].mainReasonList[index]});
                    }
                    for(const index in this.records[x].option1List) {
                        this.option1.push({label: this.records[x].option1List[index] , value: this.records[x].option1List[index]});
                    }
                    for(const index in this.records[x].option2List) {
                        this.option2.push({label: this.records[x].option2List[index] , value: this.records[x].option2List[index]});
                    }
                    for(const index in this.records[x].option2_1List) {
                        this.option2_1.push({label: this.records[x].option2_1List[index] , value: this.records[x].option2_1List[index]});
                    }
                    for(const index in this.records[x].option2_2List) {
                        this.option2_2.push({label: this.records[x].option2_2List[index] , value: this.records[x].option2_2List[index]});
                    }
                    for(const index in this.records[x].option2_3List) {
                        this.option2_3.push({label: this.records[x].option2_3List[index] , value: this.records[x].option2_3List[index]});
                    }
                }
            }
        } else if ( error ) {
            this.error = error;
            this.records = undefined;
            console.log('error block'+JSON.stringify(error));
        }
    }
    records1;
    error1;
    @wire(getBusinessHours, {country:'$urlCountry'}) 
    wiredRecs1({ data, error }) {
        console.log('business hours method--'+this.urlCountry);
        if ( data ) {                      
            this.records1 = data;
            this.error1 = undefined;
        } else if ( error ) {
            this.error1 = error;
            this.records1 = undefined;
            console.log('error block OOBH'+JSON.stringify(this.error1));
        }
    }
    
    onchatwithus() {
        console.log('inside chat with us');
        this.showmenuoption = false;
        this.showPreChatForm = true;
        this.showmenuoptionNew = false;
    }
    onemailtwithus() {
        if(this.emailnewLogic == true) {
            this.showemailmodal = true;
            this.showmenuoption = false;
            this.showPreChatForm = false;
            this.showcallmodal = false;
            this.showwhatsappmodal = false;
        }
        else {
            window.open(this.emailURL,"_blank");
        }
    }
    onsparepartswithus(){
        console.log('onsparepartswith us');
        console.log(this.sparepartsURL);
        window.open(this.sparepartsURL,"_blank");
    }
    onfacebookwithus(){
        console.log('onfacebookwith us');
        console.log(this.facebookURL);
        window.open(this.facebookURL,"_blank");
    }
    onlinewithus(){
        console.log('onlinewith us');
        console.log(this.lineURL);
        window.open(this.lineURL,"_blank");
    }
    onzalowithus(){
        console.log('onzalowith us');
        console.log(this.zaloURL);
        window.open(this.zaloURL,"_blank");
    }
    oncallwithus() {
        this.showcallmodal = true;
        this.showmenuoption = false;
        this.showPreChatForm = false;
        this.showwhatsappmodal = false;
        this.showemailmodal = false;
        this.showhomepreviouspage = false;
        this.showmenuoptionNew = false;
    }

    closeModal() {
        this.showcallmodal = false;
        this.showwhatsappmodal = false;
    }

    onwhatsappwithus() {
        this.showwhatsappmodal = true;
        this.showmenuoption = false;
        this.showPreChatForm = false;
        this.showcallmodal = false;
        this.showemailmodal = false;
        this.showmenuoptionNew = false;
    }

    get WhatsappURL() {
        //this.whatsappNumber = this.records.whatsappNo__c;
        this.whatsappNumber = this.whatsappNumber.replace('+','');
        this.whatsappNumber = this.whatsappNumber.replace(/\s/g, '');
        return 'https://api.whatsapp.com/send?phone='+this.whatsappNumber;
    }

    onBackButtonClick() {
        if(this.shownewhomepageflag == true) {
            console.log('inside flag');
            this.showmenuoptionNew = true;
            this.showcallmodal = false;
            this.showCallPrechatForm = false;
            this.showPreChatForm = false;
        }
        else {
            this.showmenuoption = true;
        }
    }

    onBackButtonClickNew() {
        this.showhomepreviouspage = true;
        this.showmenuoptionNew = false;
        this.showcallmodal = false;
        this.showwhatsappmodal = false;
        this.showemailmodal = false;
        this.showPreChatForm = false;
        this.showmenuoption = false;
    }

    handlenext(event) {
        let name = event.target.dataset.id;
        this.functiontocall(name);
    }

    handlecustomevent(event) {
        this.showmenuoption = event.detail;
    }

    @track data
    selectedCountry;
    handleCountryChange(event) {
        this.selectedCountry = event.target.value;
        console.log('inside handle country change--'+event.target.value);
         this.productTypePicklist = [];
        getMetadataRecords({country: event.target.value, language: ''})
        .then(result => {
            console.log('success--'+result);
            this.data = result;
            for(let x in this.data) {
                if(this.data[x].isProductTypeRequired == true) {
                    this.productTypePicklist = [];
                    for(const index in this.data[x].productType) {
                        this.productTypePicklist.push({label: this.data[x].productType[index] , value: this.data[x].productType[index]});
                    }
                }
            }
        })
        .catch(error => {
            console.log('error block'+JSON.stringify(error));
        })
    }

    handleProductTypeChange(event) {
        console.log('inside handle product type change--'+event.target.value);
        this.selectedUserDomain = event.target.value;
        console.log('selectedUserDomain--'+this.selectedUserDomain);
    }

    handleLanguageChange(event) {       
        console.log('loadDataOnce--'+this.loadDataOnce);
        //this.countryPicklist = [];
        this.language = event.target.value;
        console.log('inside handle language change--'+event.target.value+'--country--'+this.urlCountry);
        getMetadataRecords({country: this.urlCountry,language:event.target.value})
        .then(result => {
            console.log('success--'+result);
            this.data = result;
            for(let x in this.data) {
                if(this.data[x].isProductTypeRequired == true && this.loadDataOnce == true) {
                    for(const index in this.data[x].productType) {
                        this.productTypePicklist.push({label: this.data[x].productType[index] , value: this.data[x].productType[index]});
                    }
                }
            }
            this.loadDataOnce = false;
        })
        .catch(error => {
            console.log('error block'+JSON.stringify(error));
        })
    }

    handleNextButtonClick(event) {
        this.showmenuoptionNew = true;
        this.showhomepreviouspage = false;
        if(this.selectedCountry != undefined) {
            this.urlCountry = this.selectedCountry; 
        }
        console.log(this.selectedCountry);
    }

    handleCallPageBackButtonClick(event) {
        this.showmenuoption = event.detail;
    }

    functiontocall(param) {
        if (param == 'onchatwithus') {
            this.onchatwithus();
        }
        if (param == 'oncallwithus') {
            this.oncallwithus();
        }
        if (param == 'onwhatsappwithus') {
            this.onwhatsappwithus();
        }
        if (param == 'onemailtwithus') {
            this.onemailtwithus();
        }
        if (param == 'onsparepartswithus') {
            this.onsparepartswithus();
        }
        if (param == 'onfacebookwithus') {
            this.onfacebookwithus();
        }
        if (param == 'onlinewithus') {
            this.onlinewithus();
        }
        if (param == 'onzalowithus') {
            this.onzalowithus();
        }
    }
}