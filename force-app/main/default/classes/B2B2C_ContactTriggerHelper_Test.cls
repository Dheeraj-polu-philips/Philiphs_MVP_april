/**
* @ClassName : B2B2C_ContactTriggerHelper_Test
* @Description :  Test class for B2B2C_ContactTriggerHelper
* @Author : Preeti Khond  
* @CreateDate: 30/06/2017    
* @Last Modified : 
* #############Change Log#############
*  Modified by     Version     Change Date
*  
**/
@isTest(seeAllData=false)
public class B2B2C_ContactTriggerHelper_Test {
    Public Static User accountOwnerUser;
    Public Static User portalUser ;
    Public Static Account testBusAccount;
    /*****method to create TestSetup data ****/
    @testSetup
    static void setupTestData(){
        //create Administrator User  
        accountOwnerUser = B2B2C_TestDataUtility.createAdminUser();
        insert accountOwnerUser;
        System.runAs ( accountOwnerUser ) {
            
            testBusAccount = B2B2C_TestDataUtility.getBusinessAccount();
            insert testBusAccount;
            
            Contact con = B2B2C_TestDataUtility.getContact();
            con.AccountId = testBusAccount.Id;
            // US279806  : Removed the Role field from test data enrollement tabs
            con.Enrollment_Tab_Access__c = 'Assets;Contact;Contract;Subscriber';
            insert con;
            //create Portal user         
            portalUser = B2B2C_TestDataUtility.createPortalUser();   
            portalUser.ContactId = con.Id;
            insert portalUser;    
            
            BP_OHC_ByPassSetting__c settingohc = new BP_OHC_ByPassSetting__c();
            settingohc.Name = 'Test Setting';
            settingohc.AccountUpdateOutOfTerritory__c = false;
            settingohc.setupownerid= [Select id from profile where Name = 'BP_Sales Agent'].Id;
            insert settingohc;  
            
            
            BP_OHC_ByPassSetting__c settingohc1 = new BP_OHC_ByPassSetting__c();
            settingohc1.Name = 'Test Setting';
            settingohc1.AccountUpdateOutOfTerritory__c = false;
            settingohc1.setupownerid= [Select id from profile where Name = 'System Administrator'].Id;
            insert settingohc1;  
            
            B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
            janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
            janrainSettingObj.B2C_PTP_PatchEndpoint__c =   B2C_UtilityClass.test_JanRainSettingPatchEndpoint;  
            janrainSettingObj.B2C_PTP_PatchIntegrationUserName__c = B2C_UtilityClass.test_JanRainSettingPatchIntegrationUserName;
            janrainSettingObj.B2C_PTP_PatchIntegrationUserPwd__c = B2C_UtilityClass.test_JanRainSettingPatchIntegrationUserP; 
            insert janrainSettingObj;   
            
            B2C_Error_Assessment__c errorAssessment = new B2C_Error_Assessment__c();
            errorAssessment.Name= B2B2C_TestDataUtility.test_Name;
            errorAssessment.Error_Qualification__c=B2B2C_TestDataUtility.test_Error_Qualification;
            errorAssessment.Interface__c=B2B2C_TestDataUtility.test_Interface ;
            errorAssessment.Owner_Queue_Name_User_Email__c=accountOwnerUser.Email;
            errorAssessment.Possible_Error_String__c=B2B2C_TestDataUtility.test_Possible_Error_String;
            errorAssessment.Type_of_Error__c=B2B2C_TestDataUtility.test_Type_of_Error;
            insert errorAssessment;    
        } 
        
    }    
    
    /*------------------------------------------------------------
Author:         Preeti Khond
Description:    US254780: This test method is to cover the scenario when 
a Contact is created with User_Certified__c is checked with Internal salesforce user
<Date>          <Authors Name>          <Brief Description of Change>
------------------------------------------------------------*/
    static testMethod void createContactTest(){   
        User accountOwnerUser = [Select Id from User where Lastname = 'CheckTest'];
        System.runAs ( accountOwnerUser ){
            Account testBusAccount = [Select Id from Account where Name= 'TestBusiName'];
            Contact conNew = B2B2C_TestDataUtility.getContact();
            conNew.Accountid= testBusAccount.id;
            conNew.FirstName = '';
            conNew.Email = 'testportal@contact.com';
            conNew.Time_Zone__c = 'America/Caracas';
            conNew.Role__C = 'HC Partner Agent';
            conNew.User_Certified__c = True;
            conNew.Phone = '11111';
            conNew.MobilePhone = '23553343';
            conNew.MailingStreet ='TestStreet';
            conNew.MailingCity='TestCity';
            conNew.MailingPostalCode= '11111';
            conNew.Enrollment_Tab_Access__c = 'Assets;Contact;Contract;Subscriber';
            
            try{
                insert conNew;    
                
                Test.startTest();
                Test.setMock(HttpCalloutMock.class, new B2B2C_TestCalloutMock());
                Test.stopTest();  
                List<Error_Log__c> errorsInserted = [select Id,External_System__c from Error_Log__c where Internal_ID__c =: conNew.Id];
                System.assertEquals(errorsInserted.size(), 1);
            }
            catch(System.DmlException ex) {}
        }
    }  
    /*****This test method is to cover the scenario when Contact is created with User_Certified__c is checked with Portal user****/
    static testMethod void createContactPortalTest(){
        User portalUser = [Select Id,Name,ContactId from User where CommunityNickname = 'test12345'];   
        System.runAs ( portalUser ){
            Account testBusAccount = [Select Id from Account where Name= 'TestBusiName'];
            Contact conNew = B2B2C_TestDataUtility.getContact();
            conNew.FirstName='PortalTest';
            conNew.Accountid= testBusAccount.id;
            conNew.Email = 'testEmailContact@abctest.com';
            conNew.Time_Zone__c = 'America/Caracas';
            conNew.Role__C = 'HC Partner Agent';
            conNew.User_Certified__c = True;
            conNew.Phone = '11111';
            conNew.MobilePhone = '23553343';
            conNew.MailingStreet ='TestStreet';
            conNew.MailingCity='TestCity';
            conNew.MailingPostalCode= '11111';
            conNew.Enrollment_Tab_Access__c = 'Assets;Contact;Contract;Subscriber';
            
            try{
                insert conNew;    
                
                Test.startTest();
                Test.setMock(HttpCalloutMock.class, new B2B2C_TestCalloutMock());
                Test.stopTest();  
                List<Error_Log__c> errorsInserted = [select Id,External_System__c from Error_Log__c where Internal_ID__c =: conNew.Id];
                System.debug('**in test errorsInserted'+errorsInserted);
                System.assertEquals(errorsInserted.size(), 1);
                System.assertEquals(errorsInserted[0].External_System__c, 'B2B2C_Portal');
            }
            catch(System.DmlException ex) {}
        }
    } 
    
    /*****method to cover scenario Active User already exist *****/
    static testMethod void activeUserExistTest(){
        User accountOwnerUser = [Select Id from User where Lastname = 'CheckTest'];
        System.runAs ( accountOwnerUser ){
            Account testBusAccount = [Select Id from Account where Name= 'TestBusiName'];
            Contact con1 = B2B2C_TestDataUtility.getContact();
            con1.AccountId = testBusAccount.Id;
            con1.Enrollment_Tab_Access__c = 'Assets;Contact;Contract;Subscriber';
            insert con1;
            //create Portal user         
            User userPortal1 = B2B2C_TestDataUtility.createPortalUser();   
            userPortal1.ContactId = con1.Id;
            userPortal1.Username ='test12345@test.com.xcp';
            userPortal1.CommunityNickname= 'existUserP';
            insert userPortal1;
            
            Contact conNew = B2B2C_TestDataUtility.getContact();
            conNew.Accountid= testBusAccount.id;
            conNew.Email = 'test12345@test.com';
            conNew.Time_Zone__c = 'America/Caracas';
            conNew.Role__C = 'HC Partner Agent';
            conNew.User_Certified__c = True;
            conNew.Phone = '11111';
            conNew.MobilePhone = '23553343';
            conNew.MailingStreet ='TestStreet';
            conNew.MailingCity='TestCity';
            conNew.MailingPostalCode= '11111';
            conNew.Enrollment_Tab_Access__c = 'Assets;Contact;Contract;Subscriber';
            
            try{
                insert conNew;    
                
                Test.startTest();
                Test.setMock(HttpCalloutMock.class, new B2B2C_TestCalloutMock());
                //B2B2C_ContactTriggerHelper.createSFUser('userInfo', userinfo.getUserId());    
                Test.stopTest();  
                List<Error_Log__c> errorsInserted = [select Id,External_System__c from Error_Log__c where Internal_ID__c =: conNew.Id];
                System.assertEquals(errorsInserted.size(), 0);
               // System.assertEquals(errorsInserted[0].External_System__c, 'B2B2C_Portal');
            }
            catch(System.DmlException ex) {}
        }
    }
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
            
            Account testBusAccount = new Account();
            testBusAccount.Name = 'TEST Account';
            testBusAccount.BP_Market__c = 'NAM';
            testBusAccount.BP_is_OHC_Account__c = true;
            testBusAccount.BillingCountryCode = 'US';
            testBusAccount.BillingPostalCode = '01072-6754';
            testBusAccount.BillingCity='Minipolis';
            insert testBusAccount;
            Contact con = new Contact();
            con.LastName = 'Test Contact';
            con.AccountId = testBusAccount.Id;
            con.BP_Market__c = 'NAM';
            insert con;  
            con.BP_Market__c = 'NAM';
            update con;
        }
        
    }
}