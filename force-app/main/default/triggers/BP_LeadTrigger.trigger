/**
* TriggerName: BP_LeadTrigger
* DeveloperName: Vinoth Panneer Selvam
* Description: This Trigger will cover the OHC Lead Record functionality
* */
trigger BP_LeadTrigger on Lead (before insert, before update,after insert) {
    if(!BP_OHC_ByPassSetting__c.getInstance().BP_Lead_TriggerByPass__c) {
    
        if(trigger.isBefore) {
            if(trigger.isInsert) {
                BP_LeadTriggerHandler.onLeadInsert(trigger.new);
            }
            if(trigger.isUpdate) {
                BP_LeadTriggerHandler.onLeadUpdate(trigger.new, trigger.oldMap);
            }
        }
        if(trigger.isAfter){
            BP_LeadTriggerHandler.assignTerritoryToLead(trigger.new);
            //added by Saheli Pal US2403103
            BP_LeadTriggerHandler.updateCampaignName(trigger.new);
        }
    }
}