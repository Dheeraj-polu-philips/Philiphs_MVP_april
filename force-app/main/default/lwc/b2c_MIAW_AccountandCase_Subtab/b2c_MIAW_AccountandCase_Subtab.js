import { LightningElement, wire, api } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { EnclosingTabId, openSubtab, IsConsoleNavigation } from 'lightning/platformWorkspaceApi';
import { CurrentPageReference } from 'lightning/navigation';
import ChannelType_MIAW from '@salesforce/label/c.ChannelType_MIAW';
import OmniChannel_MIAW from '@salesforce/label/c.OmniChannel_MIAW';

const FIELDS = ["MessagingSession.CaseId", "MessagingSession.AccountId__c", "MessagingSession.ChannelType"];
export default class b2c_MIAW_AccountandCase_Subtab extends LightningElement {
    
    @api recordId;
     record;
     error;
     channelType='';
     caseId='';
     accountId='';
     channel='';

    @wire(IsConsoleNavigation)
     isConsoleNavigation;
     
    @wire(EnclosingTabId)
     parentTabId;

    @wire(CurrentPageReference) 
    getStateParameters(currentPageReference) {
      console.log('inside getStateParameters');
      console.log('New currentPageReference' + JSON.stringify(currentPageReference));
      console.log('inside wire-->'+ currentPageReference.attributes.objectApiName);
      console.log('inside wire-->'+ currentPageReference.state.channel);
      this.channel = currentPageReference.state.channel;
      console.log('channel-->' + this.channel);
     } 

     connectedCallback(){
        console.log('inside connectedCallback');
     }

     @wire(getRecord, { recordId: "$recordId", fields: FIELDS })
      wiredMS({ data, error }) {
        if (data) {
          console.log('inside wiredMS');
          this.record = data;
          this.channelType = this.record.fields.ChannelType.value;
          this.caseId = this.record.fields.CaseId.value;
          this.accountId = this.record.fields.AccountId__c.value;

          if(this.isConsoleNavigation && this.channelType==ChannelType_MIAW && this.channel==OmniChannel_MIAW ){
            if(this.caseId!=null){
                openSubtab(this.parentTabId, {
                  label: 'Case',
                  recordId: this.caseId,
                  focus:false
                }).catch(error=>{
                    console.error("Error in opening Case subtab: ",error)       
                })
            }

            if(this.accountId!=null){
               openSubtab(this.parentTabId, {
                 label: 'Account',
                 recordId: this.accountId,
                 focus:false             
               }).catch(error=>{
                   console.error("Error in opening Account subtab: ",error)       
              })
           } 
         }     
        } else if (error) {
            console.log("Error: ", error);
            this.error = error;
            this.record = undefined;
         }
  }
}