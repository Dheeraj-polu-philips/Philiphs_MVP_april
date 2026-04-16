/*****************************************************************************************************************************
  @Author  : Hrishikesh Upadhye
* @Date : 27-May-2025
* @Project: Oral Health care
* @Description  : Trigger on BP_Dedicated_Functional_Office__c to handle validation in SFDC for OHC. 
* @Test Class : BP_DedicatedFunctionalOfficeTriggerTest
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0		    Hrishikesh Upadhye		27-May-2025		 Initial
*****************************************************************************************************************************/
trigger BP_DedicatedFunctionalOfficeTrigger on BP_Dedicated_Functional_Office__c (before insert,before update) {
    if(Trigger.isBefore && (Trigger.isInsert || trigger.isUpdate) ){
             BP_DedicatedFunctionalOfficeHandler.validationMethod(Trigger.new);
      }
}