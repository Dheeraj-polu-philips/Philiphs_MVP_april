import { LightningElement,wire,api,track } from 'lwc';
import getHistoryDetails from '@salesforce/apex/WCClaimStatusHistory.getHistoryDetails';
export default class WCClaimStatusHistory extends LightningElement {
    @api recordId;
    historyData =[]; 
    historyCount =0;
   

    connectedCallback(){
        // if(this.currentRecordId !='null' && this.currentRecordId !='undefined'){
            this.getHistoryDetails();
        // }
        
    }

    getHistoryDetails(){
            getHistoryDetails({ recordId: this.recordId })
            .then(result => {
                console.log('## result---'+JSON.stringify(result));
                this.historyCount = result.length;
                this.historyData = result.map(record => ({
                        Id: record.Id,
                        OldValue: record.OldValue || '',
                        NewValue: record.NewValue || '',
                        Field: record.Field || 0,
                        CreatedBy: record.CreatedByName || '',
                        CreatedByUrl: 'https://philipsb2c--b2cpartial.sandbox.lightning.force.com/lightning/r/User/'+record.CreatedById+'/view',
                        // CreatedDate: record.CreatedDate.format('yyyy-MM-dd HH:mm:ss')
                        CreatedDate: record.CreatedDate
                    }));
                console.log('## this.historyData---'+JSON.stringify(this.historyData));
    
            })
            .catch(error => {
                this.error = error;
            })
        } 
  

}