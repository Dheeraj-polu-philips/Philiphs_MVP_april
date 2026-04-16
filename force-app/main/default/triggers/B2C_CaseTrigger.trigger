/**
@Triggername :   B2C_CaseTrigger
@Description :   This trigger captures events on cases and invokes service classes based on conditions.
**/
trigger B2C_CaseTrigger on Case (before insert,before update, after insert,after update) {
    //if(System.Label.B2C_CaseTriggerNewLogic == 'YES' && !B2C_CaseTriggerHandler.runTestCode){ //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code
        //Bypass B2C_CAPA_AbandonedChats_Batch Class  
        if(B2C_CAPA_AbandonedChats_Batch.BypassAbandonedChatEmail) {
            return;
        }
        if(trigger.isBefore) {
            B2C_CaseTriggerHandler.beforeTrigger(trigger.new, trigger.old, trigger.newMap, trigger.oldMap);
        }
        if(trigger.isAfter) {
            B2C_CaseTriggerHandler.afterTrigger(trigger.new, trigger.old, trigger.newMap, trigger.oldMap);
        }
    //}    
}