/***************************************************************************************************************************
Name: B2c_MessagingDashboard_Countrywise
Copyright © Philips
============================================================================================================================
Purpose: This component is used to display messaging session object data based on channels
============================================================================================================================
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula       25/01/2025      Initial Creation (US-3557426)
 
***************************************************************************************************************************/


import { LightningElement, track, wire,api } from 'lwc';
import { MessageContext, subscribe, unsubscribe, APPLICATION_SCOPE } from 'lightning/messageService';
import dashboardTimer from '@salesforce/label/c.B2C_MessagingDashboard_Timer';
import { IsConsoleNavigation, getFocusedTabInfo, setTabHighlighted, getTabInfo, getAllTabInfo } from 'lightning/platformWorkspaceApi';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import ACCOUNT_CHANGE_MESSAGE_CHANNEL from '@salesforce/messageChannel/AccountChangeMessageChannel__c';
import getMessagingSessionData from '@salesforce/apex/B2C_MessagingDashboard.getMessagingSessionData';


export default class B2c_MessagingDashboard_Countrywise extends LightningElement {
   
    @wire(MessageContext) messageContext;
    @wire(IsConsoleNavigation) isConsoleNavigation;

    @api domain;
    @api countryCode;
    @api channelName;
    @api channelType;
    @api headingText;
    timer;
    showCareValue = false;
    showOnlineValue = false;
    @api showMiawHedding;
    tabFocusSubscription = null;
    tabCloseSubscription = null;
    subscription = null;
    label = {
        dashboardTimer
    };

   wrapperList;

    availableUsersCountCare;
    availableUsersCountOS;
    careWaitingCount;
    channelType;
    longestAvailableCare;
    longestAvailableOnline;
    longestWaitingCare;
    longestWaitingOnline;
    onlineWaitingCount;
    totalCountOfCareChats;
    totalCountOfOnlineChats;
    careSLAPercent;
    onlineSLAPercent;
    finalArray;
   connectedCallback(){
    document.addEventListener('visibilitychange', this.handleVisibilityChange);
    this.subscribeToMessageChannel();
    this.startTimer();
       
   }

disconnectedCallback() {
    document.removeEventListener('visibilitychange', this.handleVisibilityChange);
    this.unsubscribeToMessageChannel();
    this.stopTimer();
}

unsubscribeToMessageChannel() {
    unsubscribe(this.subscription);
    this.subscription = null;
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
            this.handleTabFocused();
          }
        }
    },
    { scope: APPLICATION_SCOPE })
}
}

handleVisibilityChange = (event) => {
    
    if(document.hidden){
        
        clearInterval(this.timer);
        this.stopTimer();
    }
    else{
        this.handleTabFocused();
    }
}
          


async handleTabFocused(){
    const response = await getFocusedTabInfo();    
    if(Object.keys(response).length === 0){
        this.stopTimer();
    }
    else {
        if (response.url.includes('Messaging_Dashboard') && this.label.dashboardTimer && !isNaN(this.label.dashboardTimer)) {
        this.startTimer();
        } else {
        this.stopTimer();
        }
    }
    
}

@wire(CurrentPageReference)
    async handleLocationChange(currentPageReference){
        console.log('Dashboard cmp handleLocationChange');
    }

    startTimer() {
       this.timer = setInterval(() => {
            this.refreshData(this.channelType, this.channelName, this.countryCode);
       }, parseInt(this.label.dashboardTimer));
    }
    
    stopTimer() {
        if (this.timer) {
            clearInterval(this.timer);
            this.timer = null;
        }
    }

    refreshData(channelType, channelName, countryCode) {
        getMessagingSessionData({channelType:channelType, channelName:channelName, countryCode:countryCode})
            .then(result => {
                if(result){
                    this.wrapperList = result;
                    this.availableUsersCountCare = this.wrapperList.availableUsersCountCare;
                    this.availableUsersCountOS = this.wrapperList.availableUsersCountOS;
                    this.careWaitingCount = this.wrapperList.careWaitingCount;
                    this.longestAvailableCare = this.wrapperList.longestAvailableCare;
                    this.longestAvailableOnline = this.wrapperList.longestAvailableOnline;
                    this.longestWaitingCare = this.wrapperList.longestWaitingCare;
                    this.longestWaitingOnline = this.wrapperList.longestWaitingOnline;
                    this.onlineWaitingCount = this.wrapperList.onlineWaitingCount;
                    this.totalCountOfCareChats = this.wrapperList.totalCountOfCareChats;
                    this.totalCountOfOnlineChats = this.wrapperList.totalCountOfOnlineChats;
                    this.careSLAPercent = this.wrapperList.careSLAPercent;
                    this.onlineSLAPercent = this.wrapperList.onlineSLAPercent;
                    this.showCareValue = this.wrapperList.careValue;
                    this.showOnlineValue = this.wrapperList.onlineValue;
                }
                else{
                    console.log('Value is empty');
                }
                
            })
            .catch(error => {
                console.error('Error fetching data', error);
            });
    }

    get isCareSLAPercentLow() {
        return this.careSLAPercent <= 90.0;
    }
    get isOnlineSLAPercentLow() {
        return this.onlineSLAPercent <= 90.0;
    }

    get embendedChannelType(){
        if(this.channelType == 'EmbeddedMessaging'){
            return true;
        }else{
            return false;
        }
    }
}