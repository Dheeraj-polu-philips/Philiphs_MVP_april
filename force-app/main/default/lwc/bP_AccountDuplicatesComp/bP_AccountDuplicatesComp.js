import { LightningElement, api, track, wire} from 'lwc';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { CloseActionScreenEvent } from 'lightning/actions';
import getDuplicateAccounts from '@salesforce/apex/BP_AccountMergeService.getDuplicateAccounts';
import checkUserAccess from '@salesforce/apex/BP_AccountMergeService.checkUserAccess';
import getAccountDetails from '@salesforce/apex/BP_AccountMergeService.getAccountDetails';
import upsertAccountDetails from '@salesforce/apex/BP_AccountMergeService.upsertAccountDetails';

export default class BP_AccountDuplicatesComp extends LightningElement {    
    @api recordId;
    @api objectAPIName = 'Account';
    @track noRecordsFound = false;         
    @track isLoaded = false;
    @track isShowModal = false;
    @track dupAccMessage;
    @track accountList;
    @track noRecordsFound = false;
    @track errorMessage;
    @track showMergeButton = false;
    @track openMergeAccountModal = false;
    @track showMergeAccountButtons = false;
    @track isMergeAggred = false;
    @track selectedRadioRecord;
    @api objectApiName; 
    @api secAccId;    
    @api priAccId;
    @track priaccountName;  
    @track secaccountName;  
    @track priaccountPowerCervId;  
    @track secaccountPowerCervId;  
    @track updatePowercervid;      
    @track istooglechecked = true;
    @track openconfirmationModal = false;
    @track openconfirmationModalButtons = false;
    @track errorMessage;
    @track userHasAccess;    
    @track userHasAccessTemp;    
    @track isanyerror = false;    
    activeSections = ['SecondaryAccountDetails' , 'PrimaryAccountDetails'];
              
    @wire (getDuplicateAccounts, {recordId:'$recordId', objectName:'$objectAPIName'})     
    wiredAccounts({data,error}){            
        if (data) {
            this.isLoaded = true;
            let nameUrl;                                                
            this.accountList = data.dupAccounts.map(row => { 
                nameUrl = `/${row.Id}`;
                return {...row , nameUrl} 
            });
            this.dupAccMessage = data.Message;               
            if(data.listCount == 0 ){
                this.noRecordsFound = true;
            }            
            this.error = '';
        } 
        else if (error) {                     
            this.isLoaded = true;
            let message = "Unknown error";
            if (Array.isArray(error.body)) {
                message = error.body.map((e) => e.message).join(", ");
            } else if (typeof error.body.message === "string") {
                message = error.body.message;
            }
            this.errorMessage = message;
            this.noRecordsFound = false;
            this.accountList = '';
            this.error = true;
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Error loading in Duplicate Accounts",
                    message,
                    variant: "error",
                }),
            );
        }                
    }       
           
    handleRadioSelect(event) {        
        this.selectedRadioRecord = '';
        let selectedRadioRows = this.template.querySelectorAll('lightning-input[data-name="radio"]');
        selectedRadioRows.forEach(currentItem => {
            if (currentItem.type === 'radio' && currentItem.checked) {
                this.selectedRadioRecord = currentItem.value;
            }
        })                                
        this.showMergeButton = true;        
    }    

    handleAccountMerge(){        
        this.isLoaded = false;
        this.showMergeButton = false;          
        this.openMergeAccountModal = true;  
        this.openconfirmationModal = false;      
        this.secAccId = this.recordId;
        this.priAccId = this.selectedRadioRecord;        
        this.checkUserEditAccess(this.secAccId);
    }
    
    checkUserEditAccess(secid){        
        checkUserAccess({ recordid:secid })  
        .then((result) => {          
            this.userHasAccess = result.userHasAccess;    
            this.errorMessage = result.errorMessage;  
            this.showMergeAccountButtons = result.userHasAccess;                               
            this.error = undefined;  
        })  
        .catch((error) => {  
            this.error = error;                          
        });
        this.isLoaded = true;
    }

    showModalBox() {  
        this.isShowModal = true;
        this.openMergeAccountModal = false;
        this.showMergeButton = false;        
        this.showMergeAccountButtons = false;
        this.openconfirmationModalButtons = false;   
        this.isMergeAggred = false;     
        this.openconfirmationModal = false;
    }

    hideModalBox() {  
        this.isShowModal = false;  
        this.showMergeButton = false;
        this.openMergeAccountModal = false;
        this.showMergeAccountButtons = false;
        this.openconfirmationModalButtons = false;        
        this.isMergeAggred = false;     
        this.openconfirmationModal = false;
    }

    handleChange(event){  
        this.priAccId = event.target.value;      
    }

    changeToggle(event){
        this.istooglechecked = !this.istooglechecked;

    }

    changeAggredToggle(event){
        this.isMergeAggred = !this.isMergeAggred;
    }

    
    closeQuickAction() {        
        this.dispatchEvent( new CloseActionScreenEvent() );
    }
    gotoList(){
        this.openMergeAccountModal = false;
        this.showMergeButton = false;          
        this.showMergeAccountButtons = false;        
    }
    boBack() {
        this.openconfirmationModal = false;
        this.openconfirmationModalButtons = false;
        this.showMergeAccountButtons = true;
        this.isMergeAggred = false;
    }

    handlemergeValidation(event){
        this.isLoaded = false;
        this.openconfirmationModal = false;
        this.openconfirmationModalButtons = false;
        this.isanyerror = false;            
        if(this.priAccId == this.secAccId){
            this.isanyerror = true;
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'Same accounts cannot be merged.',
                    variant: 'error'
                }),
            );
        }

        if(this.priAccId == '' || this.priAccId== undefined){
            this.isanyerror = true;
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'Primary Account is required for the Merge.',
                    variant: 'error'
                }),
            );
        }
        
        getAccountDetails({ priAccId:this.priAccId , secAccId : this.secAccId, istooglechecked:this.istooglechecked })  
        .then((result) => {          
            this.priaccountName = result.priaccountName;  
            this.secaccountName = result.secaccountName;              
            this.priaccountPowerCervId = result.priaccountPowerCervId;
            this.secaccountPowerCervId = result.secaccountPowerCervId;            
            this.updatePowercervid = result.updatePowercervid;  
            this.error = undefined;  
        })  
        .catch((error) => {  
            this.error = error;              
        });
        
        if(this.isanyerror == false){
            this.openconfirmationModal = true;
            this.openconfirmationModalButtons = true;                        
            this.showMergeAccountButtons = false;
        }    
        this.isLoaded = true;
    }

    
    async handlemergeUpdate() {
        this.isLoaded = false;
        const result = await upsertAccountDetails({
            recordId: this.secAccId,
            wininingId: this.priAccId,
            overrideCustNoFlag: this.istooglechecked                        
        }); 
        this.isLoaded = true;
        if (result == 'success' ) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Success",
                    message: "Success",
                    variant: "success"
                })
            );    
        } else {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Error",
                    message: result,
                    variant: "error"
                })
            );
        }        
        this.navigateToPrimaryAccount();
    }

    navigateToPrimaryAccount() {        
        window.location.replace('/' + this.priAccId);        
    } 
}