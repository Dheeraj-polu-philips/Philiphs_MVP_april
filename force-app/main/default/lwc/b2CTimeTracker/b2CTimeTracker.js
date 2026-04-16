import { LightningElement, wire, api, track } from 'lwc';
import { publish, MessageContext, subscribe, unsubscribe, APPLICATION_SCOPE } from 'lightning/messageService';
import { IsConsoleNavigation, getFocusedTabInfo, setTabHighlighted, getTabInfo, getAllTabInfo } from 'lightning/platformWorkspaceApi';
import tabFocusedChannel from '@salesforce/messageChannel/lightning__tabFocused';
import saveTime from '@salesforce/apex/B2C_TimeTrackerController.saveTimeNew'; 
import getExistingTime from '@salesforce/apex/B2C_TimeTrackerController.getTimeNew'; 
import getExistingTimeNew from '@salesforce/apex/B2C_TimeTrackerController.getExistingTimeRec'; 
import linkSecondaryCase from '@salesforce/apex/B2C_TimeTrackerController.linkSecondaryCaseRecord'; 
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import ACCOUNT_CHANGE_MESSAGE_CHANNEL from '@salesforce/messageChannel/AccountChangeMessageChannel__c';
import tabClosedChannel from "@salesforce/messageChannel/lightning__tabClosed";
import hasCustomPermission from '@salesforce/customPermission/B2C_Time_Tracker_Permission';


export default class B2CTimeTracker extends NavigationMixin(LightningElement) {
    @wire(MessageContext) messageContext;
    @wire(IsConsoleNavigation) isConsoleNavigation;
    @track tabInfoList = [];
    @api recordId;
    @api objectApiName;
    @api presenseStatusOnline;
    @api presenseLoginStatus;
    @api sObjectName;
    timer = null;
    contTimer = null;
    caseId;
    objInfo = false;
    tabFocusSubscription = null;
    caseDataSubscription = null;
    visibileTab = true;
    tabCloseSubscription = null;
    curRecId = {'recId':'','tabId':''};
    hasTimerPermission;
    count = 0;
    subscribeToTabCloseChannel() {
        if (!this.tabCloseSubscription) {
            this.tabCloseSubscription = subscribe(
                this.messageContext,
                tabClosedChannel,
                (message) => this.handleTabClose(message),
                { scope: APPLICATION_SCOPE }
            );
        }
    }

    async handleTabClose(message) {
        this.isTabClose = true;
        const response = await getAllTabInfo();
        let allTabList = response;
        let activeTabRecIds = allTabList.map(a => a.recordId).filter((ele) => ele != null);
        this.tabInfoList = this.tabInfoList.filter((item) => activeTabRecIds.includes(item.tabId));
        if(this.curRecId.recId && this.curRecId.tabId == message.tabId){
            let existingTabIn = this.tabInfoList.find(info => info.tabId === this.curRecId.recId);
            if(existingTabIn && Object.keys(existingTabIn).length > 0){
                this.handleSaveTime(existingTabIn);
            }
        }
    }

    tabPresent(value) {
        return activeTabIds.includes(value.id);
    }

    subscribeToTabFcusedChannel() {
        if (!this.tabFocusSubscription) {
            this.tabFocusSubscription = subscribe(
                this.messageContext,
                tabFocusedChannel,
                (message) => this.handleTabFocused(message),
                { scope: APPLICATION_SCOPE }
            );
        }
    }

    subscribeToCaseDataChange() {
        if (!this.caseDataSubscription && this.hasTimerPermission) {
            this.caseDataSubscription = subscribe(
                this.messageContext,
                ACCOUNT_CHANGE_MESSAGE_CHANNEL,
                (message) => this.handleCaseUpdated(message),
                { scope: APPLICATION_SCOPE }
            );
        }
    }

    unsubscribeToMessageChannel() {
        unsubscribe(this.tabFocusSubscription);
        this.tabFocusSubscription = null;
        unsubscribe(this.caseDataSubscription);
        this.caseDataSubscription = null;
        unsubscribe(this.tabCloseSubscription);
        this.tabCloseSubscription = null;
    }
    
    connectedCallback() {
        this.count = 0;
        this.hasTimerPermission = hasCustomPermission;
        if(this.hasTimerPermission){
    
            document.addEventListener('visibilitychange', this.handleVisibilityChange);
            this.subscribeToTabCloseChannel();
            this.subscribeToTabFcusedChannel();
            this.subscribeToCaseDataChange();
            clearInterval(this.contTimer);
            this.contTimer = setInterval(() => {
                if(this.existingTabInfo){
                    //removed this.presenseStatusOnline in above if
                    this.handleSaveTime(this.existingTabInfo);
                    
                }
            }, 10*60*1000);
        }
    }

    disconnectedCallback() {
        if(this.hasTimerPermission){
            document.removeEventListener('visibilitychange', this.handleVisibilityChange);
            this.unsubscribeToMessageChannel();
            clearInterval(this.timer);
        }
    }

    
    @wire(CurrentPageReference)
    async handleLocationChange(currentPageReference) {
        //Added by Nithin Vemula (US-3488327) to publish the event
        this.count = 0;
        let pub = true;
        publish(this.messageContext,ACCOUNT_CHANGE_MESSAGE_CHANNEL,{pub});

        //debugger;
        if(this.objInfo){
            this.curRecId.recId = null;
            this.curRecId.tabId = null;
        }
        //Removed this.presenseStatusOnline'
        if (this.hasTimerPermission && this.objInfo && currentPageReference && currentPageReference.attributes.recordId && (this.validateObject(currentPageReference.attributes.objectApiName))) {
                
                const response = await getFocusedTabInfo();
                if(response && Object.keys(response).length > 0){
                    const {pageReference, isSubtab, tabId, parentTabId} = response;
                    if (pageReference) {
                        const { attributes,state } = pageReference;
                        if (attributes) {
                            const { recordId,objectApiName } = attributes;
                            if (state && state.ws) {
                                const parentObject = state.ws.split('/');
                                var parentObjectId = '';
                                parentObjectId = parentObject[4]; 
                                var parentObjectName = ''; 
                                parentObjectName = parentObject[3]; 
                            }
                            let tabCusId = parentTabId || tabId;
                            if(parentObjectId && this.validateObject(parentObjectName)){
                                this.curRecId.recId = parentObjectId;
                                this.curRecId.tabId = tabCusId;
                            }else if(!parentObjectId && recordId && this.validateObject(objectApiName)){ 
                                this.curRecId.recId = recordId;
                                this.curRecId.tabId = tabCusId;
                            }else{
                                this.curRecId.recId = null;
                                this.curRecId.tabId = null;
                            }
                            this.startTimerLogic(recordId,isSubtab,parentObjectId,parentObjectName,objectApiName);
                        }
                    }
                }else if(currentPageReference.attributes.recordId){
                        this.curRecId.recId = currentPageReference.attributes.recordId;
                        this.curRecId.tabId = currentPageReference.state.tabId;
                        this.startTimerLogic(currentPageReference.attributes.recordId,undefined,undefined,undefined,currentPageReference.attributes.objectApiName);
                        if(! currentPageReference.state.tabId){
                            setTimeout(() => {
                                getFocusedTabInfo().then((tabInfo) => {
                                    if(tabInfo && Object.keys(tabInfo).length > 0){
                                        const {pageReference, isSubtab, tabId, parentTabId} = tabInfo;
                                        if (pageReference) {
                                            const { attributes,state } = pageReference;
                                            if (attributes) {
                                                const { recordId,objectApiName } = attributes;
                                                if (state && state.ws) {
                                                    const parentObject = state.ws.split('/');
                                                    var parentObjectId = '';
                                                    parentObjectId = parentObject[4]; 
                                                    var parentObjectName = ''; 
                                                    parentObjectName = parentObject[3]; 
                                                }
                                                let tabCusId = parentTabId || tabId;
                                                if(parentObjectId && this.validateObject(parentObjectName)){
                                                    this.curRecId.recId = parentObjectId;
                                                    this.curRecId.tabId = tabCusId;
                                                }else if(!parentObjectId && recordId && this.validateObject(objectApiName)){ 
                                                    this.curRecId.recId = recordId;
                                                    this.curRecId.tabId = tabCusId;
                                                }else{
                                                    this.curRecId.recId = this.curRecId.recId;
                                                    this.curRecId.tabId = null;
                                                }
                                            }
                                        }
                                    }
                                }).catch((error) => {
                                    //console.log('tabInfoRef-->',error);
                                });
                            }, 3000);
                        }
                }else{
                    this.curRecId.recId = null;
                    this.curRecId.tabId = null;
                }
        }
    }

    //Added Task object to show time tracker
    validateObject(value) {
        if(value && (value=='Case' || value=='LiveChatTranscript' || value=='MessagingSession' || value=='Account' || value=='Task')){
            return true;
        }   
        return false;
    }

    handleCaseUpdated(message){
        if(this.hasTimerPermission && message!= undefined && message.recordId && this.existingTabInfo && this.existingTabInfo.parentTabName != 'Case' && this.existingTabInfo.secCaseId != message.recordId){
            
            linkSecondaryCase({
                parRecId: this.existingTabInfo.tabId,
                parRecObjName : this.existingTabInfo.parentObjectName,
                caseRecId : message.recordId
            })
            .then((result) => {
                if(result){
                    
                    let resCase = result;
                    let curId = this.existingTabInfo.tabId;
                    let existingTabIn = this.tabInfoList.find(info => info.tabId === curId);
                    existingTabIn.secCaseId = resCase;
                    this.existingTabInfo =  existingTabIn;
                }
            })
            .catch(error => {
                console.error('Error Secondary Case not linked', error);
            });
        }
    }

    async handleTabFocused(message) {
        this.count = 0;
        //removed this.presenseStatusOnline    
        if(this.hasTimerPermission && !this.objInfo){
            //Added by Nithin Vemula (US-3488327) to publish the event
            let pub = true;
            publish(this.messageContext,ACCOUNT_CHANGE_MESSAGE_CHANNEL,{pub});

            this.curRecId.recId = null;
            this.curRecId.tabId = null;
            //removed this.presenseStatusOnline
            if(this.existingTabInfo){
                this.handleSaveTime(this.existingTabInfo);
            }
            clearInterval(this.contTimer);
            this.contTimer = setInterval(() => {
                //removed this.presenseStatusOnline
                if(this.existingTabInfo){
                    this.handleSaveTime(this.existingTabInfo);
                }
            }, 10*60*1000);
            clearInterval(this.timer);
            const response = await getFocusedTabInfo();
            if(response && Object.keys(response).length > 0){
                const {pageReference, isSubtab, tabId, parentTabId} = response;
                if (pageReference) {
                    const { attributes,state } = pageReference;
                    if (attributes) {
                        const { recordId,objectApiName } = attributes;
                        if (state && state.ws) {
                            const parentObject = state.ws.split('/');
                            var parentObjectId = '';
                            parentObjectId = parentObject[4]; 
                            var parentObjectName = ''; 
                            parentObjectName = parentObject[3]; 
                        }
                        let tabCusId = parentTabId || tabId;
                        if(parentObjectId && this.validateObject(parentObjectName)){
                            this.curRecId.recId = parentObjectId;
                            this.curRecId.tabId = tabCusId;
                        }else if(!parentObjectId && recordId && this.validateObject(objectApiName)){ 
                            this.curRecId.recId = recordId;
                            this.curRecId.tabId = tabCusId;
                        }else{
                            this.curRecId.recId = null;
                            this.curRecId.tabId = null;
                        }
                        this.startTimerLogic(recordId,isSubtab,parentObjectId,parentObjectName,objectApiName);
                    }
                }else{
                    this.objInfo = true;
                }
            }else{
                this.objInfo = true;
            }
        }
    }

    handleSaveTime(oldTabTimeData) {
        let timeDataJSON = JSON.stringify(oldTabTimeData);
        saveTime({ tabFocusedData: timeDataJSON })
            .then(() => {
                console.log('Time saved successfully '+timeDataJSON );
            })
            .catch(error => {
                console.error('Error saving time', error);
            });
    }

    handleVisibilityChange = (event) => {
        this.count = 0;
        if(this.hasTimerPermission && !this.objInfo ){
            if(document.hidden){
                this.visibileTab = false;
                clearInterval(this.timer);
                //removed this.presenseStatusOnline
                if(this.existingTabInfo){
                    clearInterval(this.contTimer);
                    //removed this.presenseStatusOnline
                    if(this.existingTabInfo && !this.visibileTab){
                        this.handleSaveTime(this.existingTabInfo);
                    }
                    this.contTimer = setInterval(() => {
                        //removed this.presenseStatusOnline
                        if(this.existingTabInfo && this.visibileTab){
                            this.handleSaveTime(this.existingTabInfo);
                        }
                    }, 10*60*1000);
                }
            } else {
                //added to fix tabswitch issue
                this.handleOmniLoginTab();
                    this.visibileTab = true;
               // setTimeout(() => {
               //     this.startTimerTabVisibility();
               // }, 3000);
            }
        }
    }

    startTimerTabVisibility(){
        this.count = 0;
        if ((!this.objInfo) && this.existingTabInfo && this.existingTabInfo.tabId) {
            clearInterval(this.timer);
            let recId = this.existingTabInfo.tabId;
            let existingTime;
            getExistingTimeNew({ 
                objRecId: recId,
                objRecName: null
            }).then((result) => {
                        //console.log('Res->',result);
                        if(result){
                            existingTime = result[0].Time_Spent_Seconds__c;
                        }
                    })
                    .catch((error) => {
                        console.log('Time Retreive Error', error);
                    })
                    .finally(() => {
                        if(existingTime){
                            let existingTabIn;
                            if(this.existingTabInfo?.parentTabId && (this.validateObject(this.existingTabInfo.parentTabName))){
                                recId = this.existingTabInfo.parentTabId;
                                existingTabIn = this.tabInfoList.find(info => info.tabId === recId);
                            }else{
                                existingTabIn = this.tabInfoList.find(info => info.tabId === recId);
                            }
                            existingTabIn.timeFocused = existingTime;
                        }
                        clearInterval(this.timer);
                        //removed this.presenseStatusOnline
                        if(this.hasTimerPermission){
                            this.timer = setInterval(() => {
                                let existingTabInfo;
                                //Added Task object to show time tracker
                                if(this.existingTabInfo?.parentTabId && (this.existingTabInfo.parentTabName =='Task' || this.existingTabInfo.parentTabName =='Case' || this.existingTabInfo.parentTabName =='LiveChatTranscript' || this.existingTabInfo.parentTabName =='MessagingSession' || this.existingTabInfo.parentTabName =='Account')){
                                    recId = this.existingTabInfo.parentTabId;
                                    existingTabInfo = this.tabInfoList.find(info => info.tabId === recId);
                                }else{
                                    existingTabInfo = this.tabInfoList.find(info => info.tabId === recId);
                                }
                                if (existingTabInfo) {
                                    this.caseId = existingTabInfo.tabId;
                                    existingTabInfo.timeFocused += 1;
                                }
                                //console.log('Assign1');
                                this.tabInfoList = [...this.tabInfoList];

                                //Added by Nithin Vemula (US-3488327) to publish the event
                                if(this.count == 0){
                                    this.count+=1;
                                    let pub = [...this.tabInfoList];
                                    publish(this.messageContext,ACCOUNT_CHANGE_MESSAGE_CHANNEL,{pub});
                                }
                                
                                //
                                this.existingTabInfo =  this.tabInfoList.find(inform => inform.tabId === recId);
                            }, 1000);
                        }
                    });
        }
    }

    async startTimerLogic(recordId,isSubtab,parentObjectId,parentObjectName,objectApiName){
        //debugger;
        if (recordId) {
            clearInterval(this.timer);
            let objRecId = null;
            this.objInfo = false;
            let recId = recordId;
            let objApiName = objectApiName;

            this.timer = setInterval(async () => {
                let existingTabInfo;
                if(parentObjectId && (this.validateObject(parentObjectName) )){
                    recId = parentObjectId;
                    existingTabInfo = this.tabInfoList.find(info => info.tabId === parentObjectId);
                    objApiName = parentObjectName;
                }else{
                    existingTabInfo = this.tabInfoList.find(info => info.tabId === recId);
                }
                if (existingTabInfo) {
                    this.caseId = existingTabInfo.tabId;
                    existingTabInfo.timeFocused += 1;
                    //console.log('Assign2');
                    this.tabInfoList = [...this.tabInfoList];
                    this.existingTabInfo =  this.tabInfoList.find(inform => inform.tabId === recId);
                }
                else if(this.validateObject(parentObjectName) || this.validateObject(objectApiName)){
                    let existingTime = 0;
                    let caseNum;
                    const result = await getExistingTime({ objRecId: recId });
                    if(result){
                        if(result.timeDuration){
                            existingTime = result.timeDuration;
                        }
                        caseNum = result.caseNumber;
                        let curRecId = result.caseId;
                        let secCaseRec;
                        if(result.isCase || result.linkedCase){
                            secCaseRec = result.linkedCase || curRecId;
                        }
                        existingTabInfo = this.tabInfoList.find(info => info.tabId === curRecId);
                        if(!existingTabInfo){
                            if(isSubtab){
                                this.tabInfoList = this.tabInfoList.filter((item) => item.tabId != recId);
                                this.tabInfoList.push({ tabId: recId, subTab: true, parentTabId: parentObjectId, parentTabName: parentObjectName, tabName: objApiName, timeFocused: existingTime, caseNumber: caseNum, secCaseId: secCaseRec, recUrl: '/'+recId });
                            }
                            else{
                                this.tabInfoList = this.tabInfoList.filter((item) => item.tabId != recId);
                                this.tabInfoList.push({ tabId: recId, subTab: false, parentTabId: recId, parentTabName: objApiName, tabName: objApiName, timeFocused: existingTime, caseNumber: caseNum, secCaseId: secCaseRec, recUrl: '/'+recId });
                            }
                            //console.log('Assign3');
                            this.tabInfoList = [...this.tabInfoList];
                            this.existingTabInfo =  this.tabInfoList.find(inform => inform.tabId === curRecId);
                        }
                        
                    }
                }
              //Added by Nithin Vemula (US-3488327) to publish the event
               if(this.count == 0){
                
                    this.count+=1;
                    let parentObjInfo = [{"parentObjectName":parentObjectName, "parentObjectId":parentObjectId,"isSubtab":isSubtab}];
                    
                    let pub = [...this.tabInfoList, ...parentObjInfo];
                    publish(this.messageContext,ACCOUNT_CHANGE_MESSAGE_CHANNEL,{pub});
                }
            }, 1000);
        }else{
            this.objInfo = true;
        }
    }
/*

    @api 
    presenceValueChange(value) {
        this.presenseStatusOnline = value;
        if(this.presenseStatusOnline && this.hasTimerPermission){
            if(this.existingTabInfo){
                this.startTimerTabVisibility();
            }else{
                this.handleOmniLoginTab();
            }
        }else{
            console.log('Omni Value Changed and the new Omni Value is ---> '+this.presenseStatusOnline);
            clearInterval(this.timer);
        }
    }

    @api 
    omniConnecError() {
        this.presenseStatusOnline = false;
        clearInterval(this.timer);
        //Added by Nithin Vemula (US-3488327) to publish the event
        let pub = true;
        publish(this.messageContext,ACCOUNT_CHANGE_MESSAGE_CHANNEL,{pub});
    }

    @api 
    omniLogout() {
        let pub = true;
        this.presenseStatusOnline = false;
        this.presenseLoginStatus = null;
        clearInterval(this.timer);
        //Added by Nithin Vemula (US-3488327) to publish the event
        this.handleSaveTime(this.existingTabInfo);
        publish(this.messageContext,ACCOUNT_CHANGE_MESSAGE_CHANNEL,{pub});
    }
*/
    async handleOmniLoginTab() {
        this.curRecId.recId = null;
        this.curRecId.tabId = null;
        const response = await getFocusedTabInfo();
        //console.log('Response:', response);
        if(response && Object.keys(response).length > 0){
            const {pageReference, isSubtab, tabId, parentTabId} = response;
            if (pageReference) {
                const { attributes,state } = pageReference;
                //console.log('Page Reference Attributes:', attributes);
                if (attributes) {
                    const { recordId,objectApiName } = attributes;
                    //console.log('Record ID:', recordId);
                    //console.log('Object API Name:', objectApiName);
                    if (state && state.ws) {
                        const parentObject = state.ws.split('/');
                        var parentObjectId = '';
                        parentObjectId = parentObject[4]; 
                        //console.log('Parent Object Id:', parentObjectId);
                        var parentObjectName = ''; 
                        parentObjectName = parentObject[3]; 
                        //console.log('Parent Object Name:', parentObjectName);
                    }
                    let tabCusId = parentTabId || tabId;
                    if(parentObjectId && this.validateObject(parentObjectName)){
                        this.curRecId.recId = parentObjectId;
                        this.curRecId.tabId = tabCusId;
                    }else if(!parentObjectId && recordId && this.validateObject(objectApiName)){ 
                        this.curRecId.recId = recordId;
                        this.curRecId.tabId = tabCusId;
                    }else{
                        this.curRecId.recId = null;
                        this.curRecId.tabId = null;
                    }
                    //console.log('curRecDataFocused',JSON.stringify(this.curRecId));
                    this.startTimerLogic(recordId,isSubtab,parentObjectId,parentObjectName,objectApiName);
                }
            }
        }
    }

    get totalTimeInSeconds() {
        return this.tabInfoList.reduce((acc, tabInfo) => acc + tabInfo.timeFocused, 0);
    }

    get totalTimeInMinutes() {
        return Math.floor(this.totalTimeInSeconds / 60);
    }

    get totalTimeInHours() {
        return Math.floor(this.totalTimeInSeconds / 3600);
    }

    get remainingSeconds() {
        return this.totalTimeInSeconds % 60;
    }
}