/*===================================================================================
* Class :          	D2B_WebToCaseService_Test 
* Author :          Srijan Saurya 
* Version :         1.0
* Description :     This is test class for D2B_WebToCaseService_Test
* Created Date :    1-Feb-2022
* Iteration :       1
* Date Modified             Modified By             Description of the update
* 1-Feb-2022 			   Srijan Saurya			US#1654133 - Creating the class
==================================================================================*/
@isTest
public class D2B_WebToCaseService_Test {
    @testSetup static void setupMethod(){
        Account acc = new Account();
        recordType accRT = [SELECT Id FROM RecordType WHERE sObjectType='Account' AND Name='Business Account'];
        acc.Name = 'D2B Account'+ System.currentTimeMillis();
        acc.RecordTypeId = accRT.Id;
       // acc.B2B_Sold_to_Cust_ID__c = '0123456';
        acc.BP_PowerCerv_Account_Id__c = '0123456';
        acc.B2B_Sold_to_Cust_Name__c = 'D2B Account'+ System.currentTimeMillis();
        acc.BP_Territory__c = 'Alabama';
        insert acc;
        
        
        
        Contact con = new Contact();
        con.FirstName = 'D2BContact';
        con.LastName = 'Test';
        con.MobilePhone = '+9187766543';
        con.Language__c = 'English';
        con.AccountId = acc.Id;
        con.Email = 'd2bcontacttest@test.com';
        insert con;
        
        Case csc = new Case();
        recordType caseRT = [SELECT Id FROM RecordType WHERE sObjectType='Case' AND Name='Products'];
        csc.RecordTypeId = caseRT.Id;
        csc.Status = 'New';
        csc.First_Name__c = 'D2BContact0';
        csc.Last_Name__c = 'Test';
        csc.Language__c = 'English';
        csc.Email_Address__c = 'd2bcontacttest@test.com';
        csc.AccountId = acc.Id;
        csc.Case_Domain__c = 'B2B Online Shop';
        csc.Home_Phone__c = '+9187766542';
        csc.Subject = 'D2B Hybris Test';
        csc.Description = 'Test';
        csc.Home_Country__c = 'India';
        csc.IsConsumerLifeStyle__c = false;
        csc.isD2BCase__c = 'Yes';
        csc.B2B_Sold_to_Cust_Id__c = '0123456';
        csc.B2B_Sold_to_Cust_Name__c = 'Test0';
        insert csc;
        
        /*Case csc1 = new Case();
        recordType caseRT1 = [SELECT Id FROM RecordType WHERE sObjectType='Case' AND Name='Products'];
        csc1.RecordTypeId = caseRT1.Id;
        csc1.Status = 'New';
        csc1.First_Name__c = 'D2BContact1';
        csc1.Last_Name__c = 'Test';
        csc1.Language__c = 'Italian';
        csc1.Email_Address__c = 'd2bcontacttest@test2.com';
        csc1.AccountId = acc.Id;
        csc1.Case_Domain__c = 'B2B Online Shop';
        csc1.Home_Phone__c = '+9187766541';
        csc1.Subject = 'D2B Hybris Test';
        csc1.Description = 'Test';
        csc1.Home_Country__c = 'Italy';
        csc1.IsConsumerLifeStyle__c = false;
        csc1.isD2BCase__c = 'Yes';
        csc1.B2B_Sold_to_Cust_Id__c = '0123456';
        csc1.B2B_Sold_to_Cust_Name__c = 'Test1';
        csc1.IsDentalCase__c = true;
        insert csc1;*/
        
    }
    
    @istest static void attachBusinessAccountTestMethod(){
        List<Case> cscList = [Select Id, AccountId,CaseNumber, ContactId, First_Name__c, IsDentalCase__c,Last_Name__c, Case_Domain__c, Home_Phone__c, Email_Address__c, Subject, Description, Language__c, Home_Street_Number__c, Home_City__c, Home_Zip_Postal_Code__c, Home_Country__c, B2B_Sold_to_Cust_Id__c, B2B_Sold_to_Cust_Name__c, Opt_In__c, IsConsumerLifeStyle__c, isD2BCase__c from Case Where Email_Address__c = 'd2bcontacttest@test.com' Limit 1];
        Test.startTest();
        D2B_WebToCaseService.attachBusinessAccount(cscList);
        cscList[0].IsDentalCase__c = true;
        update cscList;
		D2B_WebToCaseService.attachOHCBusinessAccount(cscList);
        Test.stopTest();
    }
    /*@istest static void attachBusinessAccountTestMethod1(){
        List<Case> cscList1 = [Select Id, AccountId, ContactId, First_Name__c,IsDentalCase__c,Last_Name__c, Case_Domain__c, Home_Phone__c, Email_Address__c, Subject, Description, Language__c, Home_Street_Number__c, Home_City__c, Home_Zip_Postal_Code__c, Home_Country__c, B2B_Sold_to_Cust_Id__c, B2B_Sold_to_Cust_Name__c, Opt_In__c, IsConsumerLifeStyle__c, isD2BCase__c from Case Where Email_Address__c = 'd2bcontacttest@test2.com'];
      
        Test.startTest();
        D2B_WebToCaseService.attachOHCBusinessAccount(cscList1);
        Test.stopTest();
    }*/
   
}