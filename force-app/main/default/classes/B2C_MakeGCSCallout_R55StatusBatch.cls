/*****
ClassName:     B2C_MakeGCSCallout_R55StatusBatch 
Description:   This class is written to Make GCS callout for R55Status Outbound Error Logs 
Author:        Ajay Chandraferi
Last Modified: 28th Jan 2016
*****/

global class B2C_MakeGCSCallout_R55StatusBatch implements Database.Batchable<sObject>,Database.AllowsCallouts{
	
    set<Id> calloutCaseIds = new set<id>();
    global B2C_MakeGCSCallout_R55StatusBatch(set<Id> caseIds){
        calloutCaseIds = caseIds;
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query ='SELECT Id, CaseNumber FROM Case where  Id IN: calloutCaseIds';               
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, list<sObject> scope){
    	B2C_WorkorderInvokeService.isB2C_ReprocessOutboundErrrorLogsBatchRunning = true;
    	set<id> caseIds =  new set<Id>();
        // As we have a callout in batch class batch scope always should be 1
        Id caseId = ((Case)scope[0]).id;
        caseIds.add(caseId);
        Map<Id,Boolean> insertOperation = new Map<Id,Boolean>{ caseId => false};
        B2C_WorkorderInvokeServiceGCS.sendGCSRequest_NoFuture(caseIds, insertOperation);
    }
    
    global void finish(Database.BatchableContext BC){
        
    }
   
}