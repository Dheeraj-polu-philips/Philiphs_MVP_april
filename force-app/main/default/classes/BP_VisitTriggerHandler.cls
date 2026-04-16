/*
Name: BP_VisitTriggerHandler
Copyright © Philips
==========================================================================================================================================
Purpose: Trigger on BP_Visit__c Object 
==========================================================================================================================================
Test Class:  BP_VisitTriggerHandler_Test 
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0         Hrishikesh Upadhye      11-Jan-2024      Delete related Event after deletion of Visit record

************************************************************************************************************/
public without sharing class BP_VisitTriggerHandler {
    public static Boolean alreadyExecuted = false;
    
	//Delete related Event record after deleting Visit record.
    public static void deleteRelatedEvent(List<BP_Visit__c> oldList){
        alreadyExecuted = true;
        Set<Id> visitIdSet = new Set<Id>();
        Id accId;
        Account accRec = new Account();
        for(BP_Visit__c visitRec : oldList){
             visitIdSet.add(visitRec.Id);
             accId = visitRec.BP_Account__c;
         }
        
        if(!BP_EventTriggerHandler.alreadyExecuted){
            List<Event> eventList = new List<Event>([SELECT id,BP_RelatedVisit__c FROM Event WHERE BP_RelatedVisit__c IN :visitIdSet]);
            if(!eventList.isEmpty()){
                delete eventList;
            }
            List<BP_Visit__c> visitRecList = [SELECT id,BP_Account__c,BP_End__c,BP_Type_Of_Contact__c FROM BP_Visit__c 
                                              WHERE BP_Account__c =:accId and BP_Status__c='Completed' and
                                              Id Not IN:visitIdSet and BP_Type_Of_Contact__c='Visit'  order by BP_End__c Desc];
            
            List<BP_Visit__c> callRecList = [SELECT id,BP_Account__c,BP_End__c,BP_Type_Of_Contact__c FROM BP_Visit__c 
                                             WHERE BP_Account__c =:accId and BP_Status__c='Completed' and
                                             Id Not IN:visitIdSet and BP_Type_Of_Contact__c='Call' order by BP_End__c Desc];
            
            if(visitRecList.isEmpty() && callRecList.isEmpty()){
                accRec.Id = accId;
                accRec.BP_Last_Visited_On__c = null;
                accRec.BP_Last_Called_On__c = null;
                update accRec;
            }
            else{
                accRec.Id = accId;
                if(!visitRecList.isEmpty()){
                    accRec.BP_Last_Visited_On__c =  Date.newInstance(visitRecList[0].BP_End__c.year(), visitRecList[0].BP_End__c.month() , visitRecList[0].BP_End__c.day());
                }
                else{
                    accRec.BP_Last_Visited_On__c = null;
                }
                if(!callRecList.isEmpty()){
                    accRec.BP_Last_Called_On__c = Date.newInstance(callRecList[0].BP_End__c.year(), callRecList[0].BP_End__c.month() , callRecList[0].BP_End__c.day()); }
                else{ accRec.BP_Last_Called_On__c = null; }
                update accRec;
            }
            
        }   
    }
}