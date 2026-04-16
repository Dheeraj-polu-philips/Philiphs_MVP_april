/**
* @Author  : Sameer Rath
* @Date : 01/06/2020
* @Project: Oral Health care
*  @Description  : This trigger will work for OHC related order product(s). 
*                  Before context - It will load opportunity information
*                  after context - It will roll up all the amount and quantity on opportunity and account level.
@Test Class : BP_OHCTestCheck
* */
trigger BP_OrderProdTrigger on OrderItem (before insert,before update, after insert, after update, after delete) {
    
    if(!BP_OHC_ByPassSetting__c.getInstance().BP_OrderItem_TriggerByPass__c) {
        if(trigger.isBefore && trigger.isInsert){
            BP_OrderitemTriggerHelper.assignOpportunity(trigger.new);
            BP_OrderitemTriggerHelper.SetPriceBookEntry(trigger.new);
            //Added By Jagadesh - US:3644299
            BP_OrderitemTriggerHelper.rollupOppNegitive(trigger.new);
            
           
            //Abhinaba Poddar:02-Mar-2023:Added for US-2545180
            
        }
       
        //Added By Jagadesh - US:3644299
        if(trigger.isBefore && trigger.isUpdate){
            BP_OrderitemTriggerHelper.rollupOppNegitive(trigger.new);
        }
        
        if(trigger.isAfter){
        //Jagadeesh Kumar:06-Nov-2025:Added code for US4035963: Line no 31 to 34
            if(Trigger.isUpdate || Trigger.isDelete)
            BP_OrderitemTriggerHelper.recalculateOpportunity(trigger.new, trigger.oldMap, Trigger.isDelete);
            
            if(Trigger.isUpdate || Trigger.isInsert)
            BP_OrderitemTriggerHelper.rollupOnOpportunity(trigger.new,trigger.oldMap,trigger.isInsert,trigger.isUpdate); 
            
            //Start :US 2700372 and US 2700378
            if(trigger.isInsert){
                BP_OrderitemTriggerHelper.updateAccountBasedOnPrd(trigger.new);
            }
            //END :US 2700372 and US 2700378
        }
        
    }
    
}