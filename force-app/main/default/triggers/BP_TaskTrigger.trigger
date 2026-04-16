/**
* @Author  : Tania Bhattacharjee
* @Date : 07/09/2020
* @Project: Oral Health care
* @Description  : This Trigger runs on Insert and update of BP_tasks.
* */
trigger BP_TaskTrigger on Task (before insert,before update) {
    //Bypass B2C_CAPA_AbandonedChats_Batch Class  
    if(!BP_OHC_ByPassSetting__c.getInstance().Task_TriggerByPass__c) {
        
        If (Trigger.isBefore && B2C_CAPA_AbandonedChats_Batch.BypassAbandonedChatEmail ){
            return;
        }
        if(Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)){
            BP_TaskMarketValidation.checkTaskMarket(Trigger.New,'Task');                        
        }    
    }            
}