/***********************************************************************************************
Name: BP_UpdatedLastCalledOnBatch
Date: 28 July 2025
Author : Sayali Jogee
Purpose: This class will update the last Called On Field of Existing Account based on the lastest endDate of Visit. 
Test Class:  BP_UpdatedLastCalledOnBatchTest 
Execute it one time : 
BP_UpdatedLastCalledOnBatch batch = new BP_UpdatedLastCalledOnBatch();
Database.executeBatch(batch,200);
**************************************************************************************************/
global class BP_UpdatedLastCalledOnBatch implements Database.Batchable<SObject>, Database.Stateful{
    
    private Map<Id, Datetime> accountToVisitEndDate; 
    
	 global Database.QueryLocator start(Database.BatchableContext bc) {
        accountToVisitEndDate = new Map<Id, Date>();

        return Database.getQueryLocator([ SELECT id,BP_Account__c,BP_End__c FROM BP_Visit__c 
                                         WHERE BP_Account__c != null 
                                         and BP_Status__c='Completed' 
                                         and BP_Type_Of_Contact__c = 'Call'
                                         and  BP_Account__r.BP_is_OHC_Account__c =true 
                                         and BP_Account__r.BP_Market__c = 'DACH'
                                         order by BP_End__c Desc
        ]); 
    }
    
     global void execute(Database.BatchableContext bc, List<BP_Visit__c> scope) {
         system.debug('scope-->'+scope);
        for (BP_Visit__c vist : scope) {
            system.debug('vist---->'+vist);
            if (vist.BP_Account__c != null) {
                system.debug('Before accountToVisitEndDate--->'+accountToVisitEndDate);
                if (!accountToVisitEndDate.containsKey(vist.BP_Account__c)) {                 
                    accountToVisitEndDate.put(vist.BP_Account__c,  Date.ValueOf(vist.BP_End__c));
                    System.debug('After accountToVisitEndDate--->'+accountToVisitEndDate);
                }         
            }         
        }
        
        List<Account> accountsToUpdate = new List<Account>();
        for (Id accountId : accountToVisitEndDate.keySet()) {
            accountsToUpdate.add(new Account(Id = accountId, BP_Last_Called_On__c = Date.ValueOf(accountToVisitEndDate.get(accountId))));
        	System.debug('accountsToUpdate->'+accountsToUpdate);
        } 

        if (!accountsToUpdate.isEmpty()) {
            try { 
                Database.update(accountsToUpdate, false); 
            } 
            catch (DmlException e) 
            { 
                System.debug('Error updating Accounts: ' + e.getMessage()); 
            }
        }  
    }
    
     global void finish(Database.BatchableContext bc) {
	//This is empty as we don't need to perform anything in finish method of batch class.
    }
}