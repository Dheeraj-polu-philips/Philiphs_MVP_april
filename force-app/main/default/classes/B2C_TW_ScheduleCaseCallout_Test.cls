/*===================================================================================
* Class :          	B2C_TW_ScheduleCaseCallout_Test 
* Author :          Srijan Saurya / Deepanshu Soni 
* Version :         1.0
* Description :     This is test class for B2C_TW_ScheduleCaseCallout
* Created Date :    05-October-2020
* Iteration :       1
* Date Modified             Modified By             Description of the update
27 Nov 2025                   Shanvi               US4045088  ATHR issues(Avoid using Approval class methods, Email sending, async scheduling or queueing within loops.)
==================================================================================*/
@isTest
public class B2C_TW_ScheduleCaseCallout_Test {
    @istest static void scheduleMethod(){
      	TW_Extraction_Detail__c txd = new TW_Extraction_Detail__c();
        txd.Boomi_Last_Extracted_Timestamp__c = DateTime.Now().AddDays(-1);
        insert txd;
        
        Id accRecTyp = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        Account acc = new Account();
        acc.RecordTypeID=accRecTyp;
        acc.FirstName = 'FName';	
        acc.LastName = 'LName';
        acc.Salutation = 'Mr';
        acc.PersonOtherStreet = 'street';
        acc.PersonOtherCity = 'ASSEN';
        acc.PersonOtherState = '';
        acc.PersonOtherPostalCode = '9401 AE';
        acc.PersonOtherCountry = 'Netherlands';
        acc.PersonOtherCountryCode = 'NL';
        acc.PersonOtherPhone = '9876654321';
        acc.PersonEmail = 'test@test.com';
        insert acc;
        
        
        Account acc1 = new Account();
        acc1.RecordTypeID=accRecTyp;
        acc1.LastName = 'LName1';
        insert acc1;
        
        Product2 prd = new Product2();
        prd.Name = 'Test Product';
        prd.ProductCode = 'Test Code';
        insert prd;
        
        
        Asset asst = new Asset();
        asst.Name = 'Test Asset';
        asst.AccountId = acc.Id;
        asst.Product2Id = prd.Id;
        asst.SerialNumber = '123456';
        insert asst;
        
        User usr = new User();
        usr.ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
        usr.LastName = 'TestUser';
        usr.Email = 'test@test.com';
        usr.Username = 'test@test.com' + System.currentTimeMillis();
        usr.CompanyName = 'TEST';
        usr.Title = 'title';
        usr.Alias = 'alias';
        usr.TimeZoneSidKey = 'America/Los_Angeles';
        usr.EmailEncodingKey = 'UTF-8';
        usr.LanguageLocaleKey = 'en_US';
        usr.LocaleSidKey = 'en_US';
        insert usr;
        
        Q_R_Symptom_Coding__c qrsym = new Q_R_Symptom_Coding__c();
        qrsym.Patient_User_Harmed__c = True;
        qrsym.Potential_Safety_Event_PSE__c = True;
        qrsym.Security__c = True;
        qrsym.Privacy__c = False;
        qrsym.Context_Source_Code_L1__c = 'Test SC1';
        qrsym.Context_Source_Code_L2__c = 'Test SC2';
        qrsym.Context_Source_Code_L3__c = 'Test SC3';
        qrsym.Function_Source_Code_L1__c = 'Test FSC1';
        qrsym.Function_Source_Code_L2__c = 'Test FSC2';
        qrsym.Function_Source_Code_L3__c = 'Test FS3';
        qrsym.Device_Problem_Source_Code_L1__c = 'Test DP1';
        qrsym.Device_Problem_Source_Code_L2__c = 'Test DP2';
        qrsym.Device_Problem_Source_Code_L3__c = 'Test DP3';
        qrsym.Patient_Outcome_Source_Code_L1__c = 'Test PO1';
        qrsym.Patient_Outcome_Source_Code_L2__c = 'Test PO2';
        qrsym.Patient_Outcome_Source_Code_L3__c = 'Test PO3';
        insert qrsym;
        
        Q_R_Symptom_Coding__c qrsym1 = new Q_R_Symptom_Coding__c();
        insert qrsym1;
        
        // Query RecordType once to avoid SOQL-in-loop ATHR violation-US4045088 -Shanvi
        RecordType prodRT = [SELECT Id FROM RecordType WHERE SObjectType = 'Case' AND Name = 'Products' LIMIT 1];
        
        List<Case> cscList = new List<Case>();
        For(integer i=0; i<3; i++){
            Case csc = new Case();
            csc.RecordTypeId = prodRT.Id;
            csc.AccountId = acc.Id;
            csc.AssetId = asst.Id;
            csc.OwnerId = usr.Id;
            csc.Product__c = prd.Id;
            csc.Q_R_Symptom_Coding__c = qrsym.Id;
            csc.Status = 'Escalated';
            csc.Origin = 'Phone';
            csc.Subject ='Test Subject '+i;
            csc.Description = 'Test Description'+i;
            csc.Case_Reason__c = 'Body harm/Injury';
            csc.Case_Type__c = 'SAFETY ISSUE';
            //csc.ClosedDate = DateTime.Now().AddDays(+2);
            csc.Escalation_Type__c = 'Safety Escalation';
            csc.Follow_up_Answers__c = 'Test Answer';
            csc.Symptom_Key__c = 'Test Key';
            csc.Customer_Response_Requested__c = false;
            csc.Attachment_available_in_source_system__c = False;
            csc.Medical_attention_Sought__c = True;
            csc.Product_Return_Expected__c = False;
            csc.Medical_Intervention_Details__c = 'Test Details';
            csc.TW_Translation_Priority__c = 'High';
            csc.TW_Specific_Case_Modification_timestamp__c = System.now();
            cscList.add(csc);
        }
        insert cscList;
        Test.startTest();
        string cron_exp = '0 6 * * * ?';
        String jobId = System.schedule('B2C_TW_Sched_Job', cron_exp, new B2C_TW_ScheduleCaseCallout());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(cron_exp, ct.CronExpression);
        Test.stopTest();
    }
}