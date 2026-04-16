/***************************************************************************************************************************
Name: b2c_UpdateAPerGrantWithJanrain
Copyright © Philips
============================================================================================================================
Purpose: This method is used to call the janrain account store in cache (US-3120774)
============================================================================================================================
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula           17/05/2024          Initial Creation (US-3120774)
2.0         Nithin Vemula           30/06/2025          Using B2C_MyPhilipsAssetsITAAP instead of B2C_MyPhilipsAssets
***************************************************************************************************************************/

import { LightningElement, api, wire } from 'lwc';
import {publish,MessageContext} from 'lightning/messageService';
import ACCOUNT_CHANGE_MESSAGE_CHANNEL from '@salesforce/messageChannel/AccountChangeMessageChannel__c';
import JanrainAccountCacheCtrl from '@salesforce/apex/B2C_MyPhilipsAssets.JanrainAccountCacheCtrl';
import JanrainAccountCacheCtrlITAAP from '@salesforce/apex/B2C_MyPhilipsAssetsITAAP.janrainAccountCacheCtrl';
import B2C_Run_Old_Janrain from '@salesforce/label/c.B2C_Run_Old_Janrain'; //Added Newlyly
export default class B2c_UpdateAPerGrantWithJanrain extends LightningElement {
@api recordId;
accEmail;
accPhone;
accountId;
janPG;
accountData;
accPermissionGranted;
    connectedCallback(){
        setTimeout(()=>{
            if(this.recordId){
                console.log('called connected call back for getting cache data---> ');
                this.checkJanrainAcc(this.recordId);
            }
        },500)
    }

    @wire(MessageContext)
    messageContext;

    checkJanrainAcc(caseId){
        //ITAAP
        if (B2C_Run_Old_Janrain && B2C_Run_Old_Janrain.toLowerCase() === 'yes') {
            JanrainAccountCacheCtrlITAAP({caseId:caseId})
            .then(result=>{
                console.log('account from cache ---> '+result);
                this.handleLoad();
            })
            .catch(err=>{
                console.log('error --> '+JSON.stringify(err));
            })
        }
        //Existing Jan endpoint
        else{
            JanrainAccountCacheCtrl({caseId:caseId})
            .then(result=>{
                console.log('account from cache ---> '+result);
                this.handleLoad();
            })
            .catch(err=>{
                console.log('error --> '+JSON.stringify(err));
            })
        }
        
    }

    handleLoad(){
        publish(this.messageContext,ACCOUNT_CHANGE_MESSAGE_CHANNEL,{});         
    }

}