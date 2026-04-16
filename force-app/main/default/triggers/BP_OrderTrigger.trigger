/**
* @Author  : Vinoth Panneer Selvam
* @Date : 15/09/2022
* @Project: Oral Health care
*  @Description  : This trigger will work for OHC related order(s). 
@Test Class : BP_OrderTriggerHandler_Test
* */
trigger BP_OrderTrigger on Order (before insert,after insert,after update) {
    if(!BP_OHC_ByPassSetting__c.getInstance().BP_Order_TriggerByPass__c) {
        
        if(trigger.isInsert && trigger.isBefore) {
            BP_OrderTriggerHandler.onBeforeInsert(trigger.new);
        }
        if(Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate)){
            List<Order> newOrders = (List<Order>)Trigger.New;
            Map<Id,Order> oldMap = Trigger.isUpdate ? (Map<Id,Order>)Trigger.oldMap : null;
            BP_OrderTriggerHandler.updateWebHelpCheckboxOnAccount(Trigger.isInsert, newOrders, oldMap);
        }
    }
   
}