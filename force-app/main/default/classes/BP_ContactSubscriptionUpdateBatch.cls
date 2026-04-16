/*
  @Author  : Hrishikesh Upadhye
* @Date : 19/06/2024
* @Project: Oral Health care
* @Description  : This batch class used to uncheck Subscription Requested on Contact after 15 days. 
@Test Class : BP_ContactSubscriptionUpdateBatchTest
 * */
global without sharing class BP_ContactSubscriptionUpdateBatch implements Database.Batchable<sObject> , Database.Stateful,Schedulable {
	global Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'Select id,BP_Is_OHC_Contact__c,BP_SubscriptionRequested__c, BP_SubscriptionRequestedDate__c, BP_IsSubscriptionLocked__c';
            query+=' from Contact where BP_SubscriptionRequested__c=true and BP_IsSubscriptionLocked__c = true and BP_SubscriptionRequestedDate__c < LAST_N_DAYS:15';
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext bc, List<Contact> conList) {
        List<Contact> updateContacts = new List<Contact>();
        for(Contact conRec:conList){
            conRec.BP_IsSubscriptionLocked__c = false;
            updateContacts.add(conRec);
        }
        update updateContacts;
    }
    
    global void finish(Database.BatchableContext bc) {
        System.debug('BP_ContactSubscriptionUpdateBatch finish ');
    }
    
    public void execute(SchedulableContext context){
        BP_ContactSubscriptionUpdateBatch batchJob = new BP_ContactSubscriptionUpdateBatch();
        Database.executeBatch(batchJob,200); 
	}
}