import { LightningElement, wire, api, track} from 'lwc'; 
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import checkUserAccess from '@salesforce/apex/BP_AccountMergeService.checkUserAccess';
import getAccountDetails from '@salesforce/apex/BP_AccountMergeService.getAccountDetails';
import upsertAccountDetails from '@salesforce/apex/BP_AccountMergeService.upsertAccountDetails';
export default class BP_AccountMergeComp extends LightningElement { 

    @api objectApiName; 
    @api secAccId;    
    @track priaccountName;  
    @track secaccountName;  
    @track priaccountPowerCervId;  
    @track secaccountPowerCervId;  
    @track updatePowercervid;  
    @track priAccId;
    @track istooglechecked = true;
    @track isMergeAggred = false;
    @track openconfirmationModal = false;
    @track errorMessage;
    @track userHasAccess;    
    @track userHasAccessTemp;    
    @track isanyerror = false;
    @track isLoaded = false;
    activeSections = ['SecondaryAccountDetails' , 'PrimaryAccountDetails'];

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.secAccId = currentPageReference.state.recordId;                   
            this.checkUserEditAccess(this.secAccId);
        }
    }
    checkUserEditAccess(secid){        
        checkUserAccess({ recordid:secid })  
        .then((result) => {                      
            this.userHasAccess = result.userHasAccess;    
            this.userHasAccessTemp = result.userHasAccess;                        
            this.errorMessage = result.errorMessage;  
            this.error = undefined;              
        })  
        .catch((error) => {  
            this.error = error;              
        });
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



    handlemergeValidation(event){
        this.openconfirmationModal = false;
        this.isanyerror = false;    
        this.isLoaded = true;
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

        this.isLoaded = false;
        if(this.isanyerror == false){
            this.openconfirmationModal = true;            
            this.userHasAccessTemp = false;
        }    
    }

    closeQuickAction() {        
        this.dispatchEvent( new CloseActionScreenEvent() );
    }

    boBack() {
        this.openconfirmationModal = false;
        this.userHasAccessTemp = true;
        this.isMergeAggred = false;

    }

    async handlemergeUpdate() {
        this.isLoaded = true;
        const result = await upsertAccountDetails({
            recordId: this.secAccId,
            wininingId: this.priAccId,
            overrideCustNoFlag: this.istooglechecked                        
        });        
        this.isLoaded = false;
        if (result == 'success' ) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Success",
                    message: "Success",
                    variant: "success"
                })
            );  
            this.closeQuickAction(); 
            this.navigateToPrimaryAccount();  
        } else {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Error",
                    message: result,
                    variant: "error"
                })
            );
        }        
        //this.closeQuickAction();        
        //this.navigateToPrimaryAccount();
    }

    navigateToPrimaryAccount() {        
        window.location.replace('/' + this.priAccId);        
    } 
}