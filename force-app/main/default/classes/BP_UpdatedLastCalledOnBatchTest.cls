/***************************************************************************************************************************
Name: BP_UpdatedLastCalledOnBatchTest
Date:29 July 2024
Author : Sayali Jogee
Purpose: This class will cover apex Class:  BP_UpdatedLastCalledOnBatch 
***************************************************************************************************************************/
@isTest(seeAllData=false)
public class BP_UpdatedLastCalledOnBatchTest {
    
    static final String SALES_AGENT='BP_Sales Agent';
    static final String ADMIN_DACH_PERMISSION='BP_AdminDACH';
    static final String DACH_PERMISSION ='BP_DACH_Market';
    static final String DACH_MARKET ='DACH';
    
	@testSetup
    static void setupTestData() {
        
        Profile pf=BP_TestSetup.profileName(SALES_AGENT);
        User dachUser = BP_TestSetup.createUser('TestUser', 'Test',pf.Id );
        dachUser.BP_Market__c = DACH_MARKET;    
        insert dachUser;
        
        System.runAs(dachUser)
        {
            Test.startTest(); 
            // insert account
            Account acct1 = new Account(Name='Test1',BillingPostalCode='8952',BP_is_OHC_Account__c = true,  
                                        BillingCity = 'Minipolis',
                                        BillingCountry='Germany',BP_Sales_Group__c = 'DACH',BP_Customer_Type__c= 'Group Practice',
                                        BP_OHC_Email__c='test123@gmail.com',BP_Language__c='English',
                                        BillingCountryCode='DE',BP_Market__c= 'DACH', phone = '123456');
            insert acct1;
            
            
            BP_Visit__c visitRec = new BP_Visit__c(BP_Account__c= acct1.Id,
                                                   BP_TypeOfActivity__c='Presentation',
                                                   BP_Type_Of_Contact__c='Call',
                                                   BP_Status__c='Completed' ,
                                                   BP_Start__c=DateTime.NOW().addMinutes(-30) ,
                                                   BP_TopicsDiscussed__c = 'Sonic technology',
                                                   BP_ResultsOfActivity__c	 = 'service',
                                                   BP_End__c=DateTime.NOW().addMinutes(-5));
            insert visitRec;
            System.debug('visitRec-->'+visitRec);
            
            Event evt1 = new Event(WhatId =acct1.Id, DurationInMinutes =1,ActivityDateTime=system.now()-1);
            Event evt2 = new Event(WhatId =acct1.Id, DurationInMinutes=1,ActivityDateTime=system.now()-1);
            insert new List<Event>{evt1, evt2};
                
                Test.stopTest();
        }
    }
    
    @isTest
    static void testBatchExecution() {
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName', 'LastName', pf.Id);
        insert ohcDACHUser;        
        system.runAs(ohcDACHUser)
        {
            Test.startTest();
            BP_UpdatedLastCalledOnBatch batch = new BP_UpdatedLastCalledOnBatch();
            system.debug('batchSize----->'+batch);
            Database.executeBatch(batch, 200);
            Test.stopTest(); 
        }
    }
    
}