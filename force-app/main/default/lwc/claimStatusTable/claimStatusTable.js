import { LightningElement, wire, track } from 'lwc';
import getClaimStatusCounts from '@salesforce/apex/WC_ClaimSummary.getClaimStatusCounts';
import getListViewId from '@salesforce/apex/WC_ClaimSummary.getListViewId';
import getClaimsByStatus from '@salesforce/apex/WC_ClaimSummary.getClaimsByStatus';
import getFieldLabel from '@salesforce/apex/WC_ClaimSummary.getFieldLabel';
import { NavigationMixin} from 'lightning/navigation';

export default class ClaimStatusTable extends NavigationMixin (LightningElement) {

    
    @track claimStatuses = [];
    communityURL;
    @track claimsList = [];
    @track isModalOpen = false;
    listViewIdMap;
    claimSummary;
    claimStatus;
    counts;
    draftClaims;
    refusedClaims;
    claimsInProcess;
    closedClaims;
    rejectedClaims;
    claimNumber;
    cID;
    cBIn;
    typeofClaim;
    claimedProduct;
    status;  
    columns;
    claimCount;

    columns = [
        { label: this.claimStatus, fieldName: 'status',wrapText: true, hideDefaultActions: true },
        { label: this.counts, fieldName: 'number', type: 'url', typeAttributes: {target: '_blank', label: { fieldName: 'number' }}, wrapText: true, hideDefaultActions: true }
    ];
 
    // getting the count of statuses
    @wire(getClaimStatusCounts)
    claimStatusCounts({ error, data }) {
        if (data) {
            const row ={};
                this.claimCount = data;
           
        } else if (error) {
            console.error("Error retrieving claim status counts:", error);
        }
        console.log('this.claimStatuses*******',JSON.stringify(this.claimStatuses));
    }

    // getting the listview IDs
    @wire(getListViewId)
    listViewIdDetails({ error, data }) {
        if (data) {
            console.log('ListViewMap',JSON.stringify(data));
          this.listViewIdMap = data;
        } else if (error) {
            console.error("Error retrieving List View Id:", error);
        }
        console.log('this.listViewId*******',JSON.stringify(this.listViewIdMap));
    }

    // used for getting the labels for translations
    @wire(getFieldLabel)
    wiredFieldlabel({error,data}) {
        
        if (data) {
            this.record = data;
            this.claimSummary = this.record['Claim Summary'];
            this.claimStatus = this.record['Claim Status'];
            this.counts = this.record.Counts;
            this.draftClaims = this.record.Draft;
            this.refusedClaims = this.record.Refused;
            this.claimsInProcess = this.record.InProcess;
            this.closedClaims = this.record.Closed;
            this.rejectedClaims = this.record.Rejected;
            this.claimNumber = this.record.CLN;
            this.cID = this.record.CI;
            this.cBIn = this.record.CBI;
            this.typeofClaim = this.record.TC;
            this.claimedProduct = this.record['Claimed Product'];
            this.status = this.record.Status;     
            
            this.claimStatuses = [
                {status: this.draftClaims, number: this.claimCount.Draft},
                {status: this.refusedClaims, number: this.claimCount.Refused},
                {status: this.claimsInProcess, number: this.claimCount['In Process']},
                {status: this.closedClaims, number: this.claimCount.Closed},
                {status: this.rejectedClaims, number: this.claimCount.Rejected}
            ];
            
        }
        else if (error) {
            console.error("Label Error", error);
        }
    }        

    // getting the claim list view based on statuses
    getClaimsByStatus(status) {
        getClaimsByStatus({ status })
            .then(result => {
                this.claimsList = result;
            })
            .catch(error => {
                console.error("Error retrieving claims:", error);
            });
    }

    // used for navigstion to claim list views
    openClaimListHandler(event) {
        const claimStatus = event.target.dataset.status;
        let claimStatusKey;
        for(const [key,val] of Object.entries(this.record)){
            if(val == claimStatus){
                claimStatusKey = key;
                console.log('key1',key);
            }
          } 
        const listViewId = this.listViewIdMap[claimStatusKey];
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'WC_claim__c',
                actionName: 'list'
            },
            state: {
                filterName: listViewId,
            }
        });

    }              
}