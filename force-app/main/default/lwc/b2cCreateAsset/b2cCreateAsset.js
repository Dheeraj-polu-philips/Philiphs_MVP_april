import { LightningElement, api, track, wire } from 'lwc';
//import getAccountInfo from '@salesforce/apex/B2C_GetAssetDetails.getAccountInfo';
import getAccount from '@salesforce/apex/B2C_AccountController.getAccount';
import getProdInfo from '@salesforce/apex/B2C_GetAssetDetails.getProdInfo';
import updateCaseInfo from '@salesforce/apex/B2C_GetAssetDetails.updateCaseInfo';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class B2cCreateAsset extends LightningElement {

@api showCreateAsset;
@api recordId;
@api objectApiName;
@api accountId;
assetId;
accountRec;
@track activeSections = ["AssetDetails"];
assetName;
showForm = false;
showSpinner = true;
wrapperData;
registrationDate;
purchaseDate;

connectedCallback() {
    //getAccountInfo({recordId: this.recordId, objectName:this.objectApiName})
    getAccount({recordId: this.recordId, objectApiName:this.objectApiName})
    .then((result)=>{
        //this.accountRec = result;
        this.wrapperData = result;
        this.showForm = true;
        this.showSpinner = false;
        console.log('account rec '+JSON.stringify(this.wrapperData));                        
        this.assetName = this.wrapperData.assetName;
        console.log('assetName '+this.assetName);            
    })
    .catch(err=>{
        console.error(err);
        console.log('error while fetching acc data '+err);
    })
}

handleProductChange(event){
    const productId = event.target.value;
    console.log('prod is rec1 '+JSON.stringify(productId));
    if(productId !== null && productId !== ""){
        getProdInfo({prodId:productId})
        .then((result)=>{
            this.assetName = result;
            console.log('assetName '+this.assetName);
        })
        .catch(err=>{
            console.error(err);
            console.log('error while fetching asset Name '+err);
        })
    }
    

}


 handleSubmit(event) {
     console.log('called asset submit function1');
     //this.showSpinner = true;
        
        event.preventDefault();

        this.showSpinner = true;
        const fields = event.detail.fields;
        fields["Registration_Date__c"]=this.registrationDate;
        fields["PurchaseDate"]=this.purchaseDate;
        this.template.querySelector('lightning-record-edit-form').submit(fields);
        
    }

    handleSuccess(event) {
        console.log('called asset success function');
        this.assetId = event.detail.id;
        updateCaseInfo({recordId: this.recordId, objectName:this.objectApiName, assetPaylodId:this.assetId})
        .then((result)=>{
        console.log('attached to case success fully ');
        this.showSpinner = false;
        this.closeModal();
        this.showSuccessToast();
        })
        .catch(err=>{
            this.showSpinner = true;
            console.error(err);
            console.log('error while attaching asset to case');
        })
       
    }
    
    closeModal(){
        //this.showCreateAccount = false;
        const selectedEvent = new CustomEvent("closeassetwindow", { 
            detail: false
            });
            // Dispatches the event.
            this.dispatchEvent(selectedEvent);
    }
    showSuccessToast(){
        const evt = new ShowToastEvent({
            title: 'Asset is Created',
            message: 'Record ID: ' + this.assetId,
            variant: 'success',
        });
        this.dispatchEvent(evt);
    }

    handleRegChange(event){
        this.registrationDate = event.target.value;
    }

    handlePurchageChange(event){
        this.purchaseDate = event.target.value;
    }
}