/***********************************************************************************************
Name: BP_UpdateLastVisitedOnBatch
Date:19 July 2024
Author : Esoof Shaik
Purpose: This class will  update the last visited on field of Account & Contact based on the lastest endDate of Event. 
Test Class:  BP_UpdateLastVisitedOnBatchTest 
**************************************************************************************************/
global class BP_UpdateLastVisitedOnBatch implements Database.Batchable<SObject>, Database.Stateful {
    private Map<Id, Date> accountToLastEventDate; 
    private Map<Id, Date> contactToLastEventDate;

    global Database.QueryLocator start(Database.BatchableContext bc) {
        accountToLastEventDate = new Map<Id, Date>();
        contactToLastEventDate = new Map<Id, Date>(); 

        return Database.getQueryLocator([ 
            SELECT AccountId, WhoId, ActivityDate,EndDate,Activity_Created_Date_Time__c,CreatedDate 
            FROM Event
            WHERE (AccountId != null OR WhoId != null) and Account.BP_Market__c !='DACH'  
            and Account.BP_is_OHC_Account__c =true and EndDate < TODAY order by endDate DESC
        ]); 
    }

    global void execute(Database.BatchableContext bc, List<Event> scope) {
        for (Event evt : scope) {
            if (evt.AccountId != null) {
                if (!accountToLastEventDate.containsKey(evt.AccountId)) {                 
                    accountToLastEventDate.put(evt.AccountId, evt.EndDate);
                }
                if (evt.WhoId != null && evt.WhoId.getSObjectType() == Contact.SObjectType && !contactToLastEventDate.containsKey(evt.WhoId)) {
                    contactToLastEventDate.put(evt.WhoId, evt.EndDate);
                    
                }
            }         
        }
        
        List<Account> accountsToUpdate = new List<Account>();
        for (Id accountId : accountToLastEventDate.keySet()) {
            accountsToUpdate.add(new Account(Id = accountId, BP_Last_Visited_On__c = accountToLastEventDate.get(accountId)));
        } 

        List<Contact> contactsToUpdate = new List<Contact>();
        for (Id contactId : contactToLastEventDate.keySet()) {
            contactsToUpdate.add(new Contact(Id = contactId, BP_Last_Visited_On__c = contactToLastEventDate.get(contactId)));
        }
        
        if (!accountsToUpdate.isEmpty()) {
            try { Database.update(accountsToUpdate, false); } catch (DmlException e) { System.debug('Error updating Contacts: ' + e.getMessage()); }
        }
        if (!contactsToUpdate.isEmpty()) {
            try { Database.update(contactsToUpdate, false); } catch (DmlException e) { System.debug('Error updating Contacts: ' + e.getMessage()); }
        }       
    }

    global void finish(Database.BatchableContext bc) {
	//This is empty as we don't need to perform anything in finish method of batch class.
    }
}