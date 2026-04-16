/*===================================================================================
* Class :            B2C_CAPA_EmailSendTest 
* Author :          Neha Wakchaware
* Version :         1.0
* Description :     Story no -2226768. Test Class for classes B2C_CAPA_FirstEmailSend,
B2C_CAPA_SecondEmailSend and B2C_CAPA_ThirdEmailSend
* Created Date :    16-Sept-2022
* Iteration :       1
* Date Modified             Modified By             Description of the update
16-Sept-2022                  Neha W                 
==================================================================================*/
@isTest
public class B2C_CAPA_EmailSendTest {
    
    //Test Data Creation
    @testSetup 
    public static void methodName() {
        String ownerId = [Select Id From User Where Name = 'Automated Process'].Id;
        String RecTypeId= [select Id from RecordType where (Name='Person Account') and (SobjectType='Account')].Id;
		B2C_CAPA_AbandonedChats_Batch.BypassAbandonedChatEmail = true; // trigger bypass logic 
        
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account personAccount = new Account();
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.FirstName = 'James';
        personAccount.LastName = 'Harrison';
        personAccount.PersonEmail = 'mayank.jain2007@gmail.com';
        personAccount.Phone='1234567890';
        personAccount.AccountNumber='98765';
        personAccount.PersonOtherPostalCode='567';
        personAccount.BillingCountry = 'India';
        personAccount.BillingPostalCode='876';
        personAccount.ShippingPostalCode='345';
        personAccount.PersonOtherCity='Pune';
        personAccount.BillingCity='Mumbai';
        personAccount.ShippingCity ='Nagpur';
        personAccount.PersonOtherStreet='Bandra'; 
        personAccount.BillingStreet = 'Worli';
        personAccount.ShippingStreet='Dadar';
        personAccount.UUID__c='1b9f67c1-9b06-4d55-8e07-3b44937f4d7b';
        personAccount.PersonOtherCountry = 'India';
        personAccount.PersonOtherState = 'Karnataka';
        personAccount.PersonMobilePhone = '1234567890';
        insert personAccount;
        
        Case oppty1 = new Case();
        oppty1.status = 'New';
        oppty1.AccountId = personAccount.Id;
        oppty1.OwnerId = ownerId;
        oppty1.Origin = 'Chat';
        oppty1.Description = 'I want to connect for Allergie';
        oppty1.caseCustomEmail__c = 'testcapa@philips.com';
        oppty1.Person_Account_Email__c = 'testcapa@philips.com';
        oppty1.Language_Of_Country__c = 'German';
        oppty1.SuppliedEmail = 'testcapa@philips.com';
        insert oppty1; 
        
        Case oppty2 = new Case();
        oppty2.status = 'New';
        oppty2.AccountId = personAccount.Id;
        oppty2.OwnerId = ownerId;
        oppty2.Origin = 'Chat';
        oppty2.Description = 'I want to connect';
        oppty2.caseCustomEmail__c = 'testcapa1@philips.com';
        oppty2.Person_Account_Email__c = 'testcapa1@philips.com';
        oppty2.Language_Of_Country__c = '';
        oppty2.SuppliedEmail = 'testcapa1@philips.com';
        insert oppty2; 
        
        Safety_Word_Language_By_Country__c swlbc = new Safety_Word_Language_By_Country__c();
        swlbc.Name = 'DA_Care_Belgium_General_NL';
        swlbc.Languages__c = 'EN,DE';
        swlbc.Email_Template__c = 'CAPA Safety Dutch1';
        insert swlbc;
        
        
        Safety_Word_By_Language__c swbl = new Safety_Word_By_Language__c();
        swbl.Name = 'DE';
        swbl.Word_Set_1__c = 'Allergie,Allergien';
        insert swbl;
        
        
        
    }
    
    static testmethod void testEmailSend1(){
        List<case> CaseList = [Select AccountId,status,OwnerId,Origin,caseCustomEmail__c,Language_Of_Country__c,Description,Person_Account_Email__c,SuppliedEmail
                               From case];
        Test.startTest();
        B2C_CAPA_FirstEmailSend.sendFirstEmail(CaseList);
        Test.stopTest();
        
    }
    
    static testmethod void testEmailSend2(){
        List<case> CaseList = [Select AccountId,status,OwnerId,Origin,caseCustomEmail__c,Language_Of_Country__c,Description,Person_Account_Email__c,SuppliedEmail
                               From case];
        Test.startTest();
        B2C_CAPA_SecondEmailSend.sendSecondEmail(CaseList);   
        Test.stopTest();
        
    }
    
    static testmethod void testEmailSend3(){
        List<case> CaseList = [Select AccountId,status,OwnerId,Origin,caseCustomEmail__c,Language_Of_Country__c,Description,Person_Account_Email__c,SuppliedEmail
                                From case];
        Test.startTest();
        B2C_CAPA_ThirdEmailSend.sendThirdEmail(CaseList);
        Test.stopTest();
     B2C_CAPA_AbandonedChats_Batch.BypassAbandonedChatEmail = False; // trigger bypass logic    
    }
}