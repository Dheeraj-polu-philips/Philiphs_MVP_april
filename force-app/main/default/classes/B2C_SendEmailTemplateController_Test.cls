@isTest(SeeAllData=false)
public with sharing class B2C_SendEmailTemplateController_Test {
    
    @isTest Public static void sendEmailTest(){
        User u = new User(
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
            LastName = 'last',
            Email = 'ptestr000@1234.com',
            Username = 'puser000@2234.com' + System.currentTimeMillis(),
            CompanyName = 'TEST',
            Title = 'title',
            Alias = 'alias',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US'
       );

        System.runAs (u) {
        Id RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        EmailTemplate et = new EmailTemplate(); 
        et.isActive = true; 
        et.Name = 'Case Cancellation Test'; 
        et.DeveloperName = 'Case_Cancellation_Test'; 
        et.TemplateType = 'text';
        et.Subject = 'Test Subject';
        et.FolderId = userInfo.getUserId() ; 
        et.Body = 'Test Body'; 
        insert et;

        Contact condata = new Contact();
        condata.FirstName='testconname';
        condata.LastName='test12er';
        condata.Email='emailtest@testy.com';
        condata.HomePhone='+1234';
        insert condata;
        
        Account Accdata = new Account();
        Accdata.FirstName ='testconname';
        Accdata.LastName='test12er';
        Accdata.ObjectName__c='Account';
        Accdata.Phone='+1234';
        Accdata.PersonEmail='emailtest@testy.com';
        Accdata.RecordTypeId=RecordTypeId;
        insert Accdata;

       

       Account Accdata1 = new Account();
       Accdata1.Name ='Workshop India1';
       Accdata1.Type='Workshop';
       Accdata1.email_address__c='workshop@test.com';
       Accdata1.Phone='754677753';
       insert Accdata1;
       
       Product2 proddata = new Product2();
       proddata.Name='MOTHER_AND_CHILD_CARE_ACCESSORIES_CA';
       proddata.ProductCode='Mother and child care';
       insert proddata;

       Asset assetdata = new Asset();
       assetdata.Name='MOTHER_AND_CHILD_CARE_ACCESSORIES_CA [5/14/2021 3:23 AM]';
       assetdata.AccountId=Accdata.id;
       assetdata.Product2Id=proddata.id;
       insert assetdata;

        case Testcase1 = new case();
        Testcase1.Status='New';
        Testcase1.AccountId= Accdata1.Id;
        Testcase1.isCreatedForPersonAccountUpdate__c=true;
        Testcase1.Person_Account_Email__c='personaccount@teest.com';
        Testcase1.Origin='Phone';
        Testcase1.Business_Type__c='PH';
        Testcase1.Workshop__c=Accdata1.id;
        Testcase1.AssetId=assetdata.id;
        Testcase1.Work_Order_Type__c='Repair';
        Insert Testcase1;
        
        B2C_ASC_List__c AscData = new B2C_ASC_List__c();
        AscData.Branch__c='Bangalore';
        AscData.Region__c='East';
        AscData.Name='Workshop India1';
        AscData.ASC_Email__c='asc@test.com';
        AscData.CSC_Email__c='csc@test.com';
        AscData.ASC_Name__c='Workshop India1';
        Insert AscData;


        Case_Escalation__c TestData1 = new Case_Escalation__c();
        //TestData1.name='Test1';
        TestData1.Source_of_Escalation__c='CRDF';
        //TestData1.Customer_Name__c='Customer';
       // TestData1.Customer_Email__c='customer@test1.com';
        TestData1.Case_Type__c='NCH';
       // TestData1.Customer_Phone__c='1278938929';
        TestData1.Region__c='East';
        TestData1.Branch__c='Odisha, Bihar & Jharkhand';
        TestData1.ASC_Name__c='AAY BEE ENTERPRISES';
        TestData1.Service_Request_Number__c= Testcase1.id;
        TestData1.Reason_of_Escalation_by_CC__c='Others';
        TestData1.Reason_of_Escalation_Others__c='Test Data';
        TestData1.Escalation_To__c='BSH';
        TestData1.Warranty_Status__c='In Warranty';
        TestData1.ASC_Branch__c='Bangalore';
        TestData1.ASC_Region__c='East';
        TestData1.Description_of_the_Escalation__c='TestDescription';
        insert TestData1; 
        
        Test.startTest();
        B2C_SendEmailTemplateController Sendemail = new B2C_SendEmailTemplateController();
        string recordId=TestData1.id;
        String toAddress='emailtestsend@test.com';
        String ccAddress='email1testsend2@test.com';
        String subjectString='test hello';
        String bodystring='<![CDATA[<div style=""><font face="arial">A new {!Case_Escalation__c.Case_Type__c} case has  the {!Case_Escalation__c.Name} details - {!Case_Escalation__c.Region__c}</font></div><div style=""><font face="arial"><br></font></div><div style=""><font face="arial">Branch - {!Case_Escalation__c.Branch__c}</font></div><div style=""><font face="arial"><br></font></div><div style=""><font face {!Case_Escalation__c.Id}="arial">ASC Name - {!Case_Escalation__c.ASC_Name__c}</font></div><div style=""><font face="arial"><br></font></div><div style=""><font face="arial">{!Case_Escalation__c.Id} Name - {!Case_Escalation__c.Customer_Name__c}</font></div><div style=""><font face="arial"><br></font></div><div style=""><font face="arial">Customer Email - {!Case_Escalation__c.Customer_Email__c}</font></div><div style=""><font face="arial"><br></font></div><div style=""><font face="arial">Customer Phone - {!Case_Escalation__c.Customer_Phone__c}</font></div><div style=""><font face="arial"><br></font></div><div style=""><font face="arial">Product No. - {!Case_Escalation__c.Product_Number__c}</font></div><div style=""><font face="arial"><br></font></div><div style=""><font face="arial">Service Request No. - {!Case_Escalation__c.Service_Request_Number__c}</font></div><div style=""><font face="arial"><br></font></div><div style=""><font face="arial">Description of the Escalation - {!Case_Escalation__c.Description_of_the_Escalation__c}</font></div><div style=""><font face="arial"><br></font></div><div style=""><font face="arial">Source of Escalation - {!Case_Escalation__c.Source_of_Escalation__c}</font></div><div style=""><font face="arial"><br></font></div><div style=""><font face="arial">Escalation To - {!Case_Escalation__c.Escalation_To__c}</font></div><div style=""><font face="arial"><br></font></div><div style=""><font face="arial">Warranty Status - {!Case_Escalation__c.Warranty_Status__c}</font></div><div style=""><font face="arial"><br></font></div><div style=""><font face="arial">To view/update the case : {!Case_Escalation__c.Record_URL__c}</font></div></td>';
        string templateid='et.id';
        B2C_SendEmailTemplateController.sendEmailMethod(recordId ,toAddress, ccAddress, subjectString ,bodystring,templateId );
        B2C_SendEmailTemplateController.getEmailTempaltes();
        B2C_SendEmailTemplateController.getEscRec(TestData1.id);
        Test.stopTest();

        }
        
    }
  
}