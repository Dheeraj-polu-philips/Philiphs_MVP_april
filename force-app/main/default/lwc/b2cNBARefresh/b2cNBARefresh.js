/***************************************************************************************************************************
Name: b2cNBARefresh
Copyright © Philips
============================================================================================================================
Purpose: This component is used to call screenflow to refresh NBA data
============================================================================================================================
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula       06/10/2025      Initial Creation ()
 
***************************************************************************************************************************/


import { LightningElement, track, wire,api } from 'lwc';
import { MessageContext, subscribe, unsubscribe, APPLICATION_SCOPE } from 'lightning/messageService';
import { IsConsoleNavigation, getFocusedTabInfo, setTabHighlighted, getTabInfo, getAllTabInfo } from 'lightning/platformWorkspaceApi';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import NbaUpdateMessageChannel from '@salesforce/messageChannel/NbaUpdateMessageChannel__c';
export default class B2cNBARefresh extends NavigationMixin(LightningElement) {
    @api recordId; 
    flowApiName = 'B2C_SCR_NBA_Flow'; 
    inputVariables = [];
    @wire(MessageContext) messageContext;
    @wire(IsConsoleNavigation) isConsoleNavigation;
    subscription = null;
    

    connectedCallback(){        
        if (this.recordId) {            
            this.inputVariables = [
                {
                    name: 'recordId', // The name of the Input variable in your flow
                    type: 'String',
                    value: this.recordId
                }
            ];
        }        
         setTimeout(() => {
                    this.subscribeToMessageChannel();
                }, 500);
        
        
       
   }

   disconnectedCallback() {        
    this.unsubscribeToMessageChannel();    
    
}

unsubscribeToMessageChannel() {
    unsubscribe(this.subscription);
    this.subscription = null;
  }

  subscribeToMessageChannel(){
    if (!this.subscription) {
    this.subscription=subscribe(
      this.messageContext,
      NbaUpdateMessageChannel,
      (msg)=>{
        console.log('NBA cmp - Message receive11 ' + JSON.stringify(msg));
        this.finalArray = msg.lmsData.value;        
        if(this.finalArray !== undefined && this.finalArray!== null && this.finalArray !=''){                  
            this.handleTabFocused();          
        }
    },
    { scope: APPLICATION_SCOPE })
}
}

handleVisibilityChange = (event) => {
    
    if(document.hidden){
        console.log('NBA Document is hidden');
        
    }
    else{
        this.handleTabFocused();
    }
}
          


async handleTabFocused(){
    const response = await getFocusedTabInfo();     
    if(Object.keys(response).length === 0){
        console.log('No focused tab NBA@@@');        
    }
    else {
        if (response.url && response.url.includes('Case/500')) {
            console.log('NBA cmp - Focused tab is Case record page. : ' +this.recordId);        
            this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
                actionName: 'view',
                recordId: this.recordId
            }
        }, true);            
        } 
    }
    
}
}