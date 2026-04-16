/******************************************************************************************************************************************
Name: BP_EventTriggerHandler
Copyright © Philips
==========================================================================================================================================
Purpose: Sync Visit record with related Event record. 
==========================================================================================================================================
Test Class:  BP_VisitTriggerHandler_Test 
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0         Hrishikesh Upadhye      09/Jan/2024      Sync Visit record with related Event record.(US - 2951349) 
******************************************************************************************************************************************/
public without sharing class BP_EventTriggerHandler {
    public static Boolean alreadyExecuted = false;
    
    //To sync Visit record with related Event record
    public static void syncWithVisit(List<Event> newEventList,Map<id,Event> oldEventMap){
        Id evtRecordTypeId = Schema.SObjectType.Event.getRecordTypeInfosByDeveloperName().get('BP_Record').getRecordTypeId();
		Set<Id> visitIds = new Set<Id>();
        Map<Id,Event> visitIdEventMap = new Map<Id,Event>();
        
        List<BP_Visit__c> visitToUpdate = new List<BP_Visit__c>();
        for(Event newEvent : newEventList){
            if(newEvent.RecordTypeId == evtRecordTypeId
               && newEvent.BP_RelatedVisit__c != null
               && (newEvent.StartDateTime != oldEventMap.get(newEvent.Id).StartDateTime
               || newEvent.EndDateTime != oldEventMap.get(newEvent.Id).EndDateTime) ){
                   visitIds.add(newEvent.BP_RelatedVisit__c);
                   visitIdEventMap.put(newEvent.BP_RelatedVisit__c,newEvent);
               }
        }
        
        if(!visitIdEventMap.isEmpty()){
            List<BP_Visit__c> visitList = [Select id,BP_Start__c,BP_End__c,BP_Status__c from BP_Visit__c where Id IN :visitIdEventMap.keySet()];
            for(BP_Visit__c visitRec : visitList){
                visitRec.BP_Start__c = visitIdEventMap.get(visitRec.Id).StartDateTime;	
                visitRec.BP_End__c = visitIdEventMap.get(visitRec.Id).EndDateTime;
                visitToUpdate.add(visitRec);
            }
        }
        
        if(visitToUpdate.size() > 0){
            update visitToUpdate;
        }
    }
    
    //Delete related Visit record after deleting Event record.
    public static void deleteRelatedVisit(List<Event> newList){
        Set<Id> setIds = new Set<Id>();
        Id accId;
        alreadyExecuted = true;
        Id evtRecordTypeId = Schema.SObjectType.Event.getRecordTypeInfosByDeveloperName().get('BP_Record').getRecordTypeId();
		for(Event eventRec : newList){
            if(eventRec.RecordTypeId == evtRecordTypeId
               && eventRec.BP_RelatedVisit__c != null){
                    setIds.add(eventRec.BP_RelatedVisit__c);
                   	accId = eventRec.AccountId;
               }     
        }
        if(!setIds.isEmpty() && !BP_VisitTriggerHandler.alreadyExecuted){
            List<BP_Visit__c> visitList = new List<BP_Visit__c>([SELECT id FROM BP_Visit__c WHERE Id IN :setIds]);
            if(!visitList.isEmpty()){
                delete visitList;
            }
            
            List<BP_Visit__c> visitRecList = [SELECT id,BP_Account__c,BP_End__c,BP_Type_Of_Contact__c FROM BP_Visit__c 
                                              WHERE BP_Account__c =:accId and BP_Status__c='Completed' and
                                              Id Not IN:setIds order by BP_End__c Desc];
            Account accRec = new Account();
            
            List<BP_Visit__c> callRecList = [SELECT id,BP_Account__c,BP_End__c,BP_Type_Of_Contact__c FROM BP_Visit__c 
                                             WHERE BP_Account__c =:accId and BP_Status__c='Completed' and
                                             Id Not IN:setIds and BP_Type_Of_Contact__c='Call' order by BP_End__c Desc];
            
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