/**
* @Author  : Tania Bhattacharjee
* @Date : 07/09/2020
* @Project: Oral Health care
* @Description  : This Trigger runs on Insert and update of BP_events.
* */
trigger BP_EventTrigger on Event (before insert,before Update,after update, before delete) {
    
    if(!BP_OHC_ByPassSetting__c.getInstance().Event_TriggerByPass__c) {
        
        if(Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)){
            BP_TaskMarketValidation.checkTaskMarket(Trigger.New,'Event');
        }
        
        if(Trigger.isAfter && Trigger.isUpdate){
           BP_EventTriggerHandler.syncWithVisit(Trigger.New,Trigger.OldMap);
        }
        
        if(Trigger.isBefore && Trigger.isDelete){
          BP_EventTriggerHandler.DeleteRelatedVisit(Trigger.Old);
        }
    }
    
   
}