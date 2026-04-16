/*===================================================================================
* Class :          	B2C_TW_CaseCallout_Test 
* Author :          Srijan Saurya / Deepanshu Soni 
* Version :         1.0
* Description :     Test calss for B2C_TW_CaseCallout
* Created Date :    28-September-2020
* Iteration :       1
* Date Modified             Modified By             Description of the update
27 Nov 2025                   Shanvi                 US4045088 ATHR issues(Avoid using Approval class methods, Email sending, async scheduling or queueing within loops.)
==================================================================================*/
@istest 
public class B2C_TW_CaseCallout_Test {
    @testSetup static void setupMethod(){
        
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

        // Query RecordType once to avoid SOQL-in-loop ATHR violations - US4045088 -Shanvi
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
        
        List<Case> cscList1 = new List<Case>();
        For(integer i=0; i<1; i++){
            Case csc = new Case();
            csc.RecordTypeId = prodRT.Id;
            csc.AccountId = acc1.Id;
            csc.Q_R_Symptom_Coding__c = qrsym1.Id;
            csc.TW_Specific_Case_Modification_timestamp__c = System.now();
            cscList1.add(csc);
            
        }
        insert cscList1;
        
        Case css = [SELECT Id FROM Case WHERE Subject = 'Test Subject 1' Limit 1];
        CaseComment cscmt = new CaseComment();
        cscmt.ParentId = css.Id;
        cscmt.CommentBody = 'Test Comment Body';
        insert cscmt;
        
        TW_CaseDetails__c twcd = new TW_CaseDetails__c();
        twcd.Status__c = 'Sent To Boomi';
        twcd.Description__c = 'Test Description';
        twcd.Boomi_Last_Extracted_CaseTimestamp__c = cscList[0].TW_Specific_Case_Modification_timestamp__c;
        twcd.Current_Batch_Cases__c = cscList[0].CaseNumber;
        insert twcd;
        
    }
    
    @istest static void caseCalloutToBoomiTestMethod(){
        
        TW_CaseDetails__c twcd = [SELECT ID, Status__c, Name FROM TW_CaseDetails__c WHERE Status__c = 'Sent To Boomi'];
        String tId = twcd.Id;
        
        List<Case> caseList = [SELECT Id, AssetId, AccountId, OwnerId, Q_R_Symptom_Coding__c, Product__c, CaseNumber, Status, Origin, Subject, Description, ClosedDate, CreatedDate, Case_Reason__c, Case_Type__c, Country__c, Escalation_Type__c, Follow_up_Answers__c, Symptom_Key__c, Customer_Response_Requested__c, Attachment_available_in_source_system__c, Medical_attention_Sought__c, Product_Return_Expected__c, Medical_Intervention_Details__c, TW_Translation_Priority__c, TW_Transaction_ID__c, TW_Specific_Case_Modification_timestamp__c FROM CASE Where Subject = 'Test Subject 1'];
        String caseId = caseList[0].Id;
        String accId = caseList[0].AccountId;
        String assetId = caseList[0].AssetId;
        String userId = caseList[0].OwnerId;
        String prodId = caseList[0].Product__c;
        String qrsymcodId = caseList[0].Q_R_Symptom_Coding__c;
        
        Account acc = [Select id, LastName, FirstName, Salutation, PersonOtherStreet, PersonOtherCity,
                                                          PersonOtherState, PersonOtherPostalCode, PersonOtherCountry, PersonOtherCountryCode,
                                                          PersonOtherPhone, PersonEmail
                                                          From Account Where Id =:accId];
        Asset asst = [Select Id, SerialNumber from Asset Where ID =:assetId];
        CaseComment csmt = [Select Id, ParentId, CommentBody, CreatedDate From CaseComment Where ParentId =:caseId];
        User usr = [Select Id, Name from User Where ID =:userId];
        Product2 prd = [Select Id, Name, ProductCode from Product2 Where ID =:prodId];
        Q_R_Symptom_Coding__c qrsc = [Select Id, Patient_User_Harmed__c, Potential_Safety_Event_PSE__c, 
                                      Security__c, Privacy__c, Context_Source_Code_L1__c, Context_Source_Code_L2__c, 
                                      Context_Source_Code_L3__c, Function_Source_Code_L1__c, Function_Source_Code_L2__c, 
                                      Function_Source_Code_L3__c, Device_Problem_Source_Code_L1__c, Device_Problem_Source_Code_L2__c, 
                                      Device_Problem_Source_Code_L3__c, Patient_Outcome_Source_Code_L1__c, Patient_Outcome_Source_Code_L2__c, 
                                      Patient_Outcome_Source_Code_L3__c from Q_R_Symptom_Coding__c Where ID =:qrsymcodId];
        
        String expected = '{"BatchId":"'+twcd.Name+'","Case":[{"Id":"'+caseList[0].Id+'","CaseNumber":"'+caseList[0].CaseNumber+'","Status":"'+caseList[0].Status+'","Origin":"'+caseList[0].Origin+'","Subject":"'+caseList[0].Subject+'","Description":"'+caseList[0].Description+'","ClosedDate":"'+caseList[0].ClosedDate+'","CreatedDate":"'+caseList[0].CreatedDate+'","Case_Reason__c":"'+caseList[0].Case_Reason__c+'","Case_Type__c":"'+caseList[0].Case_Type__c+'","Country__c":"'+caseList[0].Country__c+'","Escalation_Type__c":"'+caseList[0].Escalation_Type__c+'","Follow_up_Answers__c":"'+caseList[0].Follow_up_Answers__c+'","Symptom_Key__c":"'+caseList[0].Symptom_Key__c+'","Customer_Response_Requested__c":"'+caseList[0].Customer_Response_Requested__c+'","Attachment_available_in_source_system__c":"'+caseList[0].Attachment_available_in_source_system__c+'","Medical_attention_Sought__c":"'+caseList[0].Medical_attention_Sought__c+'","Product_Return_Expected__c":"'+caseList[0].Product_Return_Expected__c+'","Medical_Intervention_Details__c":"'+caseList[0].Medical_Intervention_Details__c+'","TW_Translation_Priority__c":"'+caseList[0].TW_Translation_Priority__c+'","TW_Transaction_ID__c":"'+caseList[0].TW_Transaction_ID__c+'","CaseComments":{"CaseComment":[{"CommentBody":"'+csmt.CommentBody+'","CreatedDate":"'+csmt.CreatedDate+'"},{"CommentBody":"'+csmt.CommentBody+'","CreatedDate":"'+csmt.CreatedDate+'"}]},"Account":{"LastName":"'+acc.LastName+'","FirstName":"'+acc.FirstName+'","Salutation":"'+acc.Salutation+'","PersonOtherStreet":"'+acc.PersonOtherStreet+'","PersonOtherCity":"'+acc.PersonOtherCity+'","PersonOtherState":"'+acc.PersonOtherState+'","PersonOtherPostalCode":"'+acc.PersonOtherPostalCode+'","PersonOtherCountry":"'+acc.PersonOtherCountry+'","PersonOtherCountryCode":"'+acc.PersonOtherCountryCode+'","PersonOtherPhone":"'+acc.PersonOtherPhone+'","PersonEmail":"'+acc.PersonEmail+'"},"Asset":{"SerialNumber":"'+asst.SerialNumber+'"},"Owner":{"Name":"'+usr.Name+'"},"Product__r":{"Name":"'+prd.Name+'","ProductCode":"'+prd.ProductCode+'"},"Q_R_Symptom_Coding__r":{"Patient_User_Harmed__c":"'+qrsc.Patient_User_Harmed__c+'","Potential_Safety_Event_PSE__c":"'+qrsc.Potential_Safety_Event_PSE__c+'","Security__c":"'+qrsc.Security__c+'","Privacy__c":"'+qrsc.Privacy__c+'","Context_Source_Code_L1__c":"'+qrsc.Context_Source_Code_L1__c+'","Context_Source_Code_L2__c":"'+qrsc.Context_Source_Code_L2__c+'","Context_Source_Code_L3__c":"'+qrsc.Context_Source_Code_L3__c+'","Function_Source_Code_L1__c":"'+qrsc.Function_Source_Code_L1__c+'","Function_Source_Code_L2__c":"'+qrsc.Function_Source_Code_L2__c+'","Function_Source_Code_L3__c":"'+qrsc.Function_Source_Code_L3__c+'","Device_Problem_Source_Code_L1__c":"'+qrsc.Device_Problem_Source_Code_L1__c+'","Device_Problem_Source_Code_L2__c":"'+qrsc.Device_Problem_Source_Code_L2__c+'","Device_Problem_Source_Code_L3__c":"'+qrsc.Device_Problem_Source_Code_L3__c+'","Patient_Outcome_Source_Code_L1__c":"'+qrsc.Patient_Outcome_Source_Code_L1__c+'","Patient_Outcome_Source_Code_L2__c":"'+qrsc.Patient_Outcome_Source_Code_L2__c+'","Patient_Outcome_Source_Code_L3__c":"'+qrsc.Patient_Outcome_Source_Code_L3__c+'"}}]}';
        
        Test.startTest();
        B2C_TW_CaseCallout.caseJSONForCallout();
        //no need to call Mock here as already covered in class
        B2C_TW_CaseCallout.caseCalloutToBoomi(expected, tId);
        Test.stopTest();
    }
}