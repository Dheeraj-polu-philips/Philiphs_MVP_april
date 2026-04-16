/*************************************************************************
* @ClassName : BP_ContactTriggerHandler_Test
* @Description :  Test class for BP_ContactTriggerHandler
* @Author : Vinoth Panneer Selvam 
* @CreateDate: 19/09/2022   
*************************************************************************/
@isTest
public class BP_ContactTriggerHandler_Test {
    // to test the ohc contact currency iso code
    static testMethod void testOhcContactISOCode() {
        
        User u = new User(
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
            LastName = 'last',
            Email = 'puser000@amamama.com',
            Username = 'puser000@amamama.com' + System.currentTimeMillis(),
            CompanyName = 'TEST',
            Title = 'title',
            Alias = 'alias',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US'
        );
        system.runAs(u) {
            Test.startTest();
            Account testBusAccount = new Account();
            testBusAccount.Name = 'TEST Account';
            testBusAccount.BP_Market__c = 'NAM';
            testBusAccount.BP_is_OHC_Account__c = true;
            testBusAccount.BillingCountry = 'United States';
            testBusAccount.BillingPostalCode = '90407-5473';
            testBusAccount.BillingCity = 'Minipolis';
            insert testBusAccount;
            
            Contact con = new Contact();
            con.LastName = 'Test Contact';
            con.AccountId = testBusAccount.Id;
            con.BP_Market__c = 'NAM';
            insert con;  
            
            con.BP_Market__c = 'NAM';
            con.BP_DP_Role__c = 'Dentist';
            update con;
            Test.stopTest();
        }
        
    }
}