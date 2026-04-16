trigger BP_StandardActivityTrigger on BP_Activities__c (before insert,after insert,after update) {
        
        if(!BP_OHC_ByPassSetting__c.getInstance().BP_StandardActivities_TriggerByPass__c) {
        
            if(trigger.isAfter && trigger.isInsert )
        {
            BP_StdActivityTrigHelper.updateLastContactedOnAccount(trigger.new,trigger.oldMap,false,true);
        }
        if(trigger.isAfter && trigger.isUpdate)
        {
            BP_StdActivityTrigHelper.updateLastContactedOnAccount(trigger.new,trigger.oldMap,true,true);
        }
        if(trigger.isBefore && trigger.isInsert )
        {
            BP_StdActivityTrigHelper.ohcFieldPopulate(trigger.new,trigger.oldMap,false,false);
        }
            
        }
        
        
}