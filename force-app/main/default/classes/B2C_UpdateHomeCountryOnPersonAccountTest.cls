/*===================================================================================
* Class :          	B2C_UpdateHomeCountryOnPersonAccountTest
* Author :           Neha Wakchaware 
* Version :         1.0
* Description :     Created as per requirement mentioned in US2153992
* Created Date :    27th July 2022  
* Iteration :       1
* Date Modified             Modified By                    Description of the update
2nd August 2022           Neha Wakchaware        
==================================================================================*/
@isTest
public class B2C_UpdateHomeCountryOnPersonAccountTest {
    
    @testSetup 
    static void createAccountData() { 
        String accRecTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        List<Account> lstAccount= new List<Account>();
        
        Account acc1 = new Account();
        acc1.LastName ='AccountName1';
        acc1.PersonMailingCountry = 'India';
        acc1.RecordTypeId = accRecTypeId;
        insert acc1;
        Test.setCreatedDate(acc1.Id, DateTime.newInstance(2022,02,02));
        
        Account acc2 = new Account();
        acc2.LastName ='Accounttest11';
        acc2.BillingCountry = 'Canada';
        acc2.RecordTypeId = accRecTypeId;                
        insert acc2;
        Test.setCreatedDate(acc2.Id, DateTime.newInstance(2022,02,02));
        
        Account acc3 = new Account();
        acc3.RecordTypeId = accRecTypeId;
        acc3.LastName ='AccountName22';
        acc3.ShippingCountry = 'Austria';
        insert acc3;
        Test.setCreatedDate(acc3.Id, DateTime.newInstance(2022,02,02));
        
        
        Account acc4 = new Account();
        acc4.LastName ='AccountName33';
        acc4.RecordTypeId = accRecTypeId;
        insert acc4;
        Test.setCreatedDate(acc4.Id, DateTime.newInstance(2022,02,02));
        
        Account acc5 = new Account();
        acc5.LastName ='AccountName44';
        acc5.PersonMailingCountry = 'India';
        acc5.PersonOtherCountry = 'India';
        acc5.RecordTypeId = accRecTypeId;  
        insert acc5;
        Test.setCreatedDate(acc5.Id, DateTime.newInstance(2022,02,02));
        
        Account acc6 = new Account();
        acc6.LastName ='AccountName55';
        acc6.Alternate_Country__c = 'India';
        acc6.RecordTypeId = accRecTypeId;  
        insert acc6;
        Test.setCreatedDate(acc6.Id, DateTime.newInstance(2022,02,02));
        
    }
    
    public static testMethod void updateAccounts() {
        List<Account> fetchAccountList = [Select Id,BillingCountry ,Alternate_Country__c,PersonMailingCountry, ShippingCountry,PersonOtherCountry From Account];
        Test.startTest();
        B2C_UpdateHomeCountryOnPersonAccount c = new B2C_UpdateHomeCountryOnPersonAccount();
        Database.executeBatch(c);
        Test.stopTest();
        List<Account> accUpdatedList = [SELECT Id,PersonOtherCountry FROM Account where PersonOtherCountry != Null ];
        System.assertEquals(accUpdatedList.size(),5);
    }
    
}