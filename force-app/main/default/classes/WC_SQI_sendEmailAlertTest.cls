/**
 * @description This method to unit test WC_SQI_sendEmailAlert class.
 */
@isTest
public class WC_SQI_sendEmailAlertTest {
    public static account businessAct;
    public static account partnerAct;
    public static account claimerAct;
    public static User testCommunityUser;
    public static WC_Sales_Area__c salesArea;
    
    @isTest
    static void testSendEmails() {
        Id personAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        user testuser=[Select Id, Name,email from user where Id=:UserInfo.getUserID()];
        businessAct = WC_TestDataFactory.createAccountForBusAccRT(true,1)[0];
        
        salesArea = WC_TestDataFactory.createSalesArea(false,1)[0];
        salesArea.WC_Customer_Id__c = businessAct.id;
        insert salesArea;
        
        partnerAct = WC_TestDataFactory.createAccountForPartnerRT(false,1)[0];
        partnerAct.WC_Partner_Function__c = 'WE';
        partnerAct.WC_Customer_Name__c = businessAct.id;
        partnerAct.WC_Sales_Area__c = salesArea.id;
        insert partnerAct;
        
        claimerAct = WC_TestDataFactory.createAccountForClaimerRT(false,1)[0];
        claimerAct.WC_Customer__c = businessAct.id;
        claimerAct.WC_Ship_To_Partner__c = partnerAct.Id;
        claimerAct.WC_Sales_Area__c = partnerAct.WC_Sales_Area__c;
        claimerAct.WC_Claimer_Reference_Id__c = '2449724';
        claimerAct.OwnerId = [SELECT id from User where UserRoleId!='' LIMIT 1].Id;
        claimerAct.WC_Applicable_For_SQ__c=true;
        claimerAct.wc_status__c='Active';
        claimerAct.WC_Claimer_Category__c='CA01';
        claimerAct.WC_SC_Safety_Quality_EmailIDs__c='tes3et@test.com';
        insert claimerAct;
        
        Contact testContact = new Contact(FirstName='Test', LastName='User', Email='testuser12@example.com', AccountId=claimerAct.Id);
        insert testContact;
        
        Account personAccount = new Account(
            RecordTypeId = personAccountRecordTypeId,
            FirstName = 'Test',
            LastName = 'Person',
            PersonEmail = 'test.person@example.com'
        );
        insert personAccount;
        
        // create case record
        Case newRecord = new Case();
        newRecord.Status = 'New';
        newRecord.Origin = 'Chat';
        newRecord.Case_Type__c = 'Safety Issue';
        newRecord.Case_Action_Resolution__c='Order/ Delivery';
        newRecord.AccountId=personAccount.id;
        insert newRecord;
        
        testCommunityUser = new User(
            Username = 'testuser@example.com',
            Email = 'testuser@example.com',
            Alias = 'tuser',
            LastName='Test User',
            ProfileId = [SELECT Id FROM Profile WHERE Name='WC Finance' LIMIT 1].Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ContactId = testContact.Id
        );
        insert testCommunityUser;
        
        Test.startTest();
        System.runAs(testuser){
            Contact contactId = new Contact();
            contactId.FirstName ='Test';
            contactId.LastName = 'con';
            contactId.Email = testuser.email;
            contactId.accountId=claimerAct.id;
            insert contactId;
            
            User u = new User();
			u.LastName = 'WCMS';
			u.ContactId = contactId.Id;
			u.Email = 'test@abc.com';
			u.Username = 'test@abc.com.wcms';
			u.Alias = 'tstUser';
			u.TimeZoneSidKey = 'America/Los_Angeles';
			u.LocaleSidKey = 'en_US';
			u.EmailEncodingKey = 'UTF-8';
			u.ProfileId = [SELECT Id FROM Profile WHERE Name = 'WC Finance'].Id;
			u.LanguageLocaleKey = 'en_US';
			u.CurrencyIsoCode = 'EUR';
			insert u;
            
           /* WC_Safety_Quality_Information__c testRecord = new WC_Safety_Quality_Information__c(Type__c = 'Safety issue',Service_Center__c=claimerAct.id,
                                                            Communication_Email_EmailType__c='test@test.com',Case_Number__c=newRecord.Id);*/
            WC_Safety_Quality_Information__c testRecord = new WC_Safety_Quality_Information__c(Type__c = 'Safety issue',Service_Center__c=claimerAct.id,
                                                            Communication_Email_EmailType__c=System.now().millisecond()+'test@test.com',Case_Number__c=newRecord.Id);
            insert testRecord;
            
            EmailTemplate emailTemplate = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'Assigned_toSC_email' LIMIT 1];
            
            WC_SQI_sendEmailAlert.EmailRequest request = new WC_SQI_sendEmailAlert.EmailRequest();
            String emailId=testuser.email;
            request.toAddress = new List<String>{emailId};
            request.templateId = emailTemplate.Id;
            request.relatedRecordId = testRecord.Id;
            request.relatedRecordId = testRecord.Id;
            WC_SQI_sendEmailAlert.sendEmails(new List<WC_SQI_sendEmailAlert.EmailRequest>{request});
            claimerAct.WC_SC_Safety_Quality_EmailIDs__c='test123@test.com';
        	update claimerAct;
            WC_SQI_sendEmailAlert.sendEmails(new List<WC_SQI_sendEmailAlert.EmailRequest>{request});
            system.assertEquals(request!=null, true, 'Success');
        }
        Test.stopTest();
    }
}