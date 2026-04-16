import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { RefreshEvent } from 'lightning/refresh';
import { updateRecord } from 'lightning/uiRecordApi';
import { getPicklistValues, getObjectInfo } from "lightning/uiObjectInfoApi";
import ACCOUNT_OBJECT from '@salesforce/schema/Account';
import COUNTRY_CODE from "@salesforce/schema/Account.ShippingCountryCode";
import STATE_CODE from "@salesforce/schema/Account.ShippingStateCode";
import BusinessAccount from '@salesforce/label/c.Business_Account_RTID';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import getSaveAddress from '@salesforce/apex/B2C_MulesoftService_Precisely.getSaveAddress';
import mulesoftResponse from '@salesforce/apex/B2C_MulesoftService_Precisely.mulesoftResponse';
import autoCompleteResponse from '@salesforce/apex/B2C_MulesoftService_Precisely.autoCompleteResponse';
import createErrorLog from '@salesforce/apex/B2C_MulesoftService_Precisely.createErrorLog';
import getapartment from '@salesforce/label/c.B2C_Enable_Apartment';

export default class B2C_AutocompleteAddressonAccount extends LightningElement {

    @api recordId;
    @api error;
    errmsginapex;
    source;
    msgBody;
    showError=false;
    showStreetError=false;
    maxLen = 50;
    

     //JS
    isBrazil = false;
    isUSA = false;
    isCountryFilled = true;   
    accCountryName='';
    groupOneValues = [];
    countrycodeoptions;
    statecodeoptions;
    suggestedStreet;
    selectedStreet;
    countryPincode;
    isPersonAccount;
    suggestedCities;
    selectedCities; 
    backaccPincode;  
    iscitysearch = false; 
    pincodesave='';
    streetAccvalue='';
    addressValues ='';
    deselectaddressValue='2';

    //UI
    accCountryCode = '';
    accPincode = '';
    accStateCode = '';
    accCity = '';
    accStreetvalue = '';
    accHouseNo = '';
    accBorough = '';
    accApartment = '';
    isLoading;
    isLoadingCity;
    isLoadingStreet;
    AddresstobeSaved=[];  
    accDPS;
    @api editAccount;
    
    @api fromcase;
    spinnerForCase=true;
    
    get options() {
        if (this.isPersonAccount == true) {
            return [
                { label: 'Home Address', value: 'Home Address' },
                { label: 'Mailing Address', value: 'Mailing Address' },
                { label: 'Billing Address', value: 'Billing Address' },
                { label: 'Shipping Address', value: 'Shipping Address' },
                { label: 'Alternate Address', value: 'Alternate Address' },
            ];
        }
        else if (this.fromcase==true){  //added by anshuman for creating account from case
            return [
                { label: 'Home Address', value: 'Home Address' },
                { label: 'Mailing Address', value: 'Mailing Address' },
                { label: 'Billing Address', value: 'Billing Address' },
                { label: 'Shipping Address', value: 'Shipping Address' },
                { label: 'Alternate Address', value: 'Alternate Address' },
            ];
        }
        else {
            return [
                { label: 'Billing Address', value: 'Billing Address' },
                { label: 'Shipping Address', value: 'Shipping Address' },
            ];
        }
    }

    handlegroupOneChange(event) {
        this.groupOneValues = event.detail.value;
        this.AddresstobeSaved = this.groupOneValues.join(',');  
        if(this.groupOneValues.length == [] ) {
            this.deselectaddressValue = '2'; 
        }    else{
            this.deselectaddressValue = '';
        }  
    }
    
    
    @wire(getRecord, { recordId: '$recordId', fields: ['Account.RecordType.Name'] })
    getPersonAccRecord({ data, error }) {
        if (data) {
            let recordTypeDetails = data.fields['RecordType'];
            if (recordTypeDetails.displayValue == 'Person Account') {
                this.isPersonAccount = true;
            }
            else {
                this.isPersonAccount = false;
            }
        }        
    }
    

    @wire(getPicklistValues, { recordTypeId: BusinessAccount, fieldApiName: COUNTRY_CODE })
    propertyOrFunctionOne({ error, data }) {
        if (data) {
            this.countrycodeoptions = data.values;
            this.error = undefined;

        } else if (error) {
            this.error = error;
        }        
    }

    @wire(getPicklistValues, { recordTypeId: BusinessAccount, fieldApiName: STATE_CODE })
    propertyOrFunctionTwo({ error, data }) {
        if (data) {
            this.statecodeoptions = data.values;
            this.error = undefined;

        } else if (error) {
            this.error = error;
        }
    }

    connectedCallback(){
        if(this.recordId == undefined || this.editAccount == true){
            this.fromcase = true;
        }else{
            this.fromcase = false;
        }
    }

    gethouseNumber(event) {
        this.showStreetError =false;
        this.showError = false;
        let Validation = event.target.value;        
        let sumofhNum = Validation.length;
        let sumofStrt = this.accStreetvalue.length; 
        let sumofhNumStrt = sumofhNum + sumofStrt;

        if( this.accStreetvalue.length >= 255 || sumofhNumStrt >= 255){
            this.showStreetError =true;
        }else if(Validation.length >= this.maxLen){ 
            this.showError = true;
        }
       else{
        this.showError = false;
        this.showStreetError =false;
       }        
        this.accHouseNo = event.target.value; 
    }
    
    getAppartment(event){
        this.showStreetError =false;
        this.showError = false;
        this.showApptError =false;
       
        let Validation = event.target.value;        
        let sumofhNum = Validation.length;
        let sumofStrt = this.accStreetvalue.length; 
        let sumofhNumStrt = sumofhNum + sumofStrt + this.accHouseNo.length;

        if( this.accStreetvalue.length >= 255 || sumofhNumStrt >= 255 || this.accHouseNo.length >= 255){
            this.showStreetError =true;
            this.showError =true;
            this.showApptError = true;
        }else if(Validation.length >= this.maxApt){ 
            this.showApptError = true;
        }
       else{
        this.showError = false;
        this.showStreetError =false;
        this.showApptError =false;
       }        
        this.accApartment = event.target.value;
        console.log('accApartment'+this.accApartment);
    }

    getaccStateCode(event){
        this.accStateCode = event.target.value;
    }

    getcountrycode(event) {
        this.accCountryCode = event.target.value;
        this.accPincode = '';
        this.accDPS = '';
        this.accCountryName = '';
        this.countryPincode = '';
        this.accCity = '';2
        this.accStreetvalue = '';
        this.accHouseNo = '';
        this.accBorough = '';
        this.accApartment = '';
            console.log("apartment",getapartment);   
        if (this.accCountryCode == 'BR') {
            this.isBrazil = true;
            this.isUSA = false;
        }
        else if(this.accCountryCode == 'US' && getapartment == 'True'){
            console.log("apartment",getapartment);   
            console.log('US-ISO',this.accCountryCode);
            this.isBrazil = false;
            this.isUSA = true;
        }
        else if(this.accCountryCode != 'BR' && this.accCountryCode != 'US') {
            this.accDPS = '';
            this.isBrazil = false;
            this.isUSA = false;
        }
        for (var i = 1; i <= this.countrycodeoptions.length; i++) {
            if (this.countrycodeoptions[i - 1].value == event.target.value) {
                this.accCountryName = this.countrycodeoptions[i - 1].label;
            }
        }
        this.isCountryFilled = false;
    }

    getaccPincode(event) {
        this.accPincode = event.target.value;
    }

    getaccBorough(event) {
        this.accBorough = event.target.value;
    }

    getaccDPS(event) {
        this.accDPS = event.target.value;
    }

    handleCityOptionClick(event) {
        this.selectedCities = event.currentTarget?.dataset?.name;
        this.template.querySelector('.slds-combobox.slds-dropdown-trigger_click')?.classList.remove('slds-is-open');
        const selectedEvent = new CustomEvent('objectselected', { detail: this.selectedCities });
        this.accCity = this.selectedCities;
        this.dispatchEvent(selectedEvent);
    }

    handleOptionClick(event) {
        this.selectedStreet = event.currentTarget?.dataset?.name;
        this.template.querySelector('.slds-combobox.slds-dropdown-trigger.slds-dropdown-trigger_click')?.classList.remove('slds-is-open');
        const selectedEvent = new CustomEvent('objectselected', { detail: this.selectedStreet });
        this.accStreetvalue = this.selectedStreet;
        this.dispatchEvent(selectedEvent);
    }

    handleEnterKey(event) {
        if (event.keyCode === 13) {
            let pinCode = event.target.value;
            
            if (event.target.value.indexOf(' ') >= 0) {
                this.accPincode = pinCode.replaceAll(' ', '');
            } else {
                this.accPincode = pinCode;
            }
            this.accStreetvalue = '';
            if (this.accPincode.length >= 4) {
                this.isLoading = true;
                this.handleautopopulatefrommule();
            }
        }
    }

    handleonblur(event) {        
        if((this.accPincode == event.target.value )){ // ||  (this.accPincode == event.target.value && this.accCity != '')
            console.log("Donot make a callout!");
        }else{
            this.accPincode = event.target.value;       
            if(this.accPincode.length !== 0){
                console.log("Ths is not empty sitring!");
                
                let pinCode = event.target.value;

                if (event.target.value.indexOf(' ') >= 0) {
                    this.backaccPincode = pinCode.replaceAll(' ', '');
                } else {
                    this.backaccPincode = pinCode;
                }
                this.accStreetvalue = '';
                this.accStateCode = '';
                this.accCity = '';

                //Updated if condition to include Ireland by Nithin US-4009760
                //
                if ((this.accCountryCode == 'IE' && this.backaccPincode.length >= 3) ||
                    (this.accCountryCode != 'IE' && this.backaccPincode.length >= 4 ) && this.accStateCode == '' && this.accCity == '') {
                    this.isLoading = true;
                    this.handleautopopulatefrommule();
                }
            } 
        }       
    }

    handleonblurBR(event) {
        this.accDPS = event.target.value;
         
        if(this.accPincode.length !== 0 && this.accDPS.length !== 0){
            console.log("This is not empty string!");       

            if (this.accPincode.indexOf(' ') >= 0) {
                this.backaccPincode = this.accPincode.replaceAll(' ', '');
            } else {
                this.backaccPincode = this.accPincode;
            }
        this.isLoading = true;
        this.handleautopopulatefrommule();
        } 
    }

    getaccCityvalue(event) {
        this.isLoadingCity = true;
        this.accStreetvalue = '';
        this.accCity = event.target.value;

        if (this.accDPS != undefined) {
            this.countryPincode = this.backaccPincode + this.accDPS;
        } else {
            this.countryPincode = this.backaccPincode;
        }
        this.iscitysearch = true;
        autoCompleteResponse({ AccCountryName: this.accCountryName, AccPostalCode: this.countryPincode, searchInput: '', recordId: this.recordId, AccCity: this.accCity, AccStreet: this.accStreetvalue , iscitysearch:this.iscitysearch })
            .then(data => {
                let set = new Set(data);
                this.suggestedCities = [...set.keys()];

                //.slds-dropdown-trigger
                if (this.suggestedCities.length) {
                    this.template.querySelector('.slds-combobox.slds-dropdown-trigger_click')?.classList.add('slds-is-open');
                    this.template.querySelector('.slds-combobox.slds-dropdown-trigger_click')?.focus();
                }
                else {
                    this.template.querySelector('.slds-combobox.slds-dropdown-trigger_click')?.classList.remove('slds-is-open');
                    const selectedEvent = new CustomEvent('objectselected', { detail: this.suggestedCities });
                    this.dispatchEvent(selectedEvent);
                }
                this.isLoadingCity = false;
            })
            .catch(error => {
                console.log('error', error);
                this.errmsginapex = error.body.message;     
                this.source = 'B2C_MulesoftService_Precisely';
                this.msgBody = 'B2C_MulesoftService_Precisely.autoCompleteResponse';   
                this.handlesaveErrorlog(); 
                this.isLoadingCity = false;
            });
    }

    getaccStreetvalue(event) {
        this.isLoadingStreet = true;
        this.showStreetError =false;
        
        this.suggestedCities = '';        

        let Validation = event.target.value;
        let sumofhNum = this.accHouseNo.length;
        let sumofStrt = Validation.length;
        let sumofhNumStrt = sumofhNum + sumofStrt;

        if(Validation.length >= 255 || sumofhNumStrt >= 255){
            this.showStreetError = true;
        } /*else if(sumofhNum >= this.maxLen){ 
            this.showError = true;
        }*/else{
            this.showStreetError = false;
        }        
        this.accStreetvalue = event.target.value;

        this.iscitysearch = false;
        if (this.accDPS != undefined) {
            this.countryPincode = this.backaccPincode + this.accDPS;
        } else {
            this.countryPincode = this.backaccPincode;
        }

        autoCompleteResponse({ AccCountryName: this.accCountryName, AccPostalCode: this.countryPincode, searchInput: '', recordId: this.recordId, AccCity: this.accCity, AccStreet: this.accStreetvalue , iscitysearch: this.iscitysearch})
            .then(data => {
                let set = new Set(data);
                this.suggestedStreet = [...set.keys()];

                if (this.suggestedStreet.length) {
                    this.template.querySelector('.slds-combobox.slds-dropdown-trigger.slds-dropdown-trigger_click ')?.classList.add('slds-is-open');
                    this.template.querySelector('.slds-combobox.slds-dropdown-trigger.slds-dropdown-trigger_click ')?.focus();
                }
                else {
                    this.template.querySelector('.slds-combobox.slds-dropdown-trigger.slds-dropdown-trigger_click')?.classList.remove('slds-is-open');
                    const selectedEvent = new CustomEvent('objectselected', { detail: this.suggestedStreet });
                    this.dispatchEvent(selectedEvent);
                }
                this.isLoadingStreet = false;
            })
            .catch(error => {
                console.log('error', error);
                this.errmsginapex = error.body.message;     
                this.source = 'B2C_MulesoftService_Precisely';
                this.msgBody = 'B2C_MulesoftService_Precisely.autoCompleteResponse';   
                this.handlesaveErrorlog(); 
                this.isLoadingStreet = false;
            });
    }

    handleautopopulatefrommule() {
        if (this.accDPS != undefined) {
            this.countryPincode = this.backaccPincode + this.accDPS;
        } else {
            this.countryPincode = this.backaccPincode;
        }
        mulesoftResponse({ AccCountryName: this.accCountryName, AccPostalCode: this.countryPincode, searchInput: '', recordId: this.recordId, AccCity: this.accCity, AccStreet: this.accStreetvalue })
            .then(data => {
               
                if(data.length == 0 || data == null || data == [] || data == undefined){
                    this.isLoading = false;
                }
                
                if(data.length != 0 && data.length != []){ 
                    /*Added if-else block to handle Ireland state code population by Nithin US-4009760
                    Need to consider region field for Ireland as state field */
                   if(this.accCountryCode == 'IE'){
                        for (var i = 1; i <= this.statecodeoptions.length; i++) {
                            if (this.statecodeoptions[i - 1].label.toLowerCase() == data[0].region.split('.')[1]?.trim().toLowerCase() ||
                                this.statecodeoptions[i - 1].value.toLowerCase() == data[0].region.split('.')[1]?.trim().toLowerCase() ) {                       
                                this.accStateCode = this.statecodeoptions[i - 1].value;                        
                            }
                        }
                    }
                   else if(this.accCountryCode != 'IE'){
                        for (var i = 1; i <= this.statecodeoptions.length; i++) {
                            if (this.statecodeoptions[i - 1].label.toLowerCase() == data[0].state.toLowerCase() ||
                                this.statecodeoptions[i - 1].value.toLowerCase() == data[0].state.toLowerCase()) {                       
                                this.accStateCode = this.statecodeoptions[i - 1].value;                        
                            }
                        }
                    }                 
                    
                    //Added toLowerCase() method to fix the issue of the state not getting populated
                    if ((this.accCountryName == 'KOR' || this.accCountryName == 'Korea, Republic of' || this.accCountryName == 'Korea(South)')) {
                        this.accStateCode = 'PD';
                    } else  if ((this.accCountryName == 'BE' || this.accCountryName == 'Belgium') && data[0].state.toLowerCase() == 'Limburg'.toLowerCase()) {
                        this.accStateCode = 'VLI';
                    }
                    else if ((this.accCountryName == 'NL' || this.accCountryName == 'Netherlands') && data[0].state.toLowerCase() == 'Limburg'.toLowerCase()) {
                        this.accStateCode = 'LI';
                    }
                    console.log('accStateCode ===='+this.accStateCode);
                    if (this.accCountryName == 'JPN' || this.accCountryName == 'Japan') {
                        this.accCity = data[0].region;
                        this.accStreetvalue = data[0].city;
                    }else {
                        this.accCity = data[0].city;
                        this.accStreetvalue = data[0].street;
                    }
                    
                  //  this.accCity = data[0].city;
                  //  this.accStreetvalue = data[0].street;
                    this.groupOneValues = 'Home Address';  
                    this.isLoading = false;
                }
            })
            .catch(error => {
                console.log('error', error); 
                this.errmsginapex = error.body.message;     
                this.source = 'B2C_MulesoftService_Precisely';
                this.msgBody = 'B2C_MulesoftService_Precisely.mulesoftResponse';   
                this.handlesaveErrorlog();              
                this.isLoading = false;
                this.handleBlank();
            });
        

    }
    
    handleSubmit(event) {
       
        console.log('showStreetError',this.showStreetError);
        console.log('showError',this.showError);
        console.log('accApartment',this.accApartment);
        event.preventDefault(); 
        // stop the form from submitting
        const fields = event.detail.fields;
        fields.ShippingCountryCode = '';
        fields.ShippingStateCode = '';

        this.isLoading = true;
        // let streetAccvalue='';
        if (this.selectedStreet != undefined) {
            this.streetAccvalue = this.selectedStreet;
        }
        else {
            this.streetAccvalue = this.accStreetvalue;
        }
        if(this.accCountryCode == 'BR' && this.backaccPincode != undefined && this.accDPS != undefined){
            this.pincodesave = this.backaccPincode + this.accDPS;
        }else{
            this.pincodesave = this.accPincode
        }
        if( (this.AddresstobeSaved.length == 0 && this.deselectaddressValue != '') && this.isPersonAccount == true ) {
            this.AddresstobeSaved = this.groupOneValues;                 
        }
        if(this.showStreetError == false && this.showError == false){
            getSaveAddress({ recordId: this.recordId, addresstobeSaved: this.AddresstobeSaved, accCountryCode: this.accCountryCode, accPincode: this.pincodesave, 
                            accStateCode: this.accStateCode, accCity: this.accCity, accStreet: this.streetAccvalue, houseNumber: this.accHouseNo, accBorough: this.accBorough ,     
                            countryName: this.accCountryName, apartmentName: this.accApartment})
            .then(data => {                
                if (data) {
                    this.dispatchEvent(new CustomEvent(
                        'recieveDataFromLwc',
                        {
                            detail: { recId: 'Successfully validated' },
                            bubbles: true,
                            composed: true
                        }
                    ));  
                    
                    if (data && this.fromcase == false && this.recordId != undefined) {
                        // Refresh Account Detail Page
                        updateRecord({ fields: { Id: this.recordId }})
                   }
                    this.accCountryCode = '';
                    this.accPincode = '';
                    this.handleBlank();
                }
                if (!data) {
                    this.dispatchEvent(new CustomEvent(
                        'recieveDataFromLwc',
                        {
                            detail: { recId: 'Please select atleast one Address' },
                            bubbles: true,
                            composed: true
                        }
                    ));                            
                    
                }
               
            })
            .catch(error => {
                console.log('error', error);
                this.errmsginapex = error.body.message;     
                this.source = 'B2C_MulesoftService_Precisely';
                this.msgBody = 'B2C_MulesoftService_Precisely.getSaveAddress';   
                
                let errorMsg;
                if(error.body.message.includes('Please enter the Township/Borough/Municipality:')){
                    errorMsg = 'Please enter the Township/Borough/Municipality';
                }else if(error.body.message.includes('AddresstobeSaved')){
                    errorMsg = 'Select at least one address type checkbox to save the address.';
                }
                else {
                    errorMsg = error.body.message;
                    this.handlesaveErrorlog(); 
                }
                this.dispatchEvent(new CustomEvent(
                    'recieveDataFromLwc',
                    {
                        detail: { recId: errorMsg},
                        bubbles: true,
                        composed: true
                    }
                ));  
                
            });
        }
        else{
            console.log('Error:House Number and Street value cannot exceed more than 255 characters.');
        }
            this.isLoading = false;
    }

    handlesaveErrorlog() {
        createErrorLog({source :this.source, msgBody:this.msgBody, errStatus:'New', errDesc: this.errmsginapex})
        .then(data => {
            console.log('inserted errorlog');
        })
        .catch(error => {
            console.log('error', error); 
        });        
    }

    handleBlank() {
        this.accStateCode = '';
        this.accCity = '';
        this.accStreetvalue = '';
        this.accBorough = '';
        this.accHouseNo = '';
        this.accApartment = '';
        this.groupOneValues = [];
        this.AddresstobeSaved = [];
    }    

    handlefocusout(){
        this.suggestedStreet = [];
        this.template.querySelector('.slds-combobox.slds-dropdown-trigger.slds-dropdown-trigger_click')?.classList.remove('slds-is-open');
        const selectedEvent = new CustomEvent('objectselected', { detail: this.suggestedStreet });
        this.dispatchEvent(selectedEvent);        
    }

    handlecreateaccount(event){    
       // this.showError=false;
      
        this.isLoading = true;
        // let streetAccvalue='';
         if (this.selectedStreet != undefined) {
             this.streetAccvalue = this.selectedStreet;
         }
         else {
             this.streetAccvalue = this.accStreetvalue;
         }
         
         if(this.accCountryCode == 'BR'){
             this.pincodesave = this.backaccPincode + this.accDPS;
         }else{
             this.pincodesave = this.accPincode
         }
         if(this.AddresstobeSaved.length == 0 &&  this.fromcase == true && this.deselectaddressValue != ''){                
            this.AddresstobeSaved = this.groupOneValues;
        }

        if(this.showStreetError == false && this.showError == false){  
       
            const address={'addressToBeSaved':this.AddresstobeSaved,
                    'countryName' : this.accCountryName,
                    'countryCode':  this.accCountryCode,
                    'pinCode':this.pincodesave,
                    'stateCode':this.accStateCode,
                    'city':this.accCity,
                    'street':this.streetAccvalue,
                    'houseNo':this.accHouseNo,
                    'borough':this.accBorough,
                    'addressSpinner':this.spinnerForCase,
                    'apartmentName': this.accApartment};
            

                // Creates the event with the data.
                const selectedEvent = new CustomEvent("sendcreateaccvalues", {
                detail: {address}
                });

                // Dispatches the event.
                this.dispatchEvent(selectedEvent);  
                this.isLoading = false;
                this.closeModal(event);
            }
            else{
                this.isLoading = false;
                    console.log('Error:House Number and Street value cannot exceed more than 255 characters.');
            }
    }
    
    closeModal(event){
        //this.showCreateAccount = false;
        console.log('in close modal @@@');
        const selectedEvent = new CustomEvent("closemodal", { 
            detail: false
            });
            // Dispatches the event.
            this.dispatchEvent(selectedEvent);
    }
   
}