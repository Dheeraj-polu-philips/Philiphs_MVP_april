/**
* This class contains unit tests for validating the behavior of Apex class B2C_PTP_ProductTestController
@Last modified by 27 Nov 2025    Shanvi - US4045088 ATHR issues(Avoid using Approval class methods, Email sending, async scheduling or queueing within loops.)
@ 04-Dec-2025 Hrishikesh  US4067585 changes related to SONAR fix
*
*/
@isTest(seeAllData=false)
private class B2C_PTP_ProductTestControllerTest {
      public static final String DEFAULT_PRODUCT_IMAGE_URL =
        'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global';

    
    @testSetup static void initData(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);        
        
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                                DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
            System.debug('listProductTest[0].Locale__r.Queue_ID__c=='+listProductTest[0].Locale__r.Queue_ID__c);
            listProductTest[3].Product_Imge_URL__c = createCommunityURLRecordList[0].B2C_PTP_Community_URL_Address__c ;
            listProductTest[3].Status__c='Closed - Published';
            listProductTest[3].Test_Summary__c = '';
            listProductTest[3].Answering_Options1__c = '';
            
            
            update listProductTest;
            
        }
    }
    
    /**
* This method will validate getProductTestsRecords method, 
* which will return number of records based on the parameter provided
*/
    @isTest static void test_getProductTestsRecords() {
        Test.startTest();
        List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
        List<B2C_PTP_ProductTestController.ProductTestEnlistedWrapper> productTestList = B2C_PTP_ProductTestController.getProductTestsRecords(5,'en_US','myemail@philips.com');
        
        Test.stopTest();  
        System.assert(productTestList != null);
        System.assertEquals( productTestList.size(),0);
    }
    
    @isTest static void test_getProductTestsRecords1() {
        Test.startTest();
        List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
        List<B2C_PTP_ProductTestController.ProductTestEnlistedWrapper> productTestList = B2C_PTP_ProductTestController.getProductTestsRecords(5,'en_US','myemailphilips.com');
        Test.stopTest();  
        System.assert(productTestList != null);
        System.assertEquals( productTestList.size(),0);
    }
    
    /**
* This method will validate getProductTestsRecords method, 
* which will return number of records based on the parameter provided
*/
    @isTest static void test_getProductTestsClosedRecords() {
        Test.startTest();
        List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
        List<Product_Test__c> productTestList = B2C_PTP_ProductTestController.getProductTestsClosedRecords(5,'en_US','','');
        List<Product_Test__c> productTestList1 = B2C_PTP_ProductTestController.getProductTestsClosedRecords(5,'en_US','A to Z','hyg');
        List<Product_Test__c> productTestList2 = B2C_PTP_ProductTestController.getProductTestsClosedRecords(5,'en_US','Z to A','hyg');
        List<Product_Test__c> productTestList3 = B2C_PTP_ProductTestController.getProductTestsClosedRecords(5,'en_US','Latest','test');
        List<Product_Test__c> productTestList4 = B2C_PTP_ProductTestController.getProductTestsClosedRecords(5,'en_US','Oldest','hyg');
        List<Product_Test__c> productTestList5 = B2C_PTP_ProductTestController.getProductTestsClosedRecords(5,'en_US','A to Z','');
        List<Product_Test__c> productTestList6 = B2C_PTP_ProductTestController.getProductTestsClosedRecords(5,'en_US','Z to A','');
        List<Product_Test__c> productTestList7 = B2C_PTP_ProductTestController.getProductTestsClosedRecords(5,'en_US','Latest','');
        List<Product_Test__c> productTestList8 = B2C_PTP_ProductTestController.getProductTestsClosedRecords(5,'en_US','Oldest','');
        List<Product_Test__c> productTestList9 = B2C_PTP_ProductTestController.getProductTestsClosedRecords(5,'en_US','','test');    
        Test.stopTest();  
        System.assert(productTestList != null);
        System.assertEquals( productTestList.size(),1);
    }
    
    
    
    /**
* This method will validate getLatestProductTest method
* which will return all records
*/
    @isTest static void test_getLatestProductTest() {
        Test.startTest();
        List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
        List<B2C_PTP_ProductTestController.ProductTestEnlistedWrapper> productTestList = B2C_PTP_ProductTestController.getLatestProductTest('en_US','myemail@philips.com');            
        Test.stopTest();  
        System.assert(productTestList != null);
        //System.assert( productTestList.size() > 0 );
    }
    
    
    /**
* This method will validate getLatestProductTest method
* which will return all records
*/
    @isTest static void test_getTotalTestsClosedRecords() {
        Test.startTest();
        List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();
        List<Product_Test__c> productTestList = B2C_PTP_ProductTestController.getTotalTestsClosedRecords('en_US');  
        
        Test.stopTest();  
        System.assert(productTestList != null);
        System.assert( productTestList.size() > 0 );
    }
    
    
    
    /**
* This method will validate test_getLocaleWrapperInfo method
* which will return all records
*/
    @isTest static void test_getLocaleWrapperInfo() {        
        Test.startTest();
        List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();           
        B2C_PTP_ProductTestController.getLocaleWrapperInfo('NL');
        
        Test.stopTest();         
    }
    
    /**
* This method will validate test_getLocaleWrapperInfo method
* which will return all records
*/
    @isTest static void test_getLocaleWrapperInfoUS() {
        Test.startTest();
        List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();           
        B2C_PTP_ProductTestController.getLocaleWrapperInfo(null);
        
        Test.stopTest();         
    }
    
    /**
* This method will validate test_getLocaleWrapperInfo method
* which will return all records
*/
    @isTest static void test_getUserCommunityURL() { 
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);           
            Product_Test__c ptestObj = new Product_Test__c();
            ptestObj.Name='ptestname';
            ptestObj.Test_Description__c='ptestdescription'; 
            ptestObj.Status__c='Draft';  
            ptestObj.Test_Start_Date__c=system.today();
            ptestObj.Test_End_Date__c= system.today();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];        
            
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            userObj.B2C_PTP_ProductTestId__c = ptestObj.Id;
            insert userObj;
        }
        System.runAs(userObj){
            Test.startTest();
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();           
            B2C_PTP_ProductTestController.getUserCommunityURL('en_US');
            Test.stopTest();
        } 
    }
    
    /**
* This method will validate test_getLocaleWrapperInfo method
* which will return all records
*/
    @isTest static void test_getUserCommunityURLUS() {        
        String strLocale;
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);           
            Product_Test__c ptestObj = new Product_Test__c();
            ptestObj.Name='ptestname';
            ptestObj.Test_Description__c='ptestdescription'; 
            ptestObj.Status__c='Draft';  
            ptestObj.Test_Start_Date__c=system.today();
            ptestObj.Test_End_Date__c= system.today();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];        
            
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            userObj.B2C_PTP_ProductTestId__c = ptestObj.Id;
            insert userObj;
            
        }
        System.runAs(userObj){
            Test.startTest();
            List<B2C_PTP_Community_URL__c> createCommunityURLRecordList = B2C_UtilityClass.createCommunityURLRecord();           
            B2C_PTP_ProductTestController.getUserCommunityURL(strLocale);
            Test.stopTest();
        }
    }
    
    /**
* This method will validate test_getSelectedPTRecord method
* which will return all records
*/
    
    @isTest static void test_getSelectedPTRecord(){ 
        Test.startTest();
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                            localeObj.Id,                                                          
                                                                            true);           
        Product_Test__c ptestObj = new Product_Test__c();
        ptestObj.Name='ptestname';
        ptestObj.Test_Description__c='ptestdescription'; 
        ptestObj.Status__c='Draft';  
        ptestObj.Test_Start_Date__c=system.today();
        ptestObj.Test_End_Date__c= system.today();
        ptestObj.Product__c = listProducts[0].Id;
        ptestObj.Locale__c = listProducts[0].LocaleId__c;         
        
        insert ptestObj;
        Id ptestID = ptestObj.id;
        String prodTestId = String.valueOf(ptestObj.id);
        B2C_PTP_ProductTestController.getSelectedPTRecord(prodTestId,1);
        
        Test.stopTest();  
        
    }   
    
    /**
* This method will validate getLocaleRecords method
* which will return list of locale records
*/
    @isTest static void test_getLocaleRecords(){
        Test.startTest();
        List<Locale__c> localeList=new List<Locale__c>();
        
        for(integer i=0;i<10;i++){
            Locale__c localeObj = new Locale__c();
            localeObj.Name = 'de_DE';
            localeObj.Loacle_ID__c = 'de_DE';
            localeObj.Translated_Country__c='Germany';
            localeObj.Translated_Language__c='German';
            localeObj.Language_Name__c='German';
            localeObj.Language__c='de';
            localeObj.Region__c='Europe';
            localeObj.PTP_Enabled__c=true;
            
            localeObj.PTP_Public_Group_Name__c = 'PTP_Germany Public Group';
            
            localeList.add(localeObj);
        }
        insert localeList;
        List<Locale__c> localeList2=B2C_PTP_ProductTestController.getLocaleRecords();
        Test.stopTest();
        System.assert( localeList != null);
        System.assertEquals( localeList.size(),10);
        
    }
    
    
    
    @isTest static void test_getLocaleGen(){
        Test.startTest();
        
        Locale__c localeObj = new Locale__c();
        localeObj.Loacle_ID__c = 'de_DE';
        
        localeObj.About_Philips_Link__c='http://www.philips.de/about/company/global/index.page';
        localeObj.Contact_Link__c='http://www.philips.de/c-w/support-home/support-contact-page.html';
        localeObj.Cookie_policy_Link__c='http://www.philips.de/a-w/cookie-richtlinie.html';
        localeObj.Investor_Relations_Link__c='http://www.philips.de/a-w/about-philips/investor-relations.html';
        localeObj.Terms_of_use_Link__c='http://www.philips.de/terms';
        
        insert localeObj;
        Locale__c locale2=B2C_PTP_ProductTestController.getLocaleGen(localeObj.Loacle_ID__c);
        Test.stopTest();
        System.assert( locale2 != null);
        
    }   
    
    
    @isTest static void test_getSelectedPTEnlistRecord(){
        
        Test.startTest();
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                            localeObj.Id,                                                          
                                                                            true);         
        Product_Test__c ptestObj = new Product_Test__c();
        ptestObj.Name='ptestname';
        ptestObj.Test_Description__c='ptestdescription'; 
        ptestObj.Status__c='Draft';  
        ptestObj.Test_Start_Date__c=system.today();
        ptestObj.Test_End_Date__c= system.today();  
        ptestObj.Product_TermsConditions_URL__c='Draft';  
        ptestObj.Answering_Options1__c='one';
        ptestObj.Answering_Options2__c='two';
        ptestObj.Answering_Options3__c='three';
        ptestObj.Answering_Options4__c='four';
        ptestObj.Answering_Options5__c='five';
        ptestObj.Answering_Options6__c='six';
        ptestObj.Answering_Options7__c='seven';
        ptestObj.Answering_Options8__c='eight';
        ptestObj.Answering_Options9__c='nine';
        ptestObj.Answering_Options10__c='ten';         
        ptestObj.Enlistment_Question_1__c='one';
        ptestObj.Enlistment_Question_2__c='two';
        ptestObj.Enlistment_Question_3__c='three';
        ptestObj.Enlistment_Question_4__c='four';
        ptestObj.Enlistment_Question_5__c='five';
        ptestObj.Enlistment_Question_6__c='six';
        ptestObj.Enlistment_Question_7__c='seven';
        ptestObj.Enlistment_Question_8__c='eight';
        ptestObj.Enlistment_Question_9__c='nine';
        ptestObj.Enlistment_Question_10__c='ten';         
        ptestObj.Type_of_Question1__c='Open-Ended';
        ptestObj.Type_of_Question2__c='Open-Ended';
        ptestObj.Type_of_Question3__c='Open-Ended';
        ptestObj.Type_of_Question4__c='Open-Ended';
        ptestObj.Type_of_Question5__c='Open-Ended';
        
        ptestObj.Type_of_Question7__c='Open-Ended';
        ptestObj.Type_of_Question8__c='Open-Ended';
        ptestObj.Type_of_Question9__c='Open-Ended';
        ptestObj.Type_of_Question10__c='Open-Ended';
        ptestObj.Type_of_Question2__c='Multiple Choice';
        ptestObj.Type_of_Question3__c='Multiple Choice';
        ptestObj.Type_of_Question4__c='Multiple Response';
        ptestObj.Type_of_Question5__c='Multiple Response';
        ptestObj.Type_of_Question6__c='Open-Ended';
        ptestObj.Type_of_Question7__c='Multiple Choice';
        ptestObj.Type_of_Question8__c='Multiple Choice';
        ptestObj.Type_of_Question9__c='Multiple Response';
        ptestObj.Type_of_Question10__c='Multiple Response';        
        ptestObj.Eligible_Answers_1__c='one';
        ptestObj.Eligible_Answers_2__c='two';
        ptestObj.Eligible_Answers_3__c='three';
        ptestObj.Eligible_Answers_4__c='four';
        ptestObj.Eligible_Answers_5__c='five';
        ptestObj.Eligible_Answers_6__c='six';
        ptestObj.Eligible_Answers_7__c='seven';
        ptestObj.Eligible_Answers_8__c='eight';
        ptestObj.Eligible_Answers_9__c='nine';
        ptestObj.Eligible_Answers_10__c='ten';         
        ptestObj.Product__c = listProducts[0].Id;
        ptestObj.Locale__c = listProducts[0].LocaleId__c;                          
        insert ptestObj;
        
        Id ptestID = ptestObj.id;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
        system.debug('pwrapper pwrapper '+ pwrapper );
        Test.stopTest(); 
        
        System.assert( pwrapper != null);
        System.assertEquals(ptestObj.Type_of_Question2__c,'Multiple Choice');
        System.assertEquals(ptestObj.Enlistment_Question_2__c,'two');
        System.assertEquals(ptestObj.Answering_Options2__c,'two');
        
    }
    
    @isTest static Void deleteImageAttachmentTest(){
        Test.startTest();
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(7,
                                                                            DEFAULT_PRODUCT_IMAGE_URL, 
                                                                            localeObj.Id,                                                          
                                                                            true);
        listProducts[0].Product_Country__c  = 'NL' ; 
        update listProducts;
        List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecords(listProducts, true);
        listProductTest[1].Product__c = listProducts[3].Id;
        update listProductTest;
        
        List<Attachment> attachListImage=  B2C_UtilityClass.createAttachmentRecord(listProductTest);
        System.assertNotEquals(null,attachListImage);
        List<Attachment> attachListManualNew=  B2C_UtilityClass.createAttachmentManualRecord(listProductTest);
        System.assertNotEquals(null,attachListManualNew);
        Test.stopTest();
    }
    
    @isTest static void test_getQuestions() {
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        
        Id ptestID;  
        System.runAs(u){
            List<Product2> prod= B2C_UtilityClass.createProductRecord();
            System.assertNotEquals(null,prod);
            List<Product_Test__c> prodTest=  B2C_UtilityClass.createProductTestRecords(prod);
            System.assertNotEquals(null,prod[0].Id);
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(prodTest[0]);  
            ptestRegObj.Person_Account__c=accObj.Id; 
            ptestRegObj.PDLM_Questionnaire_Status__c='Fill Questionnaire 1'; 
            insert ptestRegObj;
            List<Questionnaire__c> QuestList=B2C_UtilityClass.createQuestion(prodTest);
            QuestList[1].Type_of_Question__c = 'Multiple Choice' ;
            QuestList[1].Answering_Options__c = 'Multiple Choice' ;
            QuestList[1].Question__c = 'Multiple Choice Question' ;
            QuestList[1].Questionnaire_Batch__c = 'Questionnaire 1';     
            update QuestList;
            ptestID = prodTest[0].id;
            
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';        
            
            insert userObj ;
        }
        Test.startTest();
        
        System.runAs(userObj){
            Map<String,List<B2C_PTP_ProductTestController.QuestionsWrapper>> questionWrapperList = B2C_PTP_ProductTestController.getQuestions(ptestID,'');  
        }
        Test.stopTest();  
    }
    
    
    
    @isTest static void test_getOptionString() {
        Test.startTest();
        String OptionString;
        List<B2C_PTP_ProductTestController.OptionsWrapper> listofOptions = new List<B2C_PTP_ProductTestController.OptionsWrapper>();
        OptionString= B2C_PTP_ProductTestController.getOptionString(listofOptions );  
        
        Test.stopTest();  
    }
    @isTest static void test_sfAccountUpdate() {
        B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
        janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
        janrainSettingObj.B2C_PTP_PatchEndpoint__c =B2C_UtilityClass.test_JanRainSettingEndPoint;    
        insert janrainSettingObj;
        String  strPatchEndPoint = janrainSettingObj.B2C_PTP_PatchEndpoint__c;
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList44();
        ID AccID = acList[0].id;
        String strBodyAccount = '{\n' +
            '  "PersonMobilePhone":"2222222222",\n' +
            '  "Other_Phone_Ext__pc":"testing",\n'+
            '  "salutation":"Female",\n'+
            '  "ShippingStreet":"Moonlight",\n'+
            '  "ShippingCountryCode":"444",\n'+
            '  "ShippingCity":"galaxy",\n'+
            '  "ShippingPostalCode":"456321",\n'+
            '  "country":"Bhutan",\n'+
            '  "state":"ABC",\n'+
            '}';
        
        Test.startTest();
        String returnStatus = B2C_PTP_ProductTestController.sfAccountUpdate(strBodyAccount,AccID,strPatchEndPoint,acList[0].UUID__c,acList[0].Phone,acList[0].Locale__c,acList[0].ShippingStreet,acList[0].House_Number__c,acList[0].ShippingCity,acList[0].ShippingPostalCode,acList[0].ShippingCountryCode);
        Test.stopTest();  
    }
    
    @isTest static void test_updateJanrainPhone() {
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
        String strLocale = 'en_US';
        String strPhone = '9876543212';
        String strUUID= B2C_UtilityClass.test_UUID;
        String strAccessToken = '12345543234';
        B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
        janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
        janrainSettingObj.B2C_PTP_Registration_ClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
        janrainSettingObj.B2C_PTP_Update_Profile_EndPoint__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
        janrainSettingObj.B2C_PTP_Update_Profile_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingFlowVersion;
        janrainSettingObj.B2C_PTP_Confirm_Password_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingConfirmPFlowVersion;
        insert janrainSettingObj;
        
        
        Test.startTest();
        B2C_PTP_ProductTestController.updateJanrainPhone(strUUID,strPhone,strLocale);  
        
        Test.stopTest();  
    } 
    
    ///new methods
    @isTest static void test_getLoggedinUser(){     
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];        
            
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            
        }
        System.runAs(userObj){
            Test.startTest();
            userObj1 = B2C_PTP_ProductTestController.getLoggedinUser(); 
            Test.stopTest();
        }
        system.assert(userObj1 != null);
        system.assert(userObj.Id == userObj1.Id);
    }
    
    @isTest static void test_submitEnlistmentWithMultiResponse(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
            janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
            janrainSettingObj.B2C_PTP_Registration_ClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
            janrainSettingObj.B2C_PTP_Update_Profile_EndPoint__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
            janrainSettingObj.B2C_PTP_Update_Profile_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingFlowVersion;
            janrainSettingObj.B2C_PTP_Confirm_Password_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingConfirmPFlowVersion;
            insert janrainSettingObj;
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user 
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            system.debug('pwrapper.enlistQWrapperList'+pwrapper.enlistQWrapperList);
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 7){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 8){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 9){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 10){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US',FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistment(JSONString , ptestID , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'newyork', 'London', '453456', 'Abc', 'Abc123', '9256478',null,null,'fName','lName');
        }
        Test.stopTest();
    }  
    
    @isTest static void test_submitEnlistmentWithMultiResponse2(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
            janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
            janrainSettingObj.B2C_PTP_Registration_ClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
            janrainSettingObj.B2C_PTP_Update_Profile_EndPoint__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
            janrainSettingObj.B2C_PTP_Update_Profile_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingFlowVersion;
            janrainSettingObj.B2C_PTP_Confirm_Password_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingConfirmPFlowVersion;
            insert janrainSettingObj;
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment2();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;        
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 7){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 8){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 9){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US',FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistment(JSONString , ptestID , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'newyork', 'London', '453456', 'Abc', 'Abc123', '9256478',null,null,'fName','lName');
        }
        Test.stopTest();
    }  
    
    @isTest static void test_submitEnlistmentWithMultiResponse3(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
            janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
            janrainSettingObj.B2C_PTP_Registration_ClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
            janrainSettingObj.B2C_PTP_Update_Profile_EndPoint__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
            janrainSettingObj.B2C_PTP_Update_Profile_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingFlowVersion;
            janrainSettingObj.B2C_PTP_Confirm_Password_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingConfirmPFlowVersion;
            insert janrainSettingObj;
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment3(); 
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 7){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 8){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 9){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US',FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistment(JSONString , ptestID , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'newyork', 'London', '453456', 'Abc', 'Abc123', '9256478',null,null,'fName','lName');
        }
        Test.stopTest();
    }  
    
    @isTest static void test_submitEnlistmentWithMultipleChoice(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
            janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
            janrainSettingObj.B2C_PTP_Registration_ClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
            janrainSettingObj.B2C_PTP_Update_Profile_EndPoint__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
            janrainSettingObj.B2C_PTP_Update_Profile_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingFlowVersion;
            janrainSettingObj.B2C_PTP_Confirm_Password_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingConfirmPFlowVersion;
            insert janrainSettingObj;
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentMultipleChoice();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                    opt.optionVal = true;
                                }
                            } 
                        }
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                    opt.optionVal = true;
                                }
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                    opt.optionVal = true;
                                }
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                    opt.optionVal = true;
                                }
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                    opt.optionVal = true;
                                }
                            }
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US',FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistment(JSONString , ptestID , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'newyork', 'London', '453456', 'Abc', 'Abc123', '9256478',null,null,'fName','lName');
        }
        Test.stopTest();
    } 
    
    @isTest static void test_submitEnlistmentWithMultipleChoice2(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
            janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
            janrainSettingObj.B2C_PTP_Registration_ClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
            janrainSettingObj.B2C_PTP_Update_Profile_EndPoint__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
            janrainSettingObj.B2C_PTP_Update_Profile_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingFlowVersion;
            janrainSettingObj.B2C_PTP_Confirm_Password_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingConfirmPFlowVersion;
            insert janrainSettingObj;
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentMultipleChoice();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            system.debug('****pwrapper:'+pwrapper );
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            enlistQWrapper.strTextVal = 'Ans1';
                        }
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans2';
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            enlistQWrapper.strTextVal = 'Ans3';
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans4';
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 7){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 8){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 9){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 10){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US', FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistment(JSONString , ptestID , 'en_US', 'en_US' ,'jw6dhh', true , myprofileInfo, 'parkstreet', '402', 'newyork', 'London', '453456', 'Abc', 'Abc123', '9256478',null,null,'fName','lName');
        }
        Test.stopTest();
    } 
    
    @isTest static void test_submitEnlistmentWithMultipleChoice3(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
            janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
            janrainSettingObj.B2C_PTP_Registration_ClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
            janrainSettingObj.B2C_PTP_Update_Profile_EndPoint__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
            janrainSettingObj.B2C_PTP_Update_Profile_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingFlowVersion;
            janrainSettingObj.B2C_PTP_Confirm_Password_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingConfirmPFlowVersion;
            insert janrainSettingObj;
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentMultipleChoice2();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            enlistQWrapper.strTextVal = 'Ans1';
                        }
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans2';
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            enlistQWrapper.strTextVal = 'Ans3';
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans4';
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 7){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 8){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 9){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 10){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US',FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistment(JSONString , ptestID , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'newyork', 'London', '453456', 'Abc', 'Abc123', '9256478',null,null,'fName','lName');
        }
        Test.stopTest();
    } 
    
    @isTest static void test_submitEnlistmentWithMultipleChoice4(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
            janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
            janrainSettingObj.B2C_PTP_Registration_ClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
            janrainSettingObj.B2C_PTP_Update_Profile_EndPoint__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
            janrainSettingObj.B2C_PTP_Update_Profile_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingFlowVersion;
            janrainSettingObj.B2C_PTP_Confirm_Password_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingConfirmPFlowVersion;
            insert janrainSettingObj;
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentMultipleChoice3();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        }
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 7){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 8){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 9){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 10){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US', FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistment(JSONString , ptestID , 'en_US','en_US', 'jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'newyork', 'London', '453456', 'Abc', 'Abc123', '9256478',null,null,'fName','lName');
        }
        Test.stopTest();
    } 
    
    @isTest static void test_submitEnlistmentWithOpenEnded(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
            janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
            janrainSettingObj.B2C_PTP_Registration_ClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
            janrainSettingObj.B2C_PTP_Update_Profile_EndPoint__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
            janrainSettingObj.B2C_PTP_Update_Profile_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingFlowVersion;
            janrainSettingObj.B2C_PTP_Confirm_Password_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingConfirmPFlowVersion;
            insert janrainSettingObj;
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            
            insert userObj;
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();              
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            system.debug('test');
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 7){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 8){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 9){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 10){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US',FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistment(JSONString , ptestID , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'newyork', 'London', '453456', 'Abc', 'Abc123', '9256478',null,null,'fName','lName');
        }
        Test.stopTest();
    } 
    
    @isTest static void test_submitEnlistment(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123'; 
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();              
            insert ptestObj;
            ptestID = ptestObj.id;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());   
        }       
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            String strUUID  = userObj.FederationIdentifier;             
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US',FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistment(JSONString , 'ptestID' , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'newyork', 'London', '453456', 'Abc', 'Abc123', '9256478',null,null,'fName','lName');
        }
        system.assert(returnStatus != null);
        
        Test.stopTest();
    } 
    
    @isTest static void  test_getProductTestsRecordsCommunity(){     
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            
        }
        System.runAs(userObj){
            Test.startTest();
            List<B2C_PTP_ProductTestController.ProductTestEnlistedWrapper> productTestList = B2C_PTP_ProductTestController.getProductTestsRecords(5,'en_US','test@philips.com'); 
            System.assert(productTestList != null);
            Test.stopTest();
        }
    }
    
    @isTest static void  test_getLatestProductTestCommunity(){     
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        List<Product_Test__c> allProductTestList ;
        ID ptestID;
        Account accObj ;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            
        }
        System.runAs(userObj){
            Test.startTest();
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            allProductTestList = B2C_UtilityClass.ProductTestRecordsforLatestProductTest(listProducts);
            allProductTestList[0].Status__c = 'Enlistment Open';
            update allProductTestList;
            ptestID = allProductTestList[0].id;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(allProductTestList[0]);  
            ptestRegObj.Person_Account__c=accObj.ID ; 
            insert ptestRegObj;
            List<B2C_PTP_ProductTestController.ProductTestEnlistedWrapper> productTestList = B2C_PTP_ProductTestController.getLatestProductTest('en_US','Test-123');  
            System.assert(productTestList != null);
            Test.stopTest();
        }
    }
    
    @isTest static void  test_getLatestProductTestCommunity2(){     
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        List<Product_Test__c> allProductTestList ;
        ID ptestID;
        Account accObj ;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            
        }
        System.runAs(userObj){
            Test.startTest();
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);
            allProductTestList = B2C_UtilityClass.ProductTestRecordsforLatestProductTest(listProducts);
            allProductTestList[0].Status__c = 'Enlistment Open';
            update allProductTestList;
            List<B2C_PTP_ProductTestController.ProductTestEnlistedWrapper> productTestList = B2C_PTP_ProductTestController.getLatestProductTest('en_US','Test-123');  
            System.assert(productTestList != null);
            Test.stopTest();
        }
    }
    
    @isTest static void  test_getJanrainUserInfo(){     
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainUserInfo());  
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        string FLEDum;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            //---
            FLEDum = 'TestUsertestUser@test.com';
            //FLEDum = listAccount[0].FLE_Key__c;
            //---
            insert userObj;
        }
        System.runAs(userObj){
            Test.startTest();
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation responseObj = B2C_PTP_ProductTestController.getJanrainUserInfo('myemail@philips.com','en_US',FLEDum);
            System.assert(responseObj != null);
            Test.stopTest();
        }
    }
    
    @isTest static void test_getPTRupdate1(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ptestID = ptestObj.id;
            accID= accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj; 
        }       
        Test.startTest(); 
        System.runAs(userObj){
            Boolean getPTRupdateString; 
            //added below two lines to cover  createPTRattachement method US306755 @Rahul Sharma
            String ptId = ptestID;
            B2C_PTP_ProductTestController.createPTRattachement(ptId,'review 2','rh','.txt','body','.txt');
            getPTRupdateString= B2C_PTP_ProductTestController.getPTRupdate(ptestID ,'www.amazon.com', 1);   
        }              
        Test.stopTest();
    }
    
    @isTest static void test_getPTRupdate2(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ptestID = ptestObj.id;
            accID= accObj.id;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;   
        }       
        Test.startTest(); 
        System.runAs(userObj){
            Boolean getPTRupdateString;       
            getPTRupdateString= B2C_PTP_ProductTestController.getPTRupdate(ptestID ,'www.amazon.com', 2);   
        }              
        Test.stopTest();
    }
    
    @isTest static void test_getPTRupdate3(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ptestID = ptestObj.id;
            accID= accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;   
        }       
        Test.startTest(); 
        System.runAs(userObj){
            Boolean getPTRupdateString;       
            getPTRupdateString= B2C_PTP_ProductTestController.getPTRupdate(ptestID ,'www.amazon.com', 3);   
        }              
        Test.stopTest();
    }
    
    @isTest static void test_getPTRupdate4(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ptestID = ptestObj.id;
            accID= accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;   
        }       
        Test.startTest(); 
        System.runAs(userObj){
            Boolean getPTRupdateString;       
            getPTRupdateString= B2C_PTP_ProductTestController.getPTRupdate(ptestID ,'www.amazon.com', 4);   
        }              
        Test.stopTest();
    }
    
    @isTest static void test_getPTRupdate5(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ptestID = ptestObj.id;
            accID= accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;   
        }       
        Test.startTest();
        System.runAs(userObj){
            Boolean getPTRupdateString;       
            getPTRupdateString= B2C_PTP_ProductTestController.getPTRupdate(ptestID ,'www.amazon.com', 5);   
        }              
        Test.stopTest();
    }
    
    @isTest static void test_getTrackingNumber(){
        String trackingNumber;
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ptestID = ptestObj.id;
            accID= accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;   
        }       
        Test.startTest(); 
        System.runAs(userObj){
            trackingNumber = B2C_PTP_ProductTestController.getTrackingNumber(ptestID);    
        }              
        Test.stopTest();
    }
    @isTest static void test_checkAddressValid(){
        Id ptestID,accID;
        String streetVal, strTestId, houseNumVal, cityVal, stateVal, zipVal, countryVal, mobVal;
        String isAddressValid;
        Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
        //  accObj.ShippingState = 'Florida';
        insert accObj;
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
        System.assertNotEquals(null,localeObj);              
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                            localeObj.Id,                                                          
                                                                            true);         
        Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
        ptestObj.Product__c = listProducts[0].Id;
        ptestObj.Locale__c = listProducts[0].LocaleId__c;         
        insert ptestObj;
        ptestID = ptestObj.id;
        accID = accObj.ID;
        Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
        ptestRegObj.Person_Account__c=accID ; 
        insert ptestRegObj; 
        Test.startTest(); 
        streetVal = 'Test';
        houseNumVal = 'Test123';
        cityVal = 'New York';
        stateVal = 'New York';
        zipVal = '41356';
        countryVal = 'United States';
        String returnStatus;
        B2C_PTP_ProductTestController.checkAddressValid(streetVal, strTestId, houseNumVal, cityVal, stateVal, zipVal, countryVal, mobVal);    
        
        Test.stopTest();
    }
    @isTest static void test_checkEnlistTwice(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID;
        String strUUID;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            //---
            accObj.FLE_Key__c = 'wasshaikhwas1.shaik@wipro1.com';
			//---
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;
            
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ptestID = ptestObj.id;
            accID = accObj.ID;
            strUUID= userObj.FederationIdentifier;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;   
        }       
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            returnStatus = B2C_PTP_ProductTestController.checkEnlistTwice(strUUID,ptestID,FLEDum);    
        }              
        Test.stopTest();
    }
    
    @isTest static void test_getReviewLinks1(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID;
        Account accObj;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
        }       
        Test.startTest();
        System.runAs(userObj){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);                
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforReviewLinks();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;                
            insert ptestObj;
            ptestID = ptestObj.id;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accObj.ID ; 
            insert ptestRegObj;
            List<B2C_PTP_ProductTestController.ReviewLinkWrapper> reviewLinkWrapperList = B2C_PTP_ProductTestController.getReviewLinks(ptestID,'Preview');     
        }              
        Test.stopTest();
    }
    
    @isTest static void test_getReviewLinks2(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Account accObj;
        User userObj,userObj1;
        Id ptestID,accID,locId;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            
        }       
        Test.startTest();
        System.runAs(userObj){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
            locId = localeObj.Id;           
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);                
            RecordType ptRecType = [Select Id From RecordType Where Name = 'Known Products' limit 1];
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;                
            ptestObj.RecordTypeId = ptRecType.Id;                               
            insert ptestObj;
            ptestID = ptestObj.id;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordNoReview(ptestObj);  
            ptestRegObj.Person_Account__c=accObj.ID; 
            ptestRegObj.Locale1__c = locId; 
            insert ptestRegObj;  
            List<B2C_PTP_ProductTestController.ReviewLinkWrapper> reviewLinkWrapperList = B2C_PTP_ProductTestController.getReviewLinks(ptestID,'Preview');     
        }              
        Test.stopTest();
    }
    
    @isTest static void test_getReviewLinks3(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID,locId;
        Account accObj;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            
        }       
        Test.startTest();
        System.runAs(userObj){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
            locId = localeObj.Id;     
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);     
            RecordType ptRecType = [Select Id From RecordType Where Name = 'Known Products' limit 1];
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforReviewLinks();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;  
            ptestObj.RecordTypeId = ptRecType.Id;   
            insert ptestObj;
            ptestID = ptestObj.id;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordNoReview(ptestObj);  
            ptestRegObj.Person_Account__c=accObj.ID ; 
            ptestRegObj.Locale1__c = locId ; 
            insert ptestRegObj;  
            List<B2C_PTP_ProductTestController.ReviewLinkWrapper> reviewLinkWrapperList = B2C_PTP_ProductTestController.getReviewLinks(ptestID,'Preview');     
        }              
        Test.stopTest();
    }
    
    @isTest static void test_getReviewLinks4(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID,locId;
        Account accObj;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            
        }       
        Test.startTest();
        System.runAs(userObj){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
            locId = localeObj.Id;     
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);     
            System.assertNotEquals(null,listProducts);                                                                                
            RecordType ptRecType = [Select Id From RecordType Where Name = 'Known Products' limit 1];
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforReviewLinks();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;  
            ptestObj.RecordTypeId = ptRecType.Id;   
            insert ptestObj;
            ptestID = ptestObj.id;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordNoReview(ptestObj);  
            ptestRegObj.Person_Account__c=accObj.ID ; 
            ptestRegObj.Locale1__c = locId ; 
            insert ptestRegObj;  
            List<B2C_PTP_ProductTestController.ReviewLinkWrapper> reviewLinkWrapperList = B2C_PTP_ProductTestController.getReviewLinks(ptestID,'test');     
        }              
        Test.stopTest();
    }
    
    
    @isTest static void test_getMyProductTestsApprovedRecords(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj; 
            accID = accObj.ID; 
        }       
        Test.startTest();
        System.runAs(userObj){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);              
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;    
            insert ptestObj;
            ptestObj.Status__c='Enlistment Open';  
            update ptestObj;
            ptestID = ptestObj.id;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            ptestRegObj.Status__c='Approved';
            ptestRegObj.Blacklisted__c=false;
            insert ptestRegObj;  
            
            List<Product_Test__c> productTestList = B2C_PTP_ProductTestController.getMyProductTestsApprovedRecords(3);       
        }              
        Test.stopTest();
    }
    
    @isTest static void test_getTotalMyApprovedTestsRecords(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            accID = accObj.ID; 
        }       
        Test.startTest();
        System.runAs(userObj){
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();              
            insert ptestObj;
            ptestObj.Status__c='Enlistment Open';  
            update ptestObj;
            ptestID = ptestObj.id;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            ptestRegObj.Status__c='Approved';
            ptestRegObj.Blacklisted__c=false;
            insert ptestRegObj;  
            
            List<Product_Test__c> productTestList = B2C_PTP_ProductTestController.getTotalMyApprovedTestsRecords();       
        }              
        Test.stopTest();
    }
    
    @isTest static void test_getMyProductTestsClosedRecords(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID,locId;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            accID = accObj.ID; 
        }       
        Test.startTest();
        System.runAs(userObj){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);   
            locId = localeObj.Id;             
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);                
            RecordType ptRecType = [Select Id From RecordType Where Name = 'Known Products' limit 1];
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c; 
            ptestObj.RecordTypeId = ptRecType.Id;                               
            insert ptestObj;
            ptestObj.Status__c='Enlistment Open';  
            update ptestObj;
            ptestID = ptestObj.id;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            ptestRegObj.Status__c='Closed';
            ptestRegObj.Blacklisted__c=false;
            ptestRegObj.Locale1__c = locId; 
            insert ptestRegObj;  
            
            List<Product_Test__c> productTestList = B2C_PTP_ProductTestController.getMyProductTestsClosedRecords(3);       
        }              
        Test.stopTest();
    }
    
    @isTest static void test_getTotalMyClosedTestsRecords(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID,locId;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            accID = accObj.ID; 
        }       
        Test.startTest();
        System.runAs(userObj){
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);  
            locId = localeObj.Id;              
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);                
            RecordType ptRecType = [Select Id From RecordType Where Name = 'Known Products' limit 1];
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;               
            ptestObj.RecordTypeId = ptRecType.Id;                               
            insert ptestObj;
            ptestObj.Status__c='Enlistment Open';  
            update ptestObj;
            ptestID = ptestObj.id;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            ptestRegObj.Status__c='Closed';
            ptestRegObj.Blacklisted__c=false;
            ptestRegObj.Locale1__c = locId; 
            insert ptestRegObj;  
            
            List<Product_Test__c> productTestList = B2C_PTP_ProductTestController.getTotalMyClosedTestsRecords();       
        }              
        Test.stopTest();
    }
    
    @isTest static void test_getJanrainAccountDetails(){
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainUserInfo()); 
        String strUUID,strLocale ;
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            B2C_JanRainSetting__c janrainSettingobj = B2C_UtilityClass.janrainSettingforIntegrationObj();
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            strUUID = userObj.FederationIdentifier;
            strLocale = 'nl_NL';
        }       
        Test.startTest();
        System.runAs(userObj){
            B2C_PTP_ProductTestController.getJanrainAccountDetails(strUUID,strLocale);
        }              
        Test.stopTest();
    }
    @isTest static void test_getJanrainAccountDetails2(){
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainUserInfo()); 
        String strUUID,strLocale ;
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            B2C_JanRainSetting__c janrainSettingobj = B2C_UtilityClass.janrainSettingforIntegrationObj();
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            strUUID = userObj.FederationIdentifier;
            strLocale = 'ru_RU';
        }       
        Test.startTest();
        System.runAs(userObj){
            B2C_PTP_ProductTestController.getJanrainAccountDetails(strUUID,strLocale);
        }              
        Test.stopTest();
    }
    
    @isTest static void test_submitAnswers1(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        String strUUID;
        Id ptestID,accID;
        Questionnaire__c quesobj;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            strUUID  = userObj.FederationIdentifier;
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();              
            insert ptestObj;
            accID= accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID; 
            ptestRegObj.PDLM_Questionnaire_Status__c='Fill Questionnaire 2'; 
            insert ptestRegObj;
            ptestID = ptestObj.id;
            quesobj = new Questionnaire__c();
            quesobj.Type_of_Question__c = 'Multiple Response';
            quesobj.Question__c = 'two\nthree\nfour';
            quesobj.Product_Test_ID__c = ptestID;
            quesobj.Answering_Options__c = 'two\nthree\nfour' ;
            quesobj.Questionnaire_Batch__c = 'Questionnaire 2'; 
            insert quesobj;
            
        } 
        
        Test.startTest(); 
        string returnStatus;
        System.runAs(userObj){
            Map<String,List<B2C_PTP_ProductTestController.QuestionsWrapper>> qwrapper = B2C_PTP_ProductTestController.getQuestions(ptestID,'String');  
            Answer__c ansobj = new Answer__c();
            ansobj.Product_Test__c = ptestID;
            ansobj.Question__c = quesobj.ID; 
            ansobj.Answers__c = 'my Answer';
            insert ansobj;
            List<B2C_PTP_ProductTestController.QuestionsWrapper> ques = new List<B2C_PTP_ProductTestController.QuestionsWrapper>();
            for( String key: qwrapper.keySet())
            {
                ques = qwrapper.get(key);
            }
            String Questionwrapper = JSON.serialize(ques);
            returnStatus = B2C_PTP_ProductTestController.submitAnswers(Questionwrapper , ptestID,'submitbutton');
        }              
        Test.stopTest();
    }
    
    @isTest static void test_submitAnswers2(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        String strUUID;
        Id ptestID;
        Questionnaire__c quesobj;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            
            strUUID  = userObj.FederationIdentifier;
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();              
            insert ptestObj;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accObj.Id; 
            ptestRegObj.PDLM_Questionnaire_Status__c='Fill Questionnaire 3'; 
            insert ptestRegObj;
            ptestID = ptestObj.id;
            quesobj = new Questionnaire__c();
            quesobj.Type_of_Question__c = 'Multiple Choice';
            quesobj.Question__c = 'two\nthree\nfour';
            quesobj.Product_Test_ID__c = ptestID;
            quesobj.Answering_Options__c = 'two\nthree\nfour' ;
            insert quesobj;
            
        } 
        
        Test.startTest(); 
        string returnStatus;
        System.runAs(userObj){
            Map<String,List<B2C_PTP_ProductTestController.QuestionsWrapper>> qwrapper = B2C_PTP_ProductTestController.getQuestions(ptestID,'String');        
            Answer__c ansobj = new Answer__c();
            ansobj.Product_Test__c = ptestID;
            ansobj.Question__c = quesobj.ID; 
            ansobj.Answers__c = 'my Answer';
            insert ansobj;
            List<B2C_PTP_ProductTestController.QuestionsWrapper> ques = new List<B2C_PTP_ProductTestController.QuestionsWrapper>();
            for( String key: qwrapper.keySet())
            {
                ques = qwrapper.get(key);
            }
            String Questionwrapper = JSON.serialize(ques);
            returnStatus = B2C_PTP_ProductTestController.submitAnswers(Questionwrapper , ptestID,'submitbutton2');
        }              
        Test.stopTest();
    }
    
    @isTest static void test_submitAnswersWithNoAnswer(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        String strUUID;
        Id ptestID;
        Questionnaire__c quesobj;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            strUUID  = userObj.FederationIdentifier;
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();              
            insert ptestObj;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accObj.Id; 
            ptestRegObj.PDLM_Questionnaire_Status__c='Fill Questionnaire 1'; 
            insert ptestRegObj;
            ptestID = ptestObj.id;
            quesobj = new Questionnaire__c();
            quesobj.Type_of_Question__c = 'Multiple Response';
            quesobj.Question__c = 'two\nthree\nfour';
            quesobj.Product_Test_ID__c = ptestID;
            quesobj.Answering_Options__c = 'two\nthree\nfour' ;
            insert quesobj;
            
        } 
        
        Test.startTest(); 
        string returnStatus;
        System.runAs(userObj){
            Map<String,List<B2C_PTP_ProductTestController.QuestionsWrapper>> qwrapper = B2C_PTP_ProductTestController.getQuestions(ptestID,'Preview');        
            List<B2C_PTP_ProductTestController.QuestionsWrapper> ques = new List<B2C_PTP_ProductTestController.QuestionsWrapper>();
            for( String key: qwrapper.keySet())
            {
                ques = qwrapper.get(key);
            }
            String Questionwrapper = JSON.serialize(ques);
            returnStatus = B2C_PTP_ProductTestController.submitAnswers(Questionwrapper , ptestID,'submitbutton3');
        }              
        Test.stopTest();
    }
    // Divided into two test methods to avoid ATHR violations -US4045088
    @isTest 
    static void test_getProductTestFile_DataSetup() {
        
        // Create ContentVersion records
        List<ContentVersion> contentVer = new List<ContentVersion>();
        for (Integer i = 0; i < 2; i++) {
            contentVer.add(new ContentVersion(
                Title = 'ABC',
                PathOnClient = 'ABC.mp4',
                VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body')
            ));
        }
        insert contentVer;

        // Locale
        Locale__c localeObj = B2C_UtilityClass.createLocale(true);

        // User
        Id profileId = [SELECT Id FROM Profile WHERE Name='System Administrator' LIMIT 1].Id;
        List<User> userList = [SELECT Id FROM User WHERE ProfileId = :profileId AND IsActive = true LIMIT 1];
        User userObj;
        if(userList.size() == 0){
            userObj = B2C_UtilityClass.createUserRecord(profileId);        
        }
        else{
            userObj = userList[0];
        }

        System.runAs(userObj) {

            // Product setup
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(
                7,
                DEFAULT_PRODUCT_IMAGE_URL,
                localeObj.Id,
                true
            );
            System.assertNotEquals(null, listProducts);

            List<Product_Test__c> listProductTest = B2C_UtilityClass.createProductTestRecordsTest1(listProducts);

            // Bulk ContentVersion→ContentDocument lookup
            Set<Id> contentVersionIds = new Set<Id>();
            for (ContentVersion cv : contentVer) {
                contentVersionIds.add(cv.Id);
            }

            Map<Id, ContentVersion> contentVersionMap = new Map<Id, ContentVersion>(
                [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id IN :contentVersionIds]
            );

            List<ContentDocumentLink> clList = new List<ContentDocumentLink>();

            // Create CDL records — NO SOQL inside loop
            for (ContentVersion cv : contentVer) {
                ContentDocumentLink cl = new ContentDocumentLink();
                cl.ContentDocumentId = contentVersionMap.get(cv.Id).ContentDocumentId;
                cl.LinkedEntityId = listProductTest[0].Id;
                cl.ShareType = 'V';
                cl.Visibility = 'AllUsers';
                clList.add(cl);
            }

            insert clList;

            // Add feed
            insert new FeedItem(
                ParentId = listProductTest[0].Id,
                Body = 'Hello',
                RelatedRecordId = contentVer[0].Id
            );
              Test.startTest();

        // Call the controller method(s) you want to test
        String prodTest = String.valueOf(listProductTest[0].Id);
        B2C_PTP_ProductTestController.getProductTestFile(prodTest, '2');

        Test.stopTest();
        }
    }
    
    @isTest 
    static void test_getProductTestFile_ControllerCall() {

        // Create minimal test data (NO loops - ATHR compliant)
        Locale__c localeObj = B2C_UtilityClass.createLocale(true);
        
        Id profileId = [SELECT Id FROM Profile WHERE Name='System Administrator' LIMIT 1].Id;
        List<User> userList = [SELECT Id FROM User WHERE ProfileId = :profileId AND IsActive = true LIMIT 1];
        User userObj = (userList.size() == 0) ? B2C_UtilityClass.createUserRecord(profileId) : userList[0];
        
        List<Product_Test__c> ptList;
        System.runAs(userObj) {
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(
                7,
                DEFAULT_PRODUCT_IMAGE_URL,
                localeObj.Id,
                true
            );
            ptList = B2C_UtilityClass.createProductTestRecordsTest1(listProducts);
        }

        // Safety check (critical for deployment)
        System.assert(ptList.size() >= 4, 'Not enough Product_Test__c records created');

        Test.startTest();

        // Call controller 3 times like original test
        String prodTest = String.valueOf(ptList[0].Id);
        B2C_PTP_ProductTestController.getProductTestFile(prodTest, '2');
        
        prodTest = String.valueOf(ptList[3].Id);
        B2C_PTP_ProductTestController.getProductTestFile(prodTest, '2');
        
        prodTest = String.valueOf(ptList[1].Id);
        B2C_PTP_ProductTestController.getProductTestFile(prodTest, '1');

        Test.stopTest();
    }
    
    @isTest static void testGetProductTestMultiLanguage(){
        
        list<string> locale = new list<string> {'en_SA','fr_CH','de_CH'};
            list<string> localeCountry = new list<string> {'SA','CH','CH'};
                list<string> localeLanguage = new list<string> {'en_US','fr','de'};
                    list<Locale__c> listLocal = new list<Locale__c> ();
        integer count = 0 ;
        for(string str : locale){
            Locale__c localeObj = new Locale__c();
            localeObj.Name = str;
            localeObj.Loacle_ID__c = str;
            localeObj.PTP_Public_Group_Name__c = 'test record for test class';
            localeObj.Country_Code__c=localeCountry[count];
            localeObj.Language__c = localeLanguage[count];
            localeObj.SFDC_Language_ID__c = str;
            localeObj.PTP_Enabled__c = true;
            count += 1;
            listLocal.add(localeObj); 
        }
        if(listLocal.size() > 0){
            insert listLocal;
        }
        
        test.startTest();
        list<locale__c> loc1 = B2C_PTP_ProductTestController.getProductTestMultiLanguage(locale[0]);
        system.assertEquals('cy', loc1[0].SFDC_Language_ID__c);
        
        list<locale__c> loc2 =B2C_PTP_ProductTestController.getProductTestMultiLanguage(locale[1]);
        system.assertEquals(2, loc2.size());
        test.stopTest();
        
        
    }
    
    @isTest static void test_getFAQtopics (){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        FAQ__c fq = new FAQ__c(Name='TestFAQ');
        fq.Locale__c = localeObj.Id;
        insert fq;
        list<FAQ_Topic__c> testFAQ = B2C_PTP_ProductTestController.getFAQtopics(localeObj.Name);     
    }
    
    @isTest static void test_fetchCountryStateDependency(){
        List<B2B2C_Utility.CountryStateDependency> CSD = B2C_PTP_ProductTestController.fetchCountryStateDependency();
    }
    
    @isTest static void test_getSelectedPTRecordType(){ 
        Test.startTest();
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
        List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                            localeObj.Id,                                                          
                                                                            true); 
        RecordType  ptRecordType=   [SELECT Id FROM RecordType where Name = 'Known Products' Limit 1];          
        Product_Test__c ptestObj = new Product_Test__c();
        ptestObj.Name='ptestname';
        ptestObj.Test_Description__c='ptestdescription'; 
        ptestObj.Status__c='Draft';  
        ptestObj.Test_Start_Date__c=system.today();
        ptestObj.Test_End_Date__c= system.today();
        ptestObj.Product__c = listProducts[0].Id;
        ptestObj.Locale__c = listProducts[0].LocaleId__c;  
        ptestObj.RecordTypeId = ptRecordType.Id;       
        
        insert ptestObj;
        Id ptestID,ptestID1;
        ptestID = ptestObj.id;
        B2C_PTP_ProductTestController.getSelectedPTRecordType(ptestID);
        B2C_PTP_ProductTestController.getSelectedPTRecordType(ptestID1);              
        Test.stopTest();  
        
    }
    
    @isTest static void test_getMyPTR(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        String strUUID;
        Id ptestID,ptestID1;
        Questionnaire__c quesobj;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            strUUID  = userObj.FederationIdentifier;
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();              
            insert ptestObj;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accObj.Id; 
            ptestRegObj.PDLM_Questionnaire_Status__c='Fill Questionnaire 1'; 
            insert ptestRegObj;
            ptestID = ptestObj.id;
            
        } 
        
        Test.startTest(); 
        
        System.runAs(userObj){
            B2C_PTP_ProductTestController.getMyPTR(ptestID); 
            B2C_PTP_ProductTestController.getMyPTR(ptestID1); 
            B2C_PTP_ProductTestController.getUserCountry(); 
        }    
        Test.stopTest();
    }
    
    @isTest static void test_updateJanrainPhoneRU() {
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
        String strLocale = 'en_US';
        String strPhone = '9876543212';
        String strUUID= B2C_UtilityClass.test_UUID;
        String strAccessToken = '12345543234';
        String strStreet= 'test';
        String strnum= '9876543212';
        String strCity= 'NY';
        String strZip= '12345';
        String stryCountry = 'US';
        B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
        janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
        janrainSettingObj.B2C_PTP_Registration_ClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
        janrainSettingObj.B2C_PTP_Update_Profile_EndPoint__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
        janrainSettingObj.B2C_PTP_Update_Profile_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingFlowVersion;
        janrainSettingObj.B2C_PTP_Confirm_Password_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingConfirmPFlowVersion;
        insert janrainSettingObj;
        
        
        Test.startTest();
        String sdtr = B2C_PTP_ProductTestController.updateJanrainPhoneRussia(strUUID,strPhone,strLocale,strStreet, strnum, strCity, strZip, stryCountry);  
        
        Test.stopTest();  
    }  
    
    @isTest static void test_getPTRupdate6(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ptestID = ptestObj.id;
            accID= accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;   
        }       
        Test.startTest();
        System.runAs(userObj){
            Boolean getPTRupdateString;       
            getPTRupdateString= B2C_PTP_ProductTestController.getPTRupdate(ptestID ,'www.amazon.com', 6);   
        }              
        Test.stopTest();
    }
    @isTest static void test_getPTRupdate7(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ptestID = ptestObj.id;
            accID= accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;   
        }       
        Test.startTest();
        System.runAs(userObj){
            Boolean getPTRupdateString;       
            getPTRupdateString= B2C_PTP_ProductTestController.getPTRupdate(ptestID ,'www.amazon.com', 7);   
        }              
        Test.stopTest();
    }
    @isTest static void test_getPTRupdate8(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID,quesId;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            RecordType  ptRecordType=   [SELECT Id FROM RecordType where Name = 'UnKnown Products' Limit 1];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;  
            ptestObj.RecordTypeId = ptRecordType.Id;
            
            insert ptestObj;
            ptestID = ptestObj.id;
            accID= accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;  
            
            Questionnaire__c ques = new Questionnaire__c();
            ques.Question__c = 'Q1';
            ques.Product_Test_ID__c = ptestID; 
            ques.Type_of_Question__c = 'Open-Ended';
            insert ques;
            quesId = ques.Id;
        }       
        Test.startTest();
        System.runAs(userObj){
            Boolean getPTRupdateString;  
            Answer__c ans = new Answer__c();
            ans.Product_Test__c = ptestID;
            ans.Question__c = quesId; 
            ans.Answers__c = 'ahsmn';
            insert ans;    
            getPTRupdateString= B2C_PTP_ProductTestController.getPTRupdate(ptestID ,'www.amazon.com', 8);   
        }              
        Test.stopTest();
    }
    @isTest static void test_getPTRupdate9(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c; 
            
            insert ptestObj;
            ptestID = ptestObj.id;
            accID= accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;   
            
        }       
        Test.startTest();
        System.runAs(userObj){
            Boolean getPTRupdateString;       
            getPTRupdateString= B2C_PTP_ProductTestController.getPTRupdate(ptestID ,'www.amazon.com', 9);   
        }              
        Test.stopTest();
    }
    @isTest static void test_getPTRupdate10(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];
            RecordType  ptRecordType=   [SELECT Id FROM RecordType where Name = 'UnKnown Products' Limit 1];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            insert userObj;
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;
            ptestObj.RecordTypeId = ptRecordType.Id;
            insert ptestObj;
            ptestID = ptestObj.id;
            accID= accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;  
            
        }       
        Test.startTest();
        System.runAs(userObj){
            Boolean getPTRupdateString;       
            getPTRupdateString= B2C_PTP_ProductTestController.getPTRupdate(ptestID ,'www.amazon.com', 10);   
        }              
        Test.stopTest();
    }
   
    @isTest static void test_submitEnlistmentUDIWithMultiResponse(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user 
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment2();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            ptestRegObj.Blacklisted__c=true;
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            system.debug('pwrapper.enlistQWrapperList'+pwrapper.enlistQWrapperList);
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 7){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 8){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 9){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 10){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US',FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistmentUDI(JSONString , ptestID , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'Montana', 'NV', '453456', 'US', '', '',null,null,'fName','lName');
        }
        Test.stopTest();
    }
    
    @isTest static void test_sfAccountUpdateUDI() {
        
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList44();
        ID AccID = acList[0].id;
        String strBodyAccount = '{\n' +
            '  "PersonMobilePhone":"2222222222",\n' +
            '  "Other_Phone_Ext__pc":"testing",\n'+
            '  "salutation":"Female",\n'+
            '  "ShippingStreet":"Moonlight",\n'+
            '  "ShippingCountryCode":"444",\n'+
            '  "ShippingCity":"galaxy",\n'+
            '  "ShippingPostalCode":"456321",\n'+
            '  "country":"Bhutan",\n'+
            '  "state":"ABC",\n'+
            '}';
        
        Test.startTest();
        String returnStatus = B2C_PTP_ProductTestController.sfAccountUpdateUDI(strBodyAccount,AccID);
        Test.stopTest();  
    }
    
    @isTest static void test_submitEnlistmentWithMultiResponseUDI2(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment2();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;        
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 7){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 8){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 9){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US',FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistmentUDI(JSONString , ptestID , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'newyork', 'NV', '453456', 'IN', '', '',null,null,'fName','lName');
        }
        Test.stopTest();
    }  
    
    @isTest static void test_submitEnlistmentWithMultiResponseUDI3(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment3(); 
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 7){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 8){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 9){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Response'){                        
                            for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                opt.optionVal = true;
                            }
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US',FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistmentUDI(JSONString , ptestID , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'newyork', 'NV', '453456', 'IN', '', '',null,null,'fName','lName');
        }
        Test.stopTest();
    }  
    
    @isTest static void test_submitEnlistmentWithMultipleChoiceUDI(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentMultipleChoice();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                    opt.optionVal = true;
                                }
                            } 
                        }
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                    opt.optionVal = true;
                                }
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                    opt.optionVal = true;
                                }
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                    opt.optionVal = true;
                                }
                            }
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            if(enlistQWrapper.strTextVal == System.Label.B2C_PTP_PleaseSelectOption){
                                for(B2C_PTP_ProductTestController.OptionsWrapper opt: enlistQWrapper.listofOptions){
                                    opt.optionVal = true;
                                }
                            }
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US',FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistmentUDI(JSONString , ptestID , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'Montana', 'NV', '453456', 'IN', '', '',null,null,'fName','lName');
        }
        Test.stopTest();
    } 
    
    @isTest static void test_submitEnlistmentWithMultipleChoiceUDI2(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentMultipleChoice();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            system.debug('****pwrapper:'+pwrapper );
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            enlistQWrapper.strTextVal = 'Ans1';
                        }
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans2';
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            enlistQWrapper.strTextVal = 'Ans3';
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans4';
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 7){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 8){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 9){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 10){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US', FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistmentUDI(JSONString , ptestID , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'newyork', 'NV', '453456', 'IN', '', '',null,null,'fName','lName');
        }
        Test.stopTest();
    } 
    
    @isTest static void test_submitEnlistmentWithMultipleChoiceUDI3(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentMultipleChoice2();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            enlistQWrapper.strTextVal = 'Ans1';
                        }
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans2';
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            enlistQWrapper.strTextVal = 'Ans3';
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans4';
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 7){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 8){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 9){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 10){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = 'Ans5';
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US',FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistmentUDI(JSONString , ptestID , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'newyork', 'NV', '453456', 'IN', '', '',null,null,'fName','lName');
        }
        Test.stopTest();
    } 
    
    @isTest static void test_submitEnlistmentWithMultipleChoiceUDI4(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
            janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
            janrainSettingObj.B2C_PTP_Registration_ClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
            janrainSettingObj.B2C_PTP_Update_Profile_EndPoint__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
            janrainSettingObj.B2C_PTP_Update_Profile_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingFlowVersion;
            janrainSettingObj.B2C_PTP_Confirm_Password_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingConfirmPFlowVersion;
            insert janrainSettingObj;
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentMultipleChoice3();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        }
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 7){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 8){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 9){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 10){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Multiple Choice'){ 
                            enlistQWrapper.strTextVal = System.Label.B2C_PTP_PleaseSelectOption;
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US', FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistmentUDI(JSONString , ptestID , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'newyork', 'NV', '453456', 'IN', '', '',null,null,'fName','lName');
        }
        Test.stopTest();
    } 
    
    @isTest static void test_submitEnlistmentWithOpenEndedUDI(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        Id ptestID;
        User userObj,userObj1;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
            
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            
            insert userObj;
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();              
            insert ptestObj;
            ID accID = accObj.ID;
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            ptestID = ptestObj.id;
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            if(pwrapper.enlistQWrapperList != null && !pwrapper.enlistQWrapperList.isEmpty()){
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 1){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            system.debug('test');
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 2){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 3){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 4){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 5){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 6){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 7){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 8){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 9){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
                for(B2C_PTP_ProductTestController.EnlistQuestionsWrapper enlistQWrapper : pwrapper.enlistQWrapperList){                
                    if(enlistQWrapper.qNum == 10){ 
                        if(enlistQWrapper.strTypeOfQuestion == 'Open-Ended'){                        
                            
                        } 
                    }
                }
            }
        }
        
        
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpGetAccessToken());
            String strUUID  = userObj.FederationIdentifier;
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US',FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistmentUDI(JSONString , ptestID , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'newyork', 'NV', '453456', 'IN', '', '',null,null,'fName','lName');
        }
        Test.stopTest();
    } 
    
    @isTest static void test_submitEnlistmentUDI(){
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID;
        string FLEDum;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123'; 
            FLEDum = listAccount[0].FLE_Key__c;
            insert userObj;
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();              
            insert ptestObj;
            ptestID = ptestObj.id;
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());   
        }       
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            String strUUID  = userObj.FederationIdentifier;             
            pwrapper = B2C_PTP_ProductTestController.getSelectedPTEnlistRecord(ptestID);
            String JSONString = JSON.serialize(pwrapper);
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation myProfileInfoWrapper = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(strUUID,'en_US',FLEDum);
            String myProfileInfo = JSON.serialize(myProfileInfoWrapper);
            returnStatus = B2C_PTP_ProductTestController.submitEnlistmentUDI(JSONString , ptestID , 'en_US', 'en_US','jw6dhh' , true , myprofileInfo, 'parkstreet', '402', 'newyork', 'NV', '453456', 'IN', '', '',null,null,'fName','lName');
        }
        system.assert(returnStatus != null);
        
        Test.stopTest();
    } 
    @isTest static void test_checkEnlistTwiceUDI(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        Id ptestID,accID;
        String strUUID;
        String personalEmail;
        String FLE;
        B2C_PTP_ProductTestController.ProductTestWrapper pwrapper;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c,PersonEmail FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            
            insert userObj;
            
            
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            ptestID = ptestObj.id;
            accID = accObj.ID;
            strUUID= userObj.FederationIdentifier;
            personalEmail = listAccount[0].PersonEmail;
            //---
            FLE = 'wasshaikhwas1.shaik@wipro1.com';
            //FLE = listAccount[0].FLE_Key__c;
            //---
            Product_Test_Registration__c  ptestRegObj= B2C_UtilityClass.getProductTestRegistrationRecordforCommunityUser(ptestObj);  
            ptestRegObj.Person_Account__c=accID ; 
            insert ptestRegObj;   
        }       
        Test.startTest(); 
        String returnStatus;
        System.runAs(userObj){
            returnStatus = B2C_PTP_ProductTestController.checkEnlistTwiceUDI(strUUID,ptestID,FLE,personalEmail);    
        }              
        Test.stopTest();
    }
    
     @isTest static void  test_getAccountInformationforEnlistment(){     
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainUserInfo());  
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
       
        Account accObj;
       
        List<Account> listAccount; 
        string FLEDum;
        String personEmail; 
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            listAccount = [SELECT Id,UUID__c,ShippingStreet, PersonContactId,FLE_Key__c,PersonEmail  FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
          
            FLEDum = listAccount[0].FLE_Key__c;
            personEmail = listAccount[0].PersonEmail;
            insert userObj;
            
        }
        System.runAs(userObj){
            Test.startTest();
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation responseObj = B2C_PTP_ProductTestController.getAccountInformationforEnlistment(listAccount[0].UUID__c,'en_US',FLEDum,personEmail);

            System.assert(responseObj != null);
            Test.stopTest();
        }
    }
    
     @isTest static void  test_getAccountInformationforEnlistment1(){     
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainUserInfo());  
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj1;
        Account accObj1; 
        List<Account> listAccount; 
        string FLEDum;
        String personEmail; 
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            
            accObj1= B2C_UtilityClass.getAccountRecordforPTR();
            accObj1.ShippingStreet ='MG Road,Test';
		    insert accObj1;
            listAccount = [SELECT Id,UUID__c,ShippingStreet, PersonContactId,FLE_Key__c,PersonEmail  FROM Account WHERE Id =: accObj1.Id];
            //insert a community user
           
            userObj1= B2C_UtilityClass.getCommunityUserRecord();
            userObj1.ContactId = listAccount[0].PersonContactId ;
            userObj1.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            personEmail = listAccount[0].PersonEmail;
            insert userObj1;
        }
        System.runAs(userObj1){
            Test.startTest();
            B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation responseObj = B2C_PTP_ProductTestController.getAccountInformationforEnlistment(listAccount[0].UUID__c,'en_US',FLEDum,personEmail);
            System.assert(responseObj != null);
            Test.stopTest();
        }
        
    }
   
    
    @isTest static void test_getLoginOrRegisterURL(){
        Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
        
        B2C_PTP_ProductTestController.OnLoadWrapper wrapper = B2C_PTP_ProductTestController.getLoginOrRegisterURL('en_US');
    }
    
    @isTest static void test_encryptdecrypt(){
        Account accObj;
        accObj= B2C_UtilityClass.getAccountRecordforPTR();
        insert accObj;
        String accId=accObj.Id;
        String encrypt = B2C_PTP_ProductTestController.encrypt(accId);
        String decrypt = B2C_PTP_ProductTestController.decrypt(encrypt);
    }
    
    @isTest static void test_getLoginOrRegisterURLVF(){
        
        B2C_PTP_ProductTestController.getLoginOrRegisterURLVF();
    }
    @isTest static void test_getUserWrapper(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        Account accObj;
        List<Account> listAccount; 
        string FLEDum;
        String personEmail; 
        String accID;
        String testUrl;
        String uuid;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            listAccount = [SELECT Id,UUID__c, PersonContactId,FLE_Key__c,PersonEmail  FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            personEmail = listAccount[0].PersonEmail;
            accID = listAccount[0].Id;
            testUrl ='/services/data/v49.0/sobjects/Account/'+accID;
            uuid = listAccount[0].UUID__c;
            insert userObj;
        }
        System.runAs(userObj){
            Test.startTest();
             String strResBody = '{"udata":{"username":null,"siteLoginUrl":null,"provider":"UDI_Login_en_IN","locale":null,"link":null,"lastName":"class chk","identifier":"'+accObj.UUID__c+'","fullName":null,"firstName":"test","email":"'+accObj.PersonEmail+'","attributeMap":{"locale":"en-IN","phonenumbers main":null,"phone numbers mobile":null,"phone numbers daytime":null,"postal code":null,"region":null,"country":"IN","locality":null,"house number":null,"address3":null,"address2":null,"address1":null,"consent email marketing opted in":"false","consent terms and conditions.opted in at":null,"consent data transfer opted in at":null,"phone number verified":null,"phone number":null,"birthdate":null,"gender":null,"sub":"'+accObj.UUID__c+'","email_verified":"true"}},"strlocale":"en_US","strlang":"en_US","isInsert":false,"accObj":{"attributes":{"type":"Account","url":"'+testUrl+'"},"B2C_PTP_Auth_Name__c":"UDI_Login_en_US","FirstName":"test","LastName":"class chk","PersonEmail":"'+accObj.PersonEmail+'","Permission_Granted__c":"Opt Out","Gender__c":null,"Locale__c":"en_IN","BillingCountryCode":"IN","PersonMailingCountryCode":"IN","ShippingCountryCode":"IN","UUID__c":"'+accObj.UUID__c+'","Id":"'+accObj.Id+'"},"accId":"'+accObj.Id+'"}';
          // String strResBody = '{"udata":{"username":null,"siteLoginUrl":null,"provider":"UDI_Login_en_IN","locale":null,"link":null,"lastName":"class chk","identifier":"'+accObj.UUID__c+'","fullName":null,"firstName":"test","email":"'+accObj.PersonEmail+'","attributeMap":{"locale":"ja_JP","phonenumbers main":null,"phone numbers mobile":null,"phone numbers daytime":null,"postal code":null,"region":null,"country":"IN","locality":null,"house number":null,"address3":null,"address2":null,"address1":null,"consent email marketing opted in":"false","consent terms and conditions.opted in at":null,"consent data transfer opted in at":null,"phone number verified":null,"phone number":null,"birthdate":null,"gender":null,"sub":"'+accObj.UUID__c+'","email_verified":"true"}},"strlocale":"ja_JP","strlang":"en_US","isInsert":false,"accObj":{"attributes":{"type":"Account","url":"'+testUrl+'"},"B2C_PTP_Auth_Name__c":"UDI_Login_en_US","FirstName":"test","LastName":"class chk","PersonEmail":"'+accObj.PersonEmail+'","Permission_Granted__c":"Opt Out","Gender__c":null,"Locale__c":"en_IN","BillingCountryCode":"IN","PersonMailingCountryCode":"IN","ShippingCountryCode":"IN","UUID__c":"'+accObj.UUID__c+'","Id":"'+accObj.Id+'"},"accId":"'+accObj.Id+'"}';
            B2C_PTP_ProductTestController.B2C_PTP_LoginWrapper  wrap = B2C_PTP_ProductTestController.getUserWrapper(strResBody);
          
            Test.stopTest();
        }
    }
    @isTest static void test_getUserWrapper1(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        Account accObj;
        List<Account> listAccount; 
        string FLEDum;
        String personEmail; 
        String accID;
        String testUrl;
        String uuid;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            //insert a person account
            accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            listAccount = [SELECT Id,UUID__c, PersonContactId,FLE_Key__c,PersonEmail  FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            FLEDum = listAccount[0].FLE_Key__c;
            personEmail = listAccount[0].PersonEmail;
            accID = listAccount[0].Id;
            testUrl ='/services/data/v49.0/sobjects/Account/'+accID;
            uuid = listAccount[0].UUID__c;
            insert userObj;
        }
        System.runAs(userObj){
            Test.startTest();
            // String strResBody = '{"udata":{"username":null,"siteLoginUrl":null,"provider":"UDI_Login_en_IN","locale":null,"link":null,"lastName":"class chk","identifier":"'+accObj.UUID__c+'","fullName":null,"firstName":"test","email":"'+accObj.PersonEmail+'","attributeMap":{"locale":"en-IN","phonenumbers main":null,"phone numbers mobile":null,"phone numbers daytime":null,"postal code":null,"region":null,"country":"IN","locality":null,"house number":null,"address3":null,"address2":null,"address1":null,"consent email marketing opted in":"false","consent terms and conditions.opted in at":null,"consent data transfer opted in at":null,"phone number verified":null,"phone number":null,"birthdate":null,"gender":null,"sub":"'+accObj.UUID__c+'","email_verified":"true"}},"strlocale":"en_US","strlang":"en_US","isInsert":false,"accObj":{"attributes":{"type":"Account","url":"'+testUrl+'"},"B2C_PTP_Auth_Name__c":"UDI_Login_en_US","FirstName":"test","LastName":"class chk","PersonEmail":"'+accObj.PersonEmail+'","Permission_Granted__c":"Opt Out","Gender__c":null,"Locale__c":"en_IN","BillingCountryCode":"IN","PersonMailingCountryCode":"IN","ShippingCountryCode":"IN","UUID__c":"'+accObj.UUID__c+'","Id":"'+accObj.Id+'"},"accId":"'+accObj.Id+'"}';
            String strResBody = '{"udata":{"username":null,"siteLoginUrl":null,"provider":"UDI_Login_en_IN","locale":null,"link":null,"lastName":"class chk","identifier":"'+accObj.UUID__c+'","fullName":null,"firstName":"test","email":"'+accObj.PersonEmail+'","attributeMap":{"locale":"ja_JP","phonenumbers main":null,"phone numbers mobile":null,"phone numbers daytime":null,"postal code":null,"region":null,"country":"IN","locality":null,"house number":null,"address3":null,"address2":null,"address1":null,"consent email marketing opted in":"false","consent terms and conditions.opted in at":null,"consent data transfer opted in at":null,"phone number verified":null,"phone number":null,"birthdate":null,"gender":null,"sub":"'+accObj.UUID__c+'","email_verified":"true"}},"strlocale":"ja_JP","strlang":"en_US","isInsert":false,"accObj":{"attributes":{"type":"Account","url":"'+testUrl+'"},"B2C_PTP_Auth_Name__c":"UDI_Login_en_US","FirstName":"test","LastName":"class chk","PersonEmail":"'+accObj.PersonEmail+'","Permission_Granted__c":"Opt Out","Gender__c":null,"Locale__c":"en_IN","BillingCountryCode":"IN","PersonMailingCountryCode":"IN","ShippingCountryCode":"IN","UUID__c":"'+accObj.UUID__c+'","Id":"'+accObj.Id+'"},"accId":"'+accObj.Id+'"}';
            B2C_PTP_ProductTestController.B2C_PTP_LoginWrapper  wrap = B2C_PTP_ProductTestController.getUserWrapper(strResBody);
          
            Test.stopTest();
        }
    }

   private static Map<String,String> setupAuthProviderConfig () 
            { 
                Map<String,String> authProviderConfiguration = new Map<String,String>(); 
                authProviderConfiguration.put('ProviderType', 'Custom'); 
                authProviderConfiguration.put('friendlyName','UDI_Login_en_US' ); 
				authProviderConfiguration.put('OAUTH_TOKEN','testToken' );
                authProviderConfiguration.put('CLIENT_ID','wdba1ee5-66e8-4402-a874-6dd0d66166ea' );
                authProviderConfiguration.put('CLIENT_SECRET','wYPIx1rVs00F6QTz4ts6ditOLr_stmDDMPHwGvbQd2ym');
                return authProviderConfiguration; 
            
            } 
    
 
    @isTest static void test_authdataresponse(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        Account accObj;
        List<Account> listAccount; 
         Locale__c  localeObj ;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
              localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            listAccount = [SELECT Id,UUID__c, PersonContactId,FLE_Key__c,PersonEmail  FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            userObj.B2C_PTP_PageName__c ='EnlistPage';
            userObj.B2C_PTP_ProductTestId__c = ptestObj.Id;
            
            insert userObj;
            //localeObj.SFDC_Language_Id__c ='en_IN';
            //insert localeObj;
        }
        System.runAs(userObj){
            Test.startTest();
            
            //String strbody='{"address.country":"US","consent_email_marketing.opted_in":false,"consent_email_marketing.updated_at":"2020-08-22 11:06:08 +0000","created_at":"2020-08-22 11:06:08.107989 +0000","email":"hybristestsit@mailinator.com","email_verified":true,"family_name":"hybris2020","gender":"female","given_name":"Test","global_sub":"capture-v1://philips.eval.janraincapture.com/nt5dqhp6uck5mcu57snuy8uk6c/user/e0977f59-2d22-4493-97dc-2fc5ae054ab6","phonenumbers.main":"123-999","sub":"e0977f59-2d22-4493-97dc-2fc5ae054ab6","updated_at":2134972860,"uuid":"6"}';
            String strbody='{"address.country":"US","consent_email_marketing.opted_in":false,"consent_email_marketing.updated_at":"2020-08-22 11:06:08 +0000","created_at":"2020-08-22 11:06:08.107989 +0000","email":"'+accObj.PersonEmail+'","email_verified":true,"family_name":"hybris2020","gender":"female","given_name":"Test","global_sub":null,"phonenumbers.main":"123-999","sub":"'+accObj.UUID__c +'","updated_at":2134972860,"uuid":"'+accObj.UUID__c +'"}';
            Auth.UserData authUser = B2C_PTP_ProductTestController.authdataresponse(strbody);
            B2C_PTP_ProductTestController.updateUserUDI(authUser,'id_ID');
            
            Test.stopTest();
        }
    }
    
     @isTest static void test_authdataresponse_enlistValidStructure(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        Account accObj;
        List<Account> listAccount; 
         Locale__c  localeObj ;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
              localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,DEFAULT_PRODUCT_IMAGE_URL, 
                                                                                localeObj.Id,                                                          
                                                                                true);         
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistmentOpenEnded();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;         
            insert ptestObj;
            accObj= B2C_UtilityClass.getAccountRecordforPTR();
            insert accObj;
            listAccount = [SELECT Id,UUID__c, PersonContactId,FLE_Key__c,PersonEmail  FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            userObj.B2C_PTP_PageName__c ='EnlistPage';
            userObj.B2C_PTP_ProductTestId__c = ptestObj.Id;
            
            insert userObj;
            
            /*B2C_PTP_EnlistmentValidationStructure__mdt structure = new B2C_PTP_EnlistmentValidationStructure__mdt();
             structure.Active__c = true;
            structure.Allowed_Special_Characters__c = '1234567890';
            structure.Error_Message_Characters__c = 'Geben Sie Zahlen von 0-9 ein';
            structure.Error_Message_Length__c = 'Die Länge der eingegebenen Telefonnummer sollte zwischen 8 und 12 liegen.';
            structure.Field_API_Name__c = 'MobileNumber';
            structure.Help_Text__c = '';
            structure.maximumLength__c = 8;
             structure.minimumLength__c = 12;
             structure.MasterLabel = 'de_DE';
             structure.DeveloperName = 'de_DE_MobileNumber Test';
            insert structure;*/
            List<B2C_PTP_EnlistmentValidationStructure__mdt> structure = [Select MasterLabel,Active__c,Field_API_Name__c,minimumLength__c,maximumLength__c,Help_Text__c,Error_Message_Length__c,Error_Message_Characters__c,Allowed_Special_Characters__c from B2C_PTP_EnlistmentValidationStructure__mdt where Field_API_Name__c != null];
            B2C_PTP_ProductTestController.getEnlistmentValidationStructure('de_DE');

            //localeObj.SFDC_Language_Id__c ='en_IN';
            //insert localeObj;
        }
        System.runAs(userObj){
            Test.startTest();
            
            //String strbody='{"address.country":"US","consent_email_marketing.opted_in":false,"consent_email_marketing.updated_at":"2020-08-22 11:06:08 +0000","created_at":"2020-08-22 11:06:08.107989 +0000","email":"hybristestsit@mailinator.com","email_verified":true,"family_name":"hybris2020","gender":"female","given_name":"Test","global_sub":"capture-v1://philips.eval.janraincapture.com/nt5dqhp6uck5mcu57snuy8uk6c/user/e0977f59-2d22-4493-97dc-2fc5ae054ab6","phonenumbers.main":"123-999","sub":"e0977f59-2d22-4493-97dc-2fc5ae054ab6","updated_at":2134972860,"uuid":"6"}';
            String strbody='{"address.country":"US","consent_email_marketing.opted_in":false,"consent_email_marketing.updated_at":"2020-08-22 11:06:08 +0000","created_at":"2020-08-22 11:06:08.107989 +0000","email":"'+accObj.PersonEmail+'","email_verified":true,"family_name":"hybris2020","gender":"female","given_name":"Test","global_sub":null,"phonenumbers.main":"123-999","sub":"'+accObj.UUID__c +'","updated_at":2134972860,"uuid":"'+accObj.UUID__c +'"}';
            Auth.UserData authUser = B2C_PTP_ProductTestController.authdataresponse(strbody);
            B2C_PTP_ProductTestController.updateUserUDI(authUser,'id_ID');
             B2C_PTP_ProductTestController.getEnlistmentValidationStructure('de_DE');
            Test.stopTest();
        }
    }
 
     @isTest static void test_ValidStructureWrapper(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj;
        Account accObj;
        List<Account> listAccount; 
         Locale__c  localeObj ;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
             Test.startTest();
            
            B2C_PTP_ProductTestController.ValidStructureWrapper ValidWrp = new B2C_PTP_ProductTestController.ValidStructureWrapper();
            ValidWrp.active = true;
            ValidWrp.MasterLabel = 'test';
            ValidWrp.AllowedSpecialCharacters = 'test';
            ValidWrp.FieldAPIName = 'test';
            ValidWrp.FormatValue = 'test';
            ValidWrp.Length = 4.0;
            ValidWrp.minimumLength = 2 ;
            ValidWrp.maximumLength = 4;
           // ValidWrp.Id = 'hgfhdyt3545';
			//B2C_PTP_ProductTestController.ValidStructureWrapper ValidWrp2 = new B2C_PTP_ProductTestController.ValidStructureWrapper(true,'test','test','test','test', 4.0,2,3,'fj42536');
            Test.stopTest();
           }
        
    }
}