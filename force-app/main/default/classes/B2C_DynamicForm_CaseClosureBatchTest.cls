/***************************************************************************************************************************
Name: B2C_DynamicForm_CaseClosureBatchTest
Copyright © Philips
============================================================================================================================
Purpose: Test class for B2C_DynamicForm_CaseClosureBatch, B2C_DynamicForm_CaseClosureSchedule

============================================================================================================================
History
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula     	17/Oct/2025      Initial Creation (US-4009654)
***************************************************************************************************************************/

@isTest
public class B2C_DynamicForm_CaseClosureBatchTest {
    
    
    @testSetup
    static void setupData() {
        // Create a test user
        String uniqueUsername = 'esw_philips_chat_deploymen_test' + DateTime.now().getTime() + '@example.com';
        
        TW_Extraction_Detail__c ac = new TW_Extraction_Detail__c();
        ac.Boomi_Last_Extracted_Timestamp__c = System.now().addDays(-3);
        INSERT ac;
        
        User testUser = new User(
            Alias = 'testuser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = UserInfo.getProfileId(),
            TimeZoneSidKey = 'Asia/Kolkata',
            UserName = uniqueUsername,
            LastName = 'Test',
            FirstName = 'ESW_Philips_Chat_Deploymen_'
        );
        insert testUser;
        System.RunAs(testUser){
            
            
            String accRecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
            Account acc = new Account();
            acc.LastName = 'Test';
            acc.FirstName = 'Account';
            acc.PersonMobilePhone = '908908909';
            acc.PersonOtherCountry = 'India';
            acc.PersonEmail = 'Test123@gmail.com';
            acc.RecordTypeId = accRecordTypeID;
            insert acc;
            
            // Create a test case
            Case testCase = new Case(
                Origin = 'Phone',
                Status = 'New',
                WA_Country__c = 'IN',
                accountId = acc.Id,
                CreatedById = testUser.Id,
                LastModifiedById = testUser.Id
            );
            insert testCase;
            system.debug('Case Country => '+testCase.Country__c);
            // Create a custom setting record
            B2C_Concurrency_Batch__c setting = new B2C_Concurrency_Batch__c(
                B2C_Countries__c = 'IN',
                Name = 'IN',
                B2C_DCF_Date_Time__c = System.now().addDays(-1)
            );
            insert setting;
        }
    }
    
    
    @isTest
    static void testBatchExecution() {
        Test.startTest();
        B2C_DynamicForm_CaseClosureBatch batch = new B2C_DynamicForm_CaseClosureBatch('IN');
        Database.executeBatch(batch, 1);
        Test.stopTest();
    }
    
    @isTest
    static void testSchedulehExecution() {
        Test.startTest();
        String cronIndia = '0 0 20 * * ?'; // 8 PM IST
        System.schedule('IN_India batch', cronIndia, new B2C_DynamicForm_CaseClosureSchedule('IN'));
        
        Test.stopTest();
    }
    
    
}