import { LightningElement,api,wire,track} from 'lwc';
import getIRISCode from '@salesforce/apex/WC_CommunityUtility.getIRISCodeResultLWC';
import getPicklistLabel from '@salesforce/apex/WC_ClaimSearchButtonController.getPicklistLabel';

export default class WcGetIRISCodeCmp extends LightningElement {
    @api recordId;
    @track IRISCodes
    currentRecordId;
    code;
    codeType;
    description;
    irisCoding = '';
    showComp=false;
    
    connectedCallback(){
        this.currentRecordId = this.recordId;
        console.log('IRISrecordId---'+this.currentRecordId);
        if(this.currentRecordId !='null' && this.currentRecordId !='undefined'){
            this.getIRISCodes();
        }
        
    }

    getIRISCodes(event){
            getIRISCode({ claimId: this.currentRecordId })
            .then(result => {
                this.IRISCodes =result;
                if(this.IRISCodes !=null && this.IRISCodes != 'undefined'){
                    for(let i = 0; i < this.IRISCodes.length; i++){
                        if(this.IRISCodes[i].code !=null && this.IRISCodes[i].code !='undefined' && this.IRISCodes[i].code !=''){
                            this.showComp = true;
                        }
                    }
                }
                this.error = undefined;
            })
            .catch(error => {
                this.error = error;
                this.IRISCodes = undefined;
            })
        }

        @wire(getPicklistLabel, { objectName: 'WC_News__c', fieldName: 'WC_Section_Names__c', picklistValues: ['CD','CT','DS','IRIS Coding'] })
                wiredSectionLabels({ error, data }) {
                    if (data) {
                        this.irisCoding = data['IRIS Coding'];
                        this.code = data['CD'];
                        this.codeType=data['CT'];
                        this.description = data['DS'];
                    } else if (error) {
                        console.error('Error:', error);
                    }
        }
        
}