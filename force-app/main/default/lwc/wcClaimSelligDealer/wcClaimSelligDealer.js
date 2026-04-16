import { LightningElement ,track,api,wire} from 'lwc';
import fetchClaimer1 from "@salesforce/apex/WC_claimscreen_utlityClass.fetchClaimer1";
import CLAIM_OBJECT from '@salesforce/schema/WC_Claim__c';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
// import Selling_Dealer_Ship_to from '@salesforce/label/c.Selling_Dealer_Ship_to';
import fetchCountry from "@salesforce/apex/WC_claimscreen_utlityClass.fetchCountry";


export default class WcClaimSelligDealer extends LightningElement {
   
    @api editClaim;
    @api sellingDealer;
    @api shiptolabel;
    @track lookupError = false;
     
    sellingdealer ={
        ShipToSAP : '',
        ShipToSAP1 : '',
        ShipToId : '',
        ShipToName : '',
        ShipToAddress : '',
        ShipToZipCode : '',
        ShipToCity : '',
        ShipToCountry : '',
        SoldToName : '',
        SoldToAddress : '',
        SoldToZipCode : '',
        SoldToCity : '',
        SoldToCountry : '',
        SoldToId : '',
        SoldToSAP : ''
    }
    label ={
        ShipToSAP : '',
        ShipToName : '',
        ShipToAddress : '',
        ShipToZipCode : '',
        ShipToCity : '',
        ShipToCountry : '',
        SoldToName : '',
        SoldToAddress : '',
        SoldToZipCode : '',
        SoldToCity : '',
        SoldToCountry : '',
        SoldToSAP : ''
    }
    @wire(getObjectInfo, { objectApiName: CLAIM_OBJECT })
    claimInfo({ data, error }) {
        if (data){
            this.label = {
                // Selling_Dealer_Ship_to: Selling_Dealer_Ship_to,
                ShipToSAP : data.fields.WC_Selling_Dealer_Ship_To_Identification__c.label,
                ShipToName : data.fields.WC_Selling_Dealer_Ship_To_Name__c.label,
                ShipToAddress : data.fields.WC_Selling_Dealer_Ship_To_Address__c.label,
                ShipToZipCode : data.fields.WC_Selling_Dealer_Ship_To_Zip_Code__c.label,
                ShipToCity : data.fields.WC_Selling_Dealer_Ship_To_City__c.label,
                ShipToCountry : data.fields.WC_Selling_Dealer_Ship_To_Country__c.label,

                SoldToName : data.fields.WC_Selling_Dealer_Sold_To_Name__c.label,
                SoldToAddress : data.fields.WC_Selling_Dealer_Sold_To_Address__c.label,
                SoldToZipCode : data.fields.WC_Selling_Dealer_Sold_To_Zip_Code__c.label,
                SoldToCity : data.fields.WC_Selling_Dealer_Sold_To_City__c.label,
                SoldToCountry : data.fields.WC_Selling_Dealer_Sold_To_Country__c.label,
                SoldToSAP : data.fields.WC_Selling_Dealer_Sold_To_Identification__c.label
            };
        }
    }
    


    ispicklist = true;
    showDropDown = false;
    isDisabled = false;
    searchResults = false;
    // shipToAccountList =[];
    // @api shipToAccountList;
    dropDownShipTo =[];
    @track name;

    // @api countryOptions;
    @track countryOptions =[];
    fetchCountry() {
        // this.isLoading = true;
        fetchCountry()
            .then(result => {
                let options = result.map(option => ({
                    label: option.label,
                    value: option.value
                }));
                this.countryOptions = options;
            })

    }
 

    connectedCallback(){
        // this.isLoading = true;
        this.fetchCountry();

        if(this.editClaim!=null){
            this.sellingdealer.ShipToSAP1 = this.editClaim.WC_Selling_Dealer_Ship_To_Identification__c;
            this.sellingdealer.ShipToSAP = this.editClaim.WC_Selling_Dealer_Ship_To_Identification__c;
            this.sellingdealer.ShipToName = this.editClaim.WC_Selling_Dealer_Ship_To_Name__c;
            this.name = this.editClaim.WC_Selling_Dealer_Ship_To_Name__c;
            this.sellingdealer.ShipToAddress = this.editClaim.WC_Selling_Dealer_Ship_To_Address__c;
            this.sellingdealer.ShipToZipCode = this.editClaim.WC_Selling_Dealer_Ship_To_Zip_Code__c;
            this.sellingdealer.ShipToCity =this.editClaim.WC_Selling_Dealer_Ship_To_City__c;
            this.sellingdealer.ShipToCountry = this.editClaim.WC_Selling_Dealer_Ship_To_Country__c;

            this.sellingdealer.SoldToName = this.editClaim.WC_Selling_Dealer_Sold_To_Name__c;
            this.sellingdealer.SoldToAddress = this.editClaim.WC_Selling_Dealer_Sold_To_Address__c;
            this.sellingdealer.SoldToZipCode = this.editClaim.WC_Selling_Dealer_Sold_To_Name__c;
            this.sellingdealer.SoldToCity =this.editClaim.WC_Selling_Dealer_Sold_To_City__c;
            this.sellingdealer.SoldToCountry = this.editClaim.WC_Selling_Dealer_Sold_To_Country__c;
            this.sellingdealer.SoldToSAP = this.editClaim.WC_Selling_Dealer_Sold_To_Identification__c;
            
            console.log('## Edit claim this.sellingdealer.ShipToSAP1==>'+this.sellingdealer.ShipToSAP1);
            this.fetchClaimer(this.sellingdealer.ShipToSAP1, 'edit');
            
        }
    }
   
    handleMouseout(){
        this.showDropDown = false;
    }
    fetchClaimer(input,method) {
        fetchClaimer1({ searchKey: input })
            .then(result => {
                this.dropDownShipTo = result;
                if(method == 'edit'){
                    this.isDisabled = this.dropDownShipTo.length != 0 && this.sellingdealer.ShipToSAP1 != null;
                }
                // return result;
                // this.isLoading = false;
            })
            .catch(error => {
                console.error('Error fetching data:', error);
            });

    }

    
    search(event) {
        const input = event.detail.value.toLowerCase();
        if(input.length > 0){
            this.fetchClaimer(input,'fetch');
        }
        
        
        this.showDropDown = true;
        this.searchResults = true;
        this.isDisabled = false;
        this.sellingdealer.ShipToSAP1 = '';
        this.sellingdealer.ShipToId = '';
        this.sellingdealer.SoldToName = '';
        this.sellingdealer.SoldToAddress = '';
        this.sellingdealer.SoldToZipCode = '';
        this.sellingdealer.SoldToCity ='';
        this.sellingdealer.SoldToCountry = '';
        this.sellingdealer.SoldToId = '';
        this.sellingdealer.SoldToSAP = '';
        this.sellingdealer.ShipToName = '';
        this.name = '';
        this.sellingdealer.ShipToAddress = '';
        this.sellingdealer.ShipToZipCode = '';
        this.sellingdealer.ShipToCity ='';
        this.sellingdealer.ShipToCountry = '';
        this.ispicklist = true;
        this.callParent(this.sellingdealer);
    }
    selectSearchResult(event) {
        const selectedValue = event.currentTarget.dataset.value;
        this.sellingdealer.ShipToSAP ='';
        const selectedSearchResult = this.dropDownShipTo.find(
            (claimer) => claimer.Id == selectedValue || claimer.WC_Ship_To_Partner__r.Name == selectedValue
        );
       
        this.sellingdealer.ShipToSAP = selectedSearchResult.WC_Ship_To_Partner__r.WC_SAP_Identification__c;
        this.sellingdealer.ShipToSAP1 = selectedSearchResult.WC_Ship_To_Partner__r.WC_SAP_Identification__c;
        this.sellingdealer.ShipToId = selectedSearchResult.WC_Ship_To_Partner__c;
        this.sellingdealer.ShipToName = selectedSearchResult.WC_Ship_To_Partner__r.Name;
        this.name = selectedSearchResult.WC_Ship_To_Partner__r.Name;
        this.sellingdealer.ShipToAddress = selectedSearchResult.WC_Ship_To_Partner__r.WC_Home_Address__c.street;
        this.sellingdealer.ShipToZipCode = selectedSearchResult.WC_Ship_To_Partner__r.WC_Home_Address__c.postalCode;
        this.sellingdealer.ShipToCity =selectedSearchResult.WC_Ship_To_Partner__r.WC_Home_Address__c.city;
        this.sellingdealer.ShipToCountry = selectedSearchResult.WC_Ship_To_Partner__r.WC_Home_Address__c.countryCode;

        if(selectedSearchResult.WC_Customer__c !=null){
            this.sellingdealer.SoldToName = selectedSearchResult.WC_Customer__r.Name;
            this.sellingdealer.SoldToAddress = selectedSearchResult.WC_Customer__r.WC_Home_Address__c.street;
            this.sellingdealer.SoldToZipCode = selectedSearchResult.WC_Customer__r.WC_Home_Address__c.postalCode;
            this.sellingdealer.SoldToCity =selectedSearchResult.WC_Customer__r.WC_Home_Address__c.city;
            this.sellingdealer.SoldToCountry = selectedSearchResult.WC_Customer__r.WC_Home_Address__c.countryCode;
            this.sellingdealer.SoldToId = selectedSearchResult.WC_Customer__c;
            this.sellingdealer.SoldToSAP = selectedSearchResult.WC_Customer__r.WC_SAP_Identification__c;
            console.log('## this.sellingdealer inside==> '+JSON.stringify(this.sellingdealer));
            this.callParent(this.sellingdealer);
        }
        console.log('## this.sellingdealer==> '+JSON.stringify(this.sellingdealer));
        console.log('## this.sellingdealer==> this.name'+this.name);
        
        this.showDropDown = false;
        this.searchResults = false;
        this.isDisabled = true;
        this.ispicklist = false;
        // this.lookupError = false;
        this.callParent(this.sellingdealer);
        
    }
    handleFieldChange(event){
        const fieldName = event.target.name;
        const fieldValue = event.target.value;
        
        this.sellingdealer= {
            ...this.sellingdealer, 
            [fieldName]: fieldValue 
        };
        this.callParent(this.sellingdealer);
    }
    callParent(sellingdealer) {
        const oEvent = new CustomEvent('sellingdealerinfo',
        {
            'detail': { Info: sellingdealer }
        }
        );
        this.dispatchEvent(oEvent);
    }
}