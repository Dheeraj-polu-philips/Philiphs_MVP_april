/*===================================================================================
* Trigger :         WC_Claim_Trigger
* Author :          LTIMindtree
* Version :         1.0
* Description :     This trigger is related to WC_Claim__c.obj
* Created Date :    24-Mar-2024
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
trigger WC_Claim_Trigger on WC_Claim__c (before update, after update){ // Added before Update for 3717802
    try{
        if(!BP_OHC_ByPassSetting__c.getInstance().WC_Shipment_Tracking_Trigger_By_Pass__c){
            // added for 3717802 Start
            if(Trigger.isBefore && Trigger.isUpdate){     
                WC_Claim_TriggerHandler.beforeUpdateHandler(Trigger.new,Trigger.oldMap);            
            }
            // added for 3717802 End
            if(Trigger.isAfter && Trigger.isUpdate){     
                WC_Claim_TriggerHandler.afterUpdateHandler(Trigger.new,Trigger.oldMap);            
            }
        }
    }catch(Exception ex){
        WC_ErrorLoggerClass.createErrorLog('WCMS','','WC_Claim_Trigger',ex,'',null,'WC_Claim_Trigger');
    }
}