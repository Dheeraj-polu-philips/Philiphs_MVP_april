@isTest
private class PersonAccountDelete_Test {
	@isTest
   	static void testDeleteAccounts() {
       	Account objacc = new Account();
        objacc.FirstName = 'TestFirst';
        objacc.LastName = 'TestLast';
        objacc.recordTypeId = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        objacc.PTP_User__c = true;
        Insert objacc;
                
        Account objacc2 = new Account();
        objacc2.FirstName = 'TestFirst';
        objacc2.LastName = 'TestLast';
        objacc2.recordTypeId = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        objacc2.PTP_User__c = true;
        Insert objacc2;
                
       	Account objacc3 = new Account();
        objacc3.FirstName = 'TestFirst';
        objacc3.LastName = 'TestLast';
        objacc3.recordTypeId = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        objacc3.PTP_User__c = true;
        Insert objacc3;
        
        Case objcase = new Case();
        objcase.AccountId = objacc.Id;
        objcase.Status = 'Open';
        objcase.origin = 'Phone';
        Insert objcase;
        
        Case objcase2 = new Case();
        objcase2.AccountId = objacc3.Id;
        objcase2.recordTypeId = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByName().get('Product Tester').getRecordTypeId();
        Insert objcase2;
                 
    	Test.startTest();
       	PersonAccountDelete_Batch batch = new PersonAccountDelete_Batch();
        Database.executeBatch(batch, 200);
      	Test.StopTest();
        } 
}