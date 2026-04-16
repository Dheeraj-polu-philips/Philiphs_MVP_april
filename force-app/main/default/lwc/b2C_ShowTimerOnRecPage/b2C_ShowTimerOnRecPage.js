/***************************************************************************************************************************
Name: b2C_ShowTimerOnRecPage
Copyright © Philips
============================================================================================================================
Purpose: This component is used to display timer on Case, Account and Messaging session objects
============================================================================================================================
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula       25/11/2024          Initial Creation (US-3488327)
 
***************************************************************************************************************************/

import { LightningElement, api, track, wire } from 'lwc';
import { publish, MessageContext, subscribe, unsubscribe, APPLICATION_SCOPE } from 'lightning/messageService';
import { IsConsoleNavigation, getFocusedTabInfo, setTabHighlighted, getTabInfo, getAllTabInfo } from 'lightning/platformWorkspaceApi';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import ACCOUNT_CHANGE_MESSAGE_CHANNEL from '@salesforce/messageChannel/AccountChangeMessageChannel__c';
export default class B2C_ShowTimerOnRecPage extends LightningElement {
    @api recordId;
    @api objectApiName;
    @track presenseStatusOnline;
    error;
    @track time = 0;
    timer;
    subscription = null;
    finalArray = [];
    currentTab;
    parentTab;
    curRecId;
    showTimer = false;
    @wire(MessageContext) messageContext;
    @wire(IsConsoleNavigation) isConsoleNavigation;

    connectedCallback() {
      this.curRecId = this.recordId;
      document.addEventListener('visibilitychange', this.handleVisibilityChange);
      this.subscribeToMessageChannel();
      clearInterval(this.timer);
    }

    disconnectedCallback() {
      document.removeEventListener('visibilitychange', this.handleVisibilityChange);
          this.unsubscribeToMessageChannel();
          clearInterval(this.timer);
    }
    
    subscribeToMessageChannel(){
      if (!this.subscription) {
      clearInterval(this.timer);
      this.subscription=subscribe(
        this.messageContext,
        ACCOUNT_CHANGE_MESSAGE_CHANNEL,
        (msg)=>{
          this.finalArray = msg.pub;
          if(this.finalArray !== undefined && this.finalArray!== null && this.finalArray !=''){
            if(this.finalArray == true){
              clearInterval(this.timer);
              this.showTimer = false;// added newly
            }
            else{
              this.presenseStatusOnline = true;

              this.currentTab = this.finalArray.find((res) => res.tabId === this.recordId);
              
              if(this.currentTab === undefined || this.finalArray[this.finalArray.length-1].isSubtab){
                    if(this.validateObject(this.finalArray[this.finalArray.length-1].parentObjectName)){
                        this.parentTab = this.finalArray.find((itr) => itr.tabId === this.finalArray[this.finalArray.length-1].parentObjectId);
                        
                        this.time = this.parentTab.timeFocused;
                        this.showTimer = true;// added newly
                        this.startTimer();
                    }
                    else{
                      this.presenseStatusOnline = false;
                      this.showTimer = false;
                      clearInterval(this.timer);
                    }
                
              }
              else if((this.currentTab !== undefined) && (this.currentTab.tabId == this.recordId)){
                this.time = this.currentTab.timeFocused;
                this.showTimer = true;// added newly
                this.startTimer();
              }
              else{
                clearInterval(this.timer);
              }
              
            }
            
          }
        })
      }
    }

    unsubscribeToMessageChannel() {
      unsubscribe(this.subscription);
      this.subscription = null;
    }
    startTimer() {
      if (this.timer) {
        clearInterval(this.timer); // Ensure there's only one timer
      }
      this.timer = setInterval(() => {
          this.time += 1; 
      }, 1000); 
    }

    @wire(CurrentPageReference)
     handleLocationChange(CurrentPageReference){
      clearInterval(this.timer);
      
    }

    handleVisibilityChange = (event) => {
      clearInterval(this.timer);
      if(document.hidden){
          clearInterval(this.timer);
          this.visibileTab = false;
          this.timer = null;
      }
      else{
        setTimeout(() => {
          this.startTimer();
      }, 3000);
      }
    }
    
  get formattedTime() {
    const hours = String(Math.floor(this.time / 3600)).padStart(2, '0');
    const minutes = String(Math.floor((this.time % 3600) / 60)).padStart(2, '0');
    const seconds = String(this.time % 60).padStart(2, '0');
    return `${hours}:${minutes}:${seconds}`;
  }

  validateObject(value) {
    if(value && (value=='Case' || value=='LiveChatTranscript' || value=='MessagingSession' || value=='Account' || value=='Task')){
        return true;
    }   
    return false;
}


}