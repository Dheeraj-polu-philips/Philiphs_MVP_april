/**
 * @Author  : Sameer Rath
 * @Date : 01/06/2020
 * @Project: Oral Health care
 *  @Description  : This trigger will work for OHC related Opportunities only. 
 *                  Before delete - It will Check for order line(s)
 *                  Insert & Update - Auto stamp the close date according to OHC Calender. 
    @Test Class : BP_OHCTestCheck
 * */
trigger BP_OHCOpportunity on Opportunity (before insert, before update, before delete) {
  
    if(!BP_OHC_ByPassSetting__c.getInstance().BP_Opportunity_TriggerByPass__c)
    {
                

          if(trigger.isDelete){
        BP_OHCOpportunityHelper.restrictSORelatedOpp(trigger.old);
    }
    else if(trigger.isInsert){
        if(trigger.isBefore) {
            BP_OHCOpportunityHelper.assignCountryISOCode(trigger.New);
        }
        BP_OHCOpportunityHelper.insertOpp(trigger.New);
       
    }
    else if(trigger.isUpdate){
        BP_OHCOpportunityHelper.updateCloseDate(trigger.new,trigger.oldMap);
         BP_OHCOpportunityHelper.quotaCheckOnUpdate(trigger.new,trigger.oldMap);
       
    }
    }
    
    }