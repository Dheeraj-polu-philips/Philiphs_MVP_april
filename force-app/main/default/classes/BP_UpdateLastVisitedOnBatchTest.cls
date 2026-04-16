/***************************************************************************************************************************
Name: BP_UpdateLastVisitedOnBatchTest
Date:24 July 2024
Author : Esoof Shaik
Purpose: This class will cover apex Class:  BP_UpdateLastVisitedOnBatchTest 
***************************************************************************************************************************/
@isTest
public class BP_UpdateLastVisitedOnBatchTest {
    @testSetup
    static void setupTestData() {
        Test.startTest(); 
        // insert account
        Account acct1 = new Account(Name='Test1',BillingPostalCode='8952',BP_is_OHC_Account__c = true,  BillingCity = 'Minipolis',
                                    BillingCountry='Switzerland',BP_Sales_Group__c = 'Spain',BP_Customer_Type__c= 'Iberia Distributor',
                                    BP_OHC_Email__c='test123@gmail.com',BP_Language__c='English',BillingCountryCode='CH',BP_Market__c='Iberia', phone = '123456');
        Account acct2 = new Account(Name='Test2',BillingPostalCode='8952',BP_is_OHC_Account__c = true,  BillingCity = 'Minipolis',
                                    BillingCountry='Switzerland',BP_Sales_Group__c = 'Spain',BP_Customer_Type__c= 'Iberia Distributor',
                                    BP_OHC_Email__c='test1235@gmail.com',BP_Language__c='English',BillingCountryCode='CH',BP_Market__c='Iberia', phone = '123456');
        insert new List<Account>{acct1, acct2};
            
         //insert contact
        Contact cont1 = new Contact(FirstName='John', LastName='Doe',Email = 'JohnDoe@test.com', AccountId=acct1.Id);
        Contact cont2 = new Contact(FirstName='Jane', LastName='Smith',Email = 'JaneSmith@test.com', AccountId=acct2.Id);
        insert new List<Contact>{cont1, cont2};
            
        //insert event
        Event evt1 = new Event(WhatId =acct1.Id, WhoId=cont1.Id, DurationInMinutes =1,ActivityDateTime=system.now()-1);
        Event evt2 = new Event(WhatId =acct2.Id, WhoId=cont2.Id,DurationInMinutes=1,ActivityDateTime=system.now()-1);
        insert new List<Event>{evt1, evt2};
            Test.stopTest();
    }
    
    @isTest
    static void testBatchExecution() {
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName', 'LastName', pf.Id);
        insert ohcDACHUser;        
        system.runAs(ohcDACHUser)
        {
            Test.startTest();
            BP_UpdateLastVisitedOnBatch batch = new BP_UpdateLastVisitedOnBatch();
            system.debug('batchSize----->'+batch);
            Database.executeBatch(batch, 200);
            Test.stopTest(); 
        }
    }
    
    @isTest
    static void testScheduleBatchExecution() {
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName', 'LastName', pf.Id);
        insert ohcDACHUser;        
        system.runAs(ohcDACHUser)
        {
            Test.startTest();
            // Schedule the batch job
            String cronExp1 = '59 59 23 * * ? *';
            System.schedule('Testing Update LastVisitedOn AccountContactEvents12', cronExp1, new BP_ScheduleUpdateLastVisitedOnBatch());
            Test.stopTest();
        }
    }
}