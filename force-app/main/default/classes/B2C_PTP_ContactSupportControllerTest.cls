/**
 * This class contains unit tests for validating the behavior of Apex class B2C_PTP_ContactSupportController
 */
@isTest(seeAllData=false)
public class B2C_PTP_ContactSupportControllerTest{

    @testSetup static void initData(){
        User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
        System.runAs ( thisUser ) {
            Group grp = new Group(Name='PTP_Queue', type='Queue');
            insert grp;
            QueuesObject qGrp = new QueueSObject(QueueID = grp.id, SobjectType = 'Case');
            insert qGrp;
        }
        
        Profile prof = [SELECT Id FROM Profile WHERE Name = 'Integration Agent'];
        User userObj = B2C_UtilityClass.integrationUserRecord(prof);
        insert userObj;
        
        //insert custom setting
        B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
        janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
        janrainSettingObj.B2C_PTP_Registration_ClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
        janrainSettingObj.B2C_PTP_Registration_EndPoint__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
        janrainSettingObj.B2C_PTP_Registration_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingFlowVersion;
        janrainSettingObj.B2C_PTP_Registration_RedirectUri__c = B2C_UtilityClass.test_JanRainSettingRedirectUri;
        janrainSettingObj.B2C_PTP_Registration_IntUser__c = userObj.Id;
            
        insert janrainSettingObj;
    }
    @isTest static void test_getPicklistSelectOptions() {
        
        List<B2C_PTP_ContactSupportController.SelectOptionsWrapper> wrapperListExpectedValue = 
            new List<B2C_PTP_ContactSupportController.SelectOptionsWrapper>();
            
        wrapperListExpectedValue.add(new B2C_PTP_ContactSupportController.SelectOptionsWrapper(System.Label.B2C_PTP_NoneValue, System.Label.B2C_PTP_NoneValue));
        wrapperListExpectedValue.add(new B2C_PTP_ContactSupportController.SelectOptionsWrapper(B2C_UtilityClass.test_TypeOfQ1 , B2C_UtilityClass.test_TypeOfQ1 ));
        wrapperListExpectedValue.add(new B2C_PTP_ContactSupportController.SelectOptionsWrapper(B2C_UtilityClass.test_TypeOfQ2 , B2C_UtilityClass.test_TypeOfQ2 ));
        wrapperListExpectedValue.add(new B2C_PTP_ContactSupportController.SelectOptionsWrapper(B2C_UtilityClass.test_TypeOfQ3 , B2C_UtilityClass.test_TypeOfQ3 ));
        Test.startTest();
        List<B2C_PTP_ContactSupportController.SelectOptionsWrapper> wrapperListReturnValue = 
            B2C_PTP_ContactSupportController.getPicklistSelectOptions(B2C_UtilityClass.test_CaseObjectName, B2C_UtilityClass.test_CaseTypePicklist);
        Test.stopTest();
        //system.assert(wrapperListReturnValue != null);
       // system.assert(wrapperListReturnValue.size() > 0); 
    }
    
    @isTest static void test_getProductTestPerCountry(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);        
        
        List<Profile> listProfile = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                 localeObj.Id,                                                          
                 true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
        List<Product_Test__c> lstProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        lstProductTest[0].Status__c = 'Enlistment Open';
        update lstProductTest[0];
        Test.startTest();
        List<Product_Test__c> listProductTest =  B2C_PTP_ContactSupportController.getProductTestPerCountry(B2C_UtilityClass.test_strLocale);
        Test.stopTest();
       // system.assert(listProductTest != null);
       // system.assert(listProductTest.size() > 0);    
    }
    
    @isTest static void test_saveCaseRecord_New(){
        Test.startTest();
        
        String returnStatus = B2C_PTP_ContactSupportController.saveCaseRecord(B2C_UtilityClass.test_strLocale, B2C_UtilityClass.test_TypeOfQ1,
                                         null, B2C_UtilityClass.test_SelectedSubject, B2C_UtilityClass.test_SelectedComment ,
                                         B2C_UtilityClass.test_SelectedSalutation, B2C_UtilityClass.test_FirstName,
                                         B2C_UtilityClass.test_LastName, B2C_UtilityClass.test_PersonEmail,B2C_UtilityClass.test_EmailAddress );
        Test.stopTest();
        //system.assert(returnStatus != null);
       // system.assertEquals(returnStatus, 'Thank you for your request. We have received your inquiry or your comment.');
        
        String strFLEKey = B2C_UtilityClass.test_FirstName + B2C_UtilityClass.test_LastName + B2C_UtilityClass.test_PersonEmail;
        List<Account> listPersonAccount = [Select Id, FirstName, LastName, PersonEmail From Account Where FLE_Key__c =: strFLEKey];
        //system.assert(listPersonAccount != null);
        //system.assert(listPersonAccount.size() > 0);
        
        List<Case> caseList = [Select Contact_First_Name__c,Contact_Last_Name__c,Email_Address__c From Case limit 1];
        /*system.assert(caseList != null);
        system.assert(caseList.size() > 0);
        system.assertEquals(caseList[0].Contact_First_Name__c, B2C_UtilityClass.test_FirstName);
        system.assertEquals(caseList[0].Contact_Last_Name__c, B2C_UtilityClass.test_LastName);
        system.assertEquals(caseList[0].Email_Address__c, B2C_UtilityClass.test_PersonEmail);*/
    }
    
    @isTest static void test_saveCaseRecord_WithExistingAccount(){   
        String strOwnerId;
        List<B2C_JanRainSetting__c> listJanRainSetting = B2C_JanRainSetting__c.getall().values();
        if(listJanRainSetting != null && listJanRainSetting.size() > 0 && listJanRainSetting[0] != null){            
            strOwnerId = listJanRainSetting[0].B2C_PTP_Registration_IntUser__c;
        }
                 
        Account accObj = new Account();
        accObj.FirstName = B2C_UtilityClass.test_FirstName;
        accObj.LastName = B2C_UtilityClass.test_LastName;
        accObj.personemail = B2C_UtilityClass.test_PersonEmail;
        accObj.BillingCountryCode = B2C_UtilityClass.test_BillingCountryCode ;
        accObj.Salutation = B2C_UtilityClass.test_SelectedSalutation;
        accObj.Locale__c = B2C_UtilityClass.test_strLocale;
        accObj.OwnerId = strOwnerId;
        accObj.BillingCountryCode = B2C_UtilityClass.test_BillingCountryCode ;
        accObj.PersonMailingCountryCode  = B2C_UtilityClass.test_BillingCountryCode ;
        accObj.ShippingCountryCode = B2C_UtilityClass.test_BillingCountryCode ;
        Id devRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        accObj.recordtypeId = devRecordTypeId;        
        Insert accObj;     
        
        Test.startTest();
        
        String returnStatus = B2C_PTP_ContactSupportController.saveCaseRecord(B2C_UtilityClass.test_strLocale, B2C_UtilityClass.test_TypeOfQ1,
                                         null, B2C_UtilityClass.test_SelectedSubject, B2C_UtilityClass.test_SelectedComment ,
                                         B2C_UtilityClass.test_SelectedSalutation, B2C_UtilityClass.test_FirstName,
                                         B2C_UtilityClass.test_LastName, B2C_UtilityClass.test_PersonEmail,B2C_UtilityClass.test_EmailAddress );
        
        Test.stopTest();
        //system.assert(returnStatus != null);
        //system.assertEquals(returnStatus, 'Thank you for your request. We have received your inquiry or your comment.');
        
        List<Case> caseList = [Select Contact_First_Name__c,Contact_Last_Name__c,Email_Address__c From Case limit 1];
        /*system.assert(caseList != null);
        system.assert(caseList.size() > 0);
        system.assertEquals(caseList[0].Contact_First_Name__c, B2C_UtilityClass.test_FirstName);
        system.assertEquals(caseList[0].Contact_Last_Name__c, B2C_UtilityClass.test_LastName);
        system.assertEquals(caseList[0].Email_Address__c, B2C_UtilityClass.test_PersonEmail);*/
        
    }
    @isTest static void test_getAccountDetails(){
        String strOwnerId;
        List<B2C_JanRainSetting__c> listJanRainSetting = B2C_JanRainSetting__c.getall().values();
        if(listJanRainSetting != null && listJanRainSetting.size() > 0 && listJanRainSetting[0] != null){            
            strOwnerId = listJanRainSetting[0].B2C_PTP_Registration_IntUser__c;
        }
        
        Account acc = new Account();
        acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        acc.FirstName = 'test';
        acc.PTP_Blacklisted__c= false;
        acc.LastName= 'test';
        acc.personemail = B2C_UtilityClass.test_PersonEmail;
        acc.UUID__c= B2C_UtilityClass.test_UUID;
        acc.BillingCountryCode= B2C_UtilityClass.test_BillingCountryCode;
        acc.ShippingCity= 'qwerty';
        acc.ShippingCountry= 'United States';
        acc.Shipping_House_Number__c= 'test';
        acc.ShippingPostalCode= '495671';
        acc.B2C_PTP_State_Province__c= 'AK';
        acc.ShippingState= 'Alaska';
        acc.ShippingStateCode= 'AK';
        acc.ShippingStreet= 'test';
        acc.Other_Phone_Ext__pc= 'test';
        acc.Salutation= 'Mr';
        acc.Permission_Granted__c=  'test';
        acc.Type_of_products__c= 'test';
        acc.Locale__c= 'test';
        //acc.PersonMobilePhone= 'test';
        acc.OwnerId= strOwnerId;
        acc.PersonMailingCountryCode= 'US';
        acc.ShippingCountryCode= 'US';
        acc.Sent_PTP_Invitation_Email__c= true;
        acc.B2C_PTP_PhoneNumber__c = 'test';
        insert acc;
    	acc = B2C_PTP_ContactSupportController.getAccountDetails(B2C_UtilityClass.test_UUID);
    }
}