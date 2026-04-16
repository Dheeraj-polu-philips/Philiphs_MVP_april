/*
Name: BP_VisitTrigger
Copyright © Philips
==========================================================================================================================================
Purpose: Trigger on BP_Visit__c Object 
==========================================================================================================================================
Test Class:  BP_VisitTriggerHandler_Test 
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0         Hrishikesh Upadhye      11-Jan-2024      Delete related Event after deletion of Visit record

************************************************************************************************************/
trigger BP_VisitTrigger on BP_Visit__c (before delete) {
	if(Trigger.isBefore && Trigger.isDelete){
         BP_VisitTriggerHandler.DeleteRelatedEvent(Trigger.Old);
      }
}