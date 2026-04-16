@isTest(SeeAllData=false)
public class D2B_24HoursutoEmailSendTest {

    static TestMethod void test_IdentifyScenarios(){
        
        LanguageVsEmailTemplateName__mdt langSettingobj1 = new LanguageVsEmailTemplateName__mdt();
        langSettingobj1.Language__c='English';
        langSettingobj1.EmailTemplateDeveloperName__c= 'Hybris_Email_UnitedKingdom_Macro_24';
        
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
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
        Id ContactId = [Select id from Contact Where AccountId =: personAccount.id limit 1].id;
        Case caslang = new Case(AccountId = personAccount.Id ,ContactId=ContactId, Status = 'New',Language__c = 'English',Case_Domain__c  = 'B2B Online Shop');
        insert caslang;
        
        Test.startTest();
        
        D2B_24HoursAutoEmailSend.IdentifyScenarios(new List<Id>{caslang.id});
        D2B_24HoursAutoEmailSend.sendEmailOverCriteriaSatisfaction( caslang.Id,caslang.ContactId,caslang.AccountId,langSettingobj1.EmailTemplateDeveloperName__c,personAccount.PersonEmail);
        
        Test.stopTest();   
    }
    
        static TestMethod void test_IdentifyScenarios1(){

        Test.startTest();
        
        Case caslang = new Case(Status = 'New',Language__c = '',Case_Domain__c  = 'B2B Online Shop');
        insert caslang;
           
        D2B_24HoursAutoEmailSend.IdentifyScenarios(new List<Id>{caslang.id});
        
        Test.stopTest();   
    }
}