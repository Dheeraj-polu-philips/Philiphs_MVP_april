/*****
ClassName:     B2C_MakeWorkShopCallout_StatusBatch 
Description:   This class is written to Make Workshop callout for Outbound Error Logs 
Author:        Ajay Chandraferi
Last Modified: 28th Jan 2016
*****/

global class B2C_MakeWorkShopCallout_StatusBatch implements Database.Batchable<sObject>,Database.AllowsCallouts{
	
    set<Id> calloutCaseIds = new set<id>();
    global B2C_MakeWorkShopCallout_StatusBatch(set<Id> caseIds){
        calloutCaseIds = caseIds;
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query ='SELECT Id, CaseNumber FROM Case where  Id IN: calloutCaseIds';               
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, list<sObject> scope){
    	B2C_WorkorderInvokeService.isB2C_ReprocessOutboundErrrorLogsBatchRunning = true;
    	map<id,case> caseIds =  new map<id,case>();
        // As we have a callout in batch class batch scope always should be 1
        Id caseId = ((Case)scope[0]).id;
        caseIds.put(caseId,(Case)scope[0]);
        Map<Id,Boolean> insertOperation = new Map<Id,Boolean>{ caseId => false};
        B2C_WorkorderInvokeService.sendWorkOrderRequest_NoFuture(caseIds,insertOperation); 
    }
    
    global void finish(Database.BatchableContext BC){
        
    }
   
}