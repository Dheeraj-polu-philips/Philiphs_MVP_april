import { LightningElement, api, track, wire } from 'lwc';
import {getObjectInfo, getPicklistValues} from 'lightning/uiObjectInfoApi';
import {createRecord} from 'lightning/uiRecordApi';
import { updateRecord } from "lightning/uiRecordApi";
import SALUTATION_Field from '@salesforce/schema/Account.Salutation';
import PERM_GRANT_FIELD from '@salesforce/schema/Account.Permission_Granted__c';
import LANG_FIELD from '@salesforce/schema/Account.Language__c';
import { getRecordNotifyChange } from "lightning/uiRecordApi";
import assignAccountId from '@salesforce/apex/B2C_AccountController.assignAccountId';
import personAccRecTypeId from '@salesforce/label/c.PersonAccount';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getSaveAddress from '@salesforce/apex/B2C_MulesoftService_Precisely.getSaveAddress';
import ACCOUNT_OBJECT from '@salesforce/schema/Account';
import ID_FIELD from "@salesforce/schema/Account.Id";
import FIRST_FIELD from "@salesforce/schema/Account.FirstName";
import LAST_FIELD from "@salesforce/schema/Account.LastName";
import EMAIL_FIELD from "@salesforce/schema/Account.PersonEmail";
import MOBILE_FIELD from "@salesforce/schema/Account.PersonMobilePhone";
import HOMEPHONE_FIELD from "@salesforce/schema/Account.PersonHomePhone";
import OTHEREMAIL_FIELD from "@salesforce/schema/Account.Other_Email__c";
import PERSONOTHERCOUNTRY_FIELD from "@salesforce/schema/Account.PersonOtherCountryCode";

export default class B2cCreatePersonAccount extends LightningElement {

showAddressInfo=false;
personaccount=true;
@api stremail;
@api recordId;
@api objectApiName;
@api accountId;
@api showCreateAccount = false;

recordUpdated;
@track activeSections = ["customerDetails"];
@track actaddressSec=["addressInformation"];

_salutationList =[];
_permGrantList =[];
langList=[];

showSpinner=false;

accCountryName;
accCountryCode;
savedAddress=[];
pincodesave;
accStateCode;
accApartment;
accCity;
streetAccvalue;
accHouseNo;
accBorough;
@api perGranted;
@api permGrant=(this.perGranted === null || this.perGranted === undefined || this.perGranted === '' )?'Not Asked':this.perGranted;
@api lastName;
@api salutation;
@api lang;
@api phone;
@api firstName;
errorMessage;
@api otherEmail;
@api editAccount = false;
@api homePhone;
@api perOthCntryCode;

 
@wire(getPicklistValues, {
recordTypeId: personAccRecTypeId,
fieldApiName: LANG_FIELD
})

wiredlang({ data }) {
this.langList = data?.values;

}


@wire(getPicklistValues, {
recordTypeId: personAccRecTypeId,
fieldApiName: SALUTATION_Field
})

wiredSalutation({ data }) {
this._salutationList = data?.values;

}

@wire(getPicklistValues, {
    recordTypeId: personAccRecTypeId,
    fieldApiName: PERM_GRANT_FIELD
})
wiredPerGrantList({ data }) {
    this._permGrantList = data?.values;
}

handlelanguage(event) {
    this.lang = event.detail.value;
    
}

handlePermissionGrant(event) {
    this.permGrant = event.detail.value;
    }

phoneValueChange(event){
this.phone = event.target.value;
}

firstNameValueChange(event){
this.firstName = event.target.value;
}

lastNameValueChange(event){
this.lastName = event.target.value;
}

onUserEmailChange(event) {
this.stremail = event.target.value;
}

handleSalutation(event) {
this.salutation = event.detail.value;
}

onOtherEmailChange(event){
    this.otherEmail = event.target.value;
}

homePhoneChange(event){
    this.homePhone = event.target.value;
}

handleAddress(event){
    this.showSpinner=true;
    const address=event.detail;
    this.accCountryName=address.address.countryName;
    this.accCountryCode=address.address.countryCode;
    this.savedAddress=address.address.addressToBeSaved;
    this.pincodesave=address.address.pinCode;
    this.accStateCode=address.address.stateCode;
    this.accCity=address.address.city;
    this.streetAccvalue=address.address.street;
    this.accHouseNo=address.address.houseNo;
    this.accBorough=address.address.borough;
    this.accApartment=address.address.apartmentName;

    if(this.savedAddress.includes('Home Address')){
        this.perOthCntryCode = this.accCountryCode;
    }


    const fields={
    'Salutation':this.salutation,
    'FirstName':this.firstName,
    'LastName':this.lastName,
    'PersonEmail':this.stremail,
    'PersonMobilePhone':this.phone,
    'Permission_Granted__c':this.permGrant,
    'Language__c':this.lang,
    'Other_Email__c':this.otherEmail,
    'PersonHomePhone':this.homePhone,
    'PersonOtherCountryCode':this.perOthCntryCode

    };

    if(this.editAccount == false){
        console.log('Executed if block');
        const recordInput={apiName:'Account',fields};

        createRecord(recordInput)
        .then(account=>{
        this.accountId=account.id;
        this.updateAccountId(this.recordId, this.accountId,this.objectApiName);
        })
        .catch(error=>{
            this.showSpinner=false;
        
        if(!this.lastName){
            this.errorMessage='Account creation failed. Please ensure all required fields are filled correctly';
        }

            else if(error.body.errorCode!=null){
                this.errorMessage=error.body.message;
            }
            else if(error.body.output.errors.length>0){
                this.errorMessage=error.body.output.errors[0].message;
            }
            else{
                this.errorMessage=error.body.message;
            }
        
        const evt = new ShowToastEvent({
            title: 'Error',
            message: this.errorMessage,
            variant: 'error',
        });

        this.dispatchEvent(evt);

        });
    }
    //Updating Existing Account
    else{
          const accFields = {};
          accFields[ID_FIELD.fieldApiName] = this.accountId;
          accFields[FIRST_FIELD.fieldApiName] = this.firstName;
          accFields[LAST_FIELD.fieldApiName] = this.lastName;
          accFields[SALUTATION_Field.fieldApiName] = this.salutation;
          accFields[EMAIL_FIELD.fieldApiName] = this.stremail;
          accFields[MOBILE_FIELD.fieldApiName] = this.phone;
          accFields[PERM_GRANT_FIELD.fieldApiName] = this.permGrant;
          accFields[LANG_FIELD.fieldApiName] = this.lang;
          accFields[OTHEREMAIL_FIELD.fieldApiName] = this.otherEmail;
          accFields[HOMEPHONE_FIELD.fieldApiName] = this.homePhone;

          const recordInput = {
            fields: accFields
          };          
        updateRecord(recordInput)
        .then((record) => {
            this.updateAddress(this.accountId,this.savedAddress,this.accCountryCode,this.pincodesave,this.accStateCode,this.accCity,this.streetAccvalue,this.accHouseNo,this.accBorough,this.accCountryName,this.accApartment);
        })
        .catch(error=>{
         console.log('error in Update Record --> '+JSON.stringify(error));
        this.showSpinner=false;
        
        if(!this.lastName){
            this.errorMessage='Account creation failed. Please ensure all required fields are filled correctly';
        }
    
            else if(error.body.errorCode!=null){
                this.errorMessage=error.body.message;
            }
            else if(error.body.output.errors.length>0){
                this.errorMessage=error.body.output.errors[0].message;
            }
            else{
                this.errorMessage=error.body.message;
            }
        
        const evt = new ShowToastEvent({
            title: 'Error',
            message: this.errorMessage,
            variant: 'error',
        });
    
        this.dispatchEvent(evt);
    
        });

    }


}

updateAccountId(recordId, accountId, objectApiName){

assignAccountId({recordId:recordId, accountId:accountId , objectApiName:objectApiName})
.then(result=>{
   
    this.recordUpdated = result;    

    this.updateAddress(this.accountId,this.savedAddress,this.accCountryCode,this.pincodesave,this.accStateCode,this.accCity,this.streetAccvalue,this.accHouseNo,this.accBorough,this.accCountryName,this.accApartment);

    })
.catch((error) => {
    const evt = new ShowToastEvent({
    title: 'Error',
    message: 'Failed to update case ' + error.body.message,
    variant: 'error',
});
this.showSpinner=false;
this.dispatchEvent(evt);
});

}

updateAddress(accountId,savedAddress,accCountryCode,pincodesave,accStateCode,accCity,streetAccvalue,accHouseNo,accBorough,accCountryName,accApartment){

getSaveAddress({recordId: accountId, addresstobeSaved: savedAddress, accCountryCode: accCountryCode, accPincode: pincodesave, accStateCode: accStateCode, accCity: accCity, accStreet: streetAccvalue, houseNumber: accHouseNo, accBorough: accBorough,countryName: accCountryName,apartmentName:accApartment})
.then(result=>{
    console.log('Executed getSave Address');
    this.recordUpdated = result;
    this.handleClose(event);
    
    })
.catch((err) => {
    this.handleClose(event);
});

}

handleSuccess(event){
getRecordNotifyChange([{ recordId: this.recordId }]);

const evt = new ShowToastEvent({
    title: (this.editAccount == false)?'Account Created':'Account Updated',
    message: (this.editAccount == false)?'Record ID: ' + this.accountId:'Account Updated Successfully!',
    variant: 'success',
});

this.dispatchEvent(evt);
}

//@wire(IsConsoleNavigation) isConsoleNavigation;
handleClose(event){
    this.handleSuccess(event);
    this.showSpinner=false;
    const selectedEvent = new CustomEvent("closemodal", { 
        detail: false
        });
        
        this.dispatchEvent(selectedEvent);  
}

}