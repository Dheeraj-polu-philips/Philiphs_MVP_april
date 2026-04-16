/**
 * This class contains unit tests for validating the behavior of Apex class LightningLoginFormController 
 */
@isTest(seeAllData=false)
    private class B2C_PTP_LightningLoginFormControllerTest{
        Public Static Final String StrP = 'Philips@12';
         @testSetup static void initData(){ 
            B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
            janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
            janrainSettingObj.B2C_PTP_Registration_ClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
            janrainSettingObj.B2C_PTP_AccessToken_EndPoint__c = B2C_UtilityClass.test_JanRainSettingAccessTokenEndPoint;
            janrainSettingObj.B2C_PTP_Registration_EndPoint__c = B2C_UtilityClass.test_JanRainSettingEndPoint;
            janrainSettingObj.B2C_PTP_Registration_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingFlowVersion;
            janrainSettingObj.B2C_PTP_Registration_RedirectUri__c = B2C_UtilityClass.test_JanRainSettingRedirectUri;
            janrainSettingObj.B2C_PTP_Registration_IntUser__c = B2C_UtilityClass.test_JanRainSettingRegistrationIntUser;
            janrainSettingObj.B2C_PTP_DirectAccessClientSecret__c = B2C_UtilityClass.test_JanRainSettingDirectAccessClientSecret;
            janrainSettingObj.B2C_PTP_DirectAccessClientId__c = B2C_UtilityClass.test_JanRainSettingDirectAccessClientId;
            janrainSettingObj.B2C_PTP_Update_Profile_FlowVersion__c =B2C_UtilityClass.test_JanRainSettingProfileFlowVersion;    
            janrainSettingObj.B2C_PTP_PatchEndpoint__c =   B2C_UtilityClass.test_JanRainSettingPatchEndpoint;  
            janrainSettingObj.B2C_PTP_PatchIntegrationUserName__c = B2C_UtilityClass.test_JanRainSettingPatchIntegrationUserName;
            janrainSettingObj.B2C_PTP_PatchIntegrationUserPwd__c = B2C_UtilityClass.test_JanRainSettingPatchIntegrationUserP; 
            janrainSettingObj.B2C_PTP_AuthEndpoint__c = B2C_UtilityClass.test_JanRainSettingPatchEndpoint;  
            janrainSettingObj.B2C_URL__c = 'https://philips.eval.janraincapture.com/entity.find?type_name=user';
            janrainSettingObj.B2C_PTP_ForgotPassword_EndPoint__c = 'https://philips.eval.janraincapture.com/oauth/forgot_password_native';
            janrainSettingObj.B2C_PTP_Confirm_Password_FlowVersion__c = B2C_UtilityClass.test_JanRainSettingConfirmPFlowVersion; 
            janrainSettingObj.B2C_PTP_Update_Profile_EndPoint__c = 'https://philips.eval.janraincapture.com/oauth/update_profile_native'; 
            insert janrainSettingObj;
         }   
        
        @isTest
        static void test_handleAssertion_Success() {
			User usr = [Select id from User where id=:userinfo.getUserId()];        
        	System.RunAs(usr){
            Test.setMock(HttpCalloutMock.class, new HandleAssertionMock());
            
            Test.startTest(); // Resets governor limits
            String result = LightningLoginFormController.handleAssertion('testToken');
            Test.stopTest();
            
            // Validate response
            System.assertNotEquals(null, result, 'Expected non-null response');
            }}
        
        // Mock class
        public class HandleAssertionMock implements HttpCalloutMock {
            public HTTPResponse respond(HTTPRequest req) {
                // Validate request parameters
                System.assertEquals('POST', req.getMethod(), 'Expected POST method');
                System.assertEquals(
                    'application/x-www-form-urlencoded', 
                    req.getHeader('Content-Type'),
                    'Incorrect Content-Type'
                );
                
                // Return mock response
                HttpResponse res = new HttpResponse();
                res.setStatusCode(200);
                res.setBody('{"token":"valid"}');
                return res;
            }
        }
        public class UpdateSFUserMock implements HttpCalloutMock {
            public HTTPResponse respond(HTTPRequest req) {
                // Validate request properties
                System.assertEquals('POST', req.getMethod(), 'Expected POST method');
                System.assert(req.getEndpoint().contains('User/'), 'Endpoint should include User/');
                System.assert(req.getEndpoint().contains('?_HttpMethod=PATCH'), 'Endpoint should include PATCH param');
                System.assertEquals('application/json', req.getHeader('Content-Type'), 'Incorrect Content-Type');
                
                // Return mock response
                HttpResponse res = new HttpResponse();
                res.setStatusCode(200);
                res.setBody('{"status":"success"}');
                return res;
            }
        }
        
        
    @isTest static void test_handleJanrainLogin(){
            List<B2C_JanRainSetting__c> listSettings = [Select id, B2C_PTP_AccessToken_EndPoint__c, B2C_PTP_AuthEndpoint__c,
                    B2C_PTP_Confirm_Password_FlowVersion__c, B2C_PTP_DirectAccessClientId__c, B2C_PTP_DirectAccessClientSecret__c,
                    B2C_PTP_ForgotPassword_EndPoint__c,B2C_PTP_PatchEndpoint__c, B2C_PTP_PatchIntegrationUserName__c, 
                    B2C_PTP_PatchIntegrationUserPwd__c, B2C_PTP_Registration_ClientId__c, B2C_PTP_Registration_EndPoint__c,
                    B2C_PTP_Registration_FlowVersion__c, B2C_PTP_Registration_IntUser__c, B2C_PTP_Registration_RedirectUri__c,
                    B2C_PTP_RegistrationUpdateEntity__c, B2C_PTP_SearchEndPoint__c, B2C_PTP_TypeName__c,B2C_PTP_Update_Profile_EndPoint__c,
                    B2C_PTP_Update_Profile_FlowVersion__c FROM B2C_JanRainSetting__c];
            system.debug('****listSettings :'+listSettings );
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResloginForEnlist());
            String username = 'diksha19july@gmail.com';
            String strP1 = StrP;
            Boolean enlistOnly = true;
            String strLocale = B2C_UtilityClass.test_strLocale;
            Boolean reviewOnly;
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment(); 
            
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            
            Product_Test__c  ptestObj3= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment();
            ptestObj3.Product__c = listProducts[0].Id;
            ptestObj3.Locale__c = listProducts[0].LocaleId__c;
        
            insert ptestObj3;
             Test.startTest();           
                LightningLoginFormController.B2C_PTP_LoginWrapper wrapperMethod = 
                LightningLoginFormController.handleJanrainLogin(username, strP1, ptestObj.Id,ptestObj.Product_Test_Number__c, enlistOnly,strLocale,reviewOnly);      
            Test.stopTest();    
        } 
        
       

        
        @isTest
        static void test_updateSFUser_Callout() {
            User usr = [Select id from User where id=:userinfo.getUserId()];        
        	System.RunAs(usr){
            
            // Set mock callout
            Test.setMock(HttpCalloutMock.class, new UpdateSFUserMock());
            
            Test.startTest();
            // Call with dummy data (userId can be any valid Id)
            LightningLoginFormController.updateSFUser('{"test":"data"}', UserInfo.getUserId());
            Test.stopTest();
            
            // No assertions needed—mock validates request structure
            }}
		
      
        
        @isTest
        static void test_constructor() {
            User usr = [Select id from User where id=:userinfo.getUserId()];        
        	System.RunAs(usr){
            LightningLoginFormController controller = new LightningLoginFormController();
            System.assertNotEquals(null, controller);
            }}
        
        @isTest
        static void test_accountCreation() {
            User usr = [Select id from User where id=:userinfo.getUserId()];        
        System.RunAs(usr){
            List<Account> accounts = B2C_UtilityClass.getAccountRecord();
            insert accounts;
            System.assert(accounts.size() > 0);
        }}
        

        @isTest static void test_handleJanrainLogin_1(){
        
            List<B2C_JanRainSetting__c> listSettings = [Select id, B2C_PTP_AccessToken_EndPoint__c, B2C_PTP_AuthEndpoint__c,
                    B2C_PTP_Confirm_Password_FlowVersion__c, B2C_PTP_DirectAccessClientId__c, B2C_PTP_DirectAccessClientSecret__c,
                    B2C_PTP_ForgotPassword_EndPoint__c,B2C_PTP_PatchEndpoint__c, B2C_PTP_PatchIntegrationUserName__c, 
                    B2C_PTP_PatchIntegrationUserPwd__c, B2C_PTP_Registration_ClientId__c, B2C_PTP_Registration_EndPoint__c,
                    B2C_PTP_Registration_FlowVersion__c, B2C_PTP_Registration_IntUser__c, B2C_PTP_Registration_RedirectUri__c,
                    B2C_PTP_RegistrationUpdateEntity__c, B2C_PTP_SearchEndPoint__c, B2C_PTP_TypeName__c,B2C_PTP_Update_Profile_EndPoint__c,
                    B2C_PTP_Update_Profile_FlowVersion__c FROM B2C_JanRainSetting__c];
            system.debug('****listSettings :'+listSettings );
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResloginForEnlist());
            String username = 'diksha19july@gmail.com';
            String strP2 = StrP;
            Boolean enlistOnly = false;
            String strLocale = B2C_UtilityClass.test_strLocale;
            Boolean reviewOnly;
            
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment();
            ptestObj.Product__c = listProducts[0].Id;
            ptestObj.Locale__c = listProducts[0].LocaleId__c;
            
            
            insert ptestObj;
             Test.startTest();           
                LightningLoginFormController.B2C_PTP_LoginWrapper wrapperMethod = 
                LightningLoginFormController.handleJanrainLogin(username, strP2, ptestObj.Id,ptestObj.Product_Test_Number__c, enlistOnly,strLocale,reviewOnly);      
            Test.stopTest();  
        }
        
        
        /**
     * This is the test method used for checking weather Username Password is Enabled
     */
    @isTest static void test_IsUsernamePasswordEnabled() {
    
    Test.startTest();
         Boolean IsUsernamePasswordEnabled= LightningLoginFormController.getIsUsernamePasswordEnabled();          
        Test.stopTest();  
    }
    
    /**
     * This is the test method used for checking weather Self registration is Enabled
     */
    @isTest static void test_getIsSelfRegistrationEnabled() {
    
    Test.startTest();
         Boolean IsSelfRegistrationEnabled = LightningLoginFormController.getIsSelfRegistrationEnabled();          
        Test.stopTest();  
    }
    
     /**
     * This is the test method used to get Self Registration Url 
     */
    @isTest static void test_getSelfRegistrationUrl() {
  
    Test.startTest();
         String SelfRegistrationUrl = LightningLoginFormController.getSelfRegistrationUrl();          
        Test.stopTest();  
    } 
  
    public static void test_primaryAddress() {
    
    Test.startTest();
          String address1 = 'newyork';
         String houseNumber = '123';
         String city = 'japan';
        String state ='Nepal';
        String country = 'india';
        String phone = '9234567123';
         String zip = '495671';
        LightningLoginFormController.primaryAddress myTest = new LightningLoginFormController.primaryAddress('address1','houseNumber','city','state', 'country','phone','zip');

         //String Login = myTest('address1','houseNumber','city','state', 'country','phone','zip' );
             
        Test.stopTest();  
    }
    
    /**
     * Thisis the test method used for Login for Enlistment in community
     */
   @isTest static void test_loginForEnlist() {
                  Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResloginForEnlist());
                  String username = 'abc'; 
                 
                  String productTestId = '1234';
                  String strLocale = B2C_UtilityClass.test_strLocale;
                  String strLanguage = B2C_UtilityClass.test_strLanguage;
                  String emailAddress = B2C_UtilityClass.test_EmailAddress;
       String strLocale1 = B2C_UtilityClass.test_strLocale1;
        Account accObj = new Account(); 
    accObj.FirstName = B2C_UtilityClass.test_FirstName;
    accObj.LastName =  B2C_UtilityClass.test_LastName;
    accObj.PersonEmail= B2C_UtilityClass.test_PersonEmail;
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
            janrainSettingObj.B2C_PTP_Registration_IntUser__c = B2C_UtilityClass.test_JanRainSettingRegistrationIntUser;
            janrainSettingObj.B2C_PTP_DirectAccessClientSecret__c = B2C_UtilityClass.test_JanRainSettingDirectAccessClientSecret;
            janrainSettingObj.B2C_PTP_DirectAccessClientId__c = B2C_UtilityClass.test_JanRainSettingDirectAccessClientId;
            janrainSettingObj.B2C_PTP_Update_Profile_FlowVersion__c =B2C_UtilityClass.test_JanRainSettingProfileFlowVersion;    
            janrainSettingObj.B2C_PTP_PatchEndpoint__c =   B2C_UtilityClass.test_JanRainSettingPatchEndpoint;  
            janrainSettingObj.B2C_PTP_PatchIntegrationUserName__c = B2C_UtilityClass.test_JanRainSettingPatchIntegrationUserName;
            janrainSettingObj.B2C_PTP_PatchIntegrationUserPwd__c = B2C_UtilityClass.test_JanRainSettingPatchIntegrationUserP; 
            janrainSettingObj.B2C_PTP_AuthEndpoint__c = B2C_UtilityClass.test_JanRainSettingPatchEndpoint;      
            insert janrainSettingObj;
        // Set mock callout class
        Test.startTest();
        system.debug('second debug');
      
        Test.stopTest();
    }
        
    @isTest static void test_janrainForgotPassword() {
    List<B2C_JanRainSetting__c> listSetting = [select id from B2C_JanRainSetting__c];
    system.debug('***listSetting:'+listSetting);
                  Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainForgotPassword());
                  
                  String strLocale = B2C_UtilityClass.test_strLocale;
                  String strLanguage = B2C_UtilityClass.test_strLanguage;
                  String emailAddress = B2C_UtilityClass.test_EmailAddress;
               
               //insert custom setting
           // Set mock callout class
        Test.startTest();

        LightningLoginFormController.ForgotPasswordWrapper wrapperMethod = LightningLoginFormController.janrainForgotPassword(emailAddress ,strLocale ,strLanguage);
        Test.stopTest();
       system.debug('****returnStatus in test:'+wrapperMethod);
       // system.assertEquals(returnStatus,System.Label.B2C_PTP_RegistrationSuccessful);
    
    }
        
      
        
        
    @isTest static void test_janrainForgotPasswordException() {
                  //Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainForgotPassword());
                 
                  String strLocale = B2C_UtilityClass.test_strLocale;
                  String strLanguage = B2C_UtilityClass.test_strLanguage;
                  String emailAddress = B2C_UtilityClass.test_EmailAddress;
               
               
        // Set mock callout class
        Test.startTest();

        LightningLoginFormController.ForgotPasswordWrapper wrapperMethod = LightningLoginFormController.janrainForgotPassword(emailAddress ,strLocale ,strLanguage);
        Test.stopTest();
       system.debug('****returnStatus in test:'+wrapperMethod);
       // system.assertEquals(returnStatus,System.Label.B2C_PTP_RegistrationSuccessful);
    
   }
        
   
    @isTest static void test_janrainConfirmPassword() {
                  Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainConfirmPwd());
                  String passwordField = B2C_UtilityClass.test_pField;  
                  String cnfpasswordField = B2C_UtilityClass.test_cnfpField;
                  String strLocale = B2C_UtilityClass.test_strLocale;
                  String strLanguage = B2C_UtilityClass.test_strLanguage;
                   // Changed the email address to cover code for US291211 Author @ Rahul Sharma
                  String emailAddress = 'rahul.sharma72@wipro.com';
                  //B2C_UtilityClass.test_EmailAddress1;
                  String strCode = B2C_UtilityClass.test_strCode;
                  //String strAccessToken = 'gjqekpjrd3ux8as8';
        
                    Account accObj = new Account(); 
                    accObj.FirstName = B2C_UtilityClass.test_FirstName;
                    accObj.LastName =  B2C_UtilityClass.test_LastName;
                    accObj.PersonEmail= 'username@philips.com';
                    accObj.UUID__c= B2C_UtilityClass.test_UUID; 
                    
                    insert accObj;
               
               
        // Set mock callout class
        Test.startTest();

        LightningLoginFormController.ForgotPasswordWrapper wrapperMethod = LightningLoginFormController.janrainConfirmPassword(passwordField,cnfpasswordField ,strLocale ,strLanguage,strCode,emailAddress);
        Test.stopTest();
       system.debug('****returnStatus in test:'+wrapperMethod);
              
    
    }
    
   @isTest static void test_janrainConfirmPassword1() {
                  Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainForgotPwd1());
                  String passwordField = B2C_UtilityClass.test_pField;  
                  String cnfpasswordField = B2C_UtilityClass.test_cnfpField;
                  String strLocale = B2C_UtilityClass.test_strLocale;
                  String strLanguage = B2C_UtilityClass.test_strLanguage;
                  // Changed the email address to cover code for US291211 Author @ Rahul Sharma
                  String emailAddress = 'bi5ZytEAvEee9nofuVyfOKr9b2R8gZ9EzvCh03vfcuqU1xK3D+alRrdAnVrtFECM';//B2C_UtilityClass.test_EmailAddress1;
                  String strCode = B2C_UtilityClass.test_strCode;
                  //String strAccessToken = 'https://philips.eval.janraincapture.com/access/getAccessToken?type_name=user&uuid=9e0b561e-7900-473b-8bbb-2c02eb5a7f34&client_id=xupebjwvdcb9deyyfqk9pqv2t3s5mz9v&client_secret=5w3p64595vc47yugzqs9ysx2sg5syt86';
                  String strAccessToken = 'z49929w9vtfbrspr';

                    Account accObj = new Account(); 
                    accObj.FirstName = B2C_UtilityClass.test_FirstName;
                    accObj.LastName =  B2C_UtilityClass.test_LastName;
                    accObj.PersonEmail= 'username@philips.com';
                    accObj.UUID__c= B2C_UtilityClass.test_UUID;
        
                    
                    insert accObj;
    
        // Set mock callout class
        Test.startTest();
        //AccessTokenWrapper accessTokenRes = new AccessTokenWrapper('test','testError','testStat','testCode');
        LightningLoginFormController.ForgotPasswordWrapper wrapperMethod = LightningLoginFormController.janrainConfirmPassword(passwordField,cnfpasswordField ,strLocale ,strLanguage,strCode,emailAddress);
        Test.stopTest();
        
    }
    
    
    
    @isTest static void test_janrainConfirmPassword2() {
                 
                  
                  String passwordField = B2C_UtilityClass.test_pField;  
                  String cnfpasswordField = B2C_UtilityClass.test_cnfpField;
                  String strLocale = B2C_UtilityClass.test_strLocale;
                  String strLanguage = B2C_UtilityClass.test_strLanguage;
                  // Changed the email address to cover code for US291211 Author @ Rahul Sharma
                  String emailAddress = 'bi5ZytEAvEee9nofuVyfOKr9b2R8gZ9EzvCh03vfcuqU1xK3D+alRrdAnVrtFECM';//B2C_UtilityClass.test_EmailAddress1;
                  String strCode = B2C_UtilityClass.test_strCode;
                  //String strAccessToken = 'https://philips.eval.janraincapture.com/access/getAccessToken?type_name=user&uuid=9e0b561e-7900-473b-8bbb-2c02eb5a7f34&client_id=xupebjwvdcb9deyyfqk9pqv2t3s5mz9v&client_secret=5w3p64595vc47yugzqs9ysx2sg5syt86';
                  String strAccessToken = 'z49929w9vtfbrspr';

                    Account accObj = new Account(); 
                    accObj.FirstName = B2C_UtilityClass.test_FirstName;
                    accObj.LastName =  B2C_UtilityClass.test_LastName;
                    accObj.PersonEmail= 'username@philips.com';
                    accObj.UUID__c= B2C_UtilityClass.test_UUID;
                    //accObj.Locale__c= 'en_US';
                    
                    insert accObj;
                    
    
                // Set mock callout class
                 Test.startTest();
                 Test.setMock(HttpCalloutMock.class, new B2C_PTP_UserProfileControllerMock());
                //AccessTokenWrapper accessTokenRes = new AccessTokenWrapper('test','testError','testStat','testCode');
                LightningLoginFormController.ForgotPasswordWrapper wrapperMethod = LightningLoginFormController.janrainConfirmPassword(passwordField,cnfpasswordField ,strLocale ,strLanguage,strCode,emailAddress);
                Test.stopTest();
        
    }
    
    
    @isTest static void test_janrainConfirmPassword3() {
                  Test.setMock(HttpCalloutMock.class, new B2C_PTP_UserProfileControllerMock_2());
                  String passwordField = B2C_UtilityClass.test_pField;  
                  String cnfpasswordField = B2C_UtilityClass.test_cnfpField;
                  String strLocale = B2C_UtilityClass.test_strLocale;
                  String strLanguage = B2C_UtilityClass.test_strLanguage;
                  // Changed the email address to cover code for US291211 Author @ Rahul Sharma
                  String emailAddress = 'bi5ZytEAvEee9nofuVyfOKr9b2R8gZ9EzvCh03vfcuqU1xK3D+alRrdAnVrtFECM';//B2C_UtilityClass.test_EmailAddress1;
                  String strCode = B2C_UtilityClass.test_strCode;
                  //String strAccessToken = 'https://philips.eval.janraincapture.com/access/getAccessToken?type_name=user&uuid=9e0b561e-7900-473b-8bbb-2c02eb5a7f34&client_id=xupebjwvdcb9deyyfqk9pqv2t3s5mz9v&client_secret=5w3p64595vc47yugzqs9ysx2sg5syt86';
                  String strAccessToken = 'z49929w9vtfbrspr';

                    Account accObj = new Account(); 
                    accObj.FirstName = B2C_UtilityClass.test_FirstName;
                    accObj.LastName =  B2C_UtilityClass.test_LastName;
                    accObj.PersonEmail= 'username@philips.com';
                    accObj.UUID__c= B2C_UtilityClass.test_UUID;
        
                    
                    insert accObj;
    
        // Set mock callout class
        Test.startTest();
        //AccessTokenWrapper accessTokenRes = new AccessTokenWrapper('test','testError','testStat','testCode');
        LightningLoginFormController.ForgotPasswordWrapper wrapperMethod = LightningLoginFormController.janrainConfirmPassword(passwordField,cnfpasswordField ,strLocale ,strLanguage,strCode,emailAddress);
        Test.stopTest();
        
    }
          
    
   
    /* 
                 Description: below method written to Increase the test coverage
                 Author: Rahul Sharma
                 US: US291211
          */
   
   @isTest static void test_handleJanrainLogin_NOSFUserElse(){
        List<B2C_JanRainSetting__c> custSettingList = [Select Id, B2C_PTP_Registration_IntUser__c FROM B2C_JanRainSetting__c Limit 1];
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){
            
            if(custSettingList != null && !custSettingList.isEmpty()){
                custSettingList[0].B2C_PTP_Registration_IntUser__c = u.Id;
                update custSettingList[0];
            }
            Account accObj= new account();
            accObj.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            accObj.FirstName = 'nidhi';
            accObj.LastName = 'dewangan';
            accObj.PersonEmail = 'partner.nidhi.dewangan@philips.com';
            accObj.UUID__c = '9a1dfc46-12dc-4261-a295-adc2df99e7al';
            insert accObj;  
            
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];        
                    
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResloginForEnlist1());
            String username = 'partner.nidhi.dewangan@philips.com';
            String strP4 = StrP;
            Boolean enlistOnly = true;
            String strLocale = B2C_UtilityClass.test_strLocale;
            Boolean reviewOnly = true;
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment(); 
            
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            
            Product_Test__c  ptestObj4= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment();
            ptestObj4.Product__c = listProducts[0].Id;
            ptestObj4.Locale__c = listProducts[0].LocaleId__c;
            insert ptestObj4;
             Test.startTest();           
                LightningLoginFormController.B2C_PTP_LoginWrapper wrapperMethod = 
                LightningLoginFormController.handleJanrainLogin(username, strP4, ptestObj.Id,ptestObj.Product_Test_Number__c, enlistOnly,strLocale,reviewOnly);      
            
            
            delete accObj;
            LightningLoginFormController.B2C_PTP_LoginWrapper wrapperMethod1 = 
                LightningLoginFormController.handleJanrainLogin(username, strP4, ptestObj.Id,ptestObj.Product_Test_Number__c, enlistOnly,strLocale,reviewOnly);
               LightningLoginFormController.LoginForEnlistWrapper EW = new LightningLoginFormController.LoginForEnlistWrapper(null,null,null,false,null,null,null);
               LightningLoginFormController.primaryAddress primaryAdd  = new LightningLoginFormController.primaryAddress(null,null,null,null,null,null,null);
               LightningLoginFormController.primaryAddress primaryAdd1  = new LightningLoginFormController.primaryAddress(null,null,null,null,null,null,null,null);
           Test.stopTest();
       }
   }  
   
   @isTest static void test_Login_NOSFUser_NOAccount(){
       List<B2C_JanRainSetting__c> custSettingList = [Select Id, B2C_PTP_Registration_IntUser__c FROM B2C_JanRainSetting__c Limit 1];
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){ 
            
            if(custSettingList != null && !custSettingList.isEmpty()){
                custSettingList[0].B2C_PTP_Registration_IntUser__c = u.Id;
                update custSettingList[0];
            }          
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResloginForEnlist1());
            String username = 'partner.nidhi.dewangan@philips.com';
            String strP5 = StrP;
            Boolean enlistOnly = true;
            String strLocale = B2C_UtilityClass.test_strLocale;
            Boolean reviewOnly = true;
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment();
            
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            
            Product_Test__c  ptestObj2= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment();
            ptestObj2.Product__c = listProducts[0].Id;
            ptestObj2.Locale__c = listProducts[0].LocaleId__c;
            
            insert ptestObj2;
             Test.startTest();           
                LightningLoginFormController.B2C_PTP_LoginWrapper wrapperMethod = 
                LightningLoginFormController.handleJanrainLogin(username, strP5, ptestObj.Id,ptestObj.Product_Test_Number__c, enlistOnly,strLocale,reviewOnly);  
             //  LightningLoginFormController.getForgotPasswordUrl(); 
                LightningLoginFormController.loginIntegrationUser(username ,strP5);   
            Test.stopTest();  
       }
   }    
   
   @isTest static void test_Login_Exception(){
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        System.runAs(u){           
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResloginForEnlist());
            String username = 'partner.nidhi.dewangan@philips.com';
            String strP6 = StrP;
            Boolean enlistOnly = true;
            String strLocale = B2C_UtilityClass.test_strLocale;
            Boolean reviewOnly = true;
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment(); 
            
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            
            Product_Test__c  ptestObj1= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment();
            ptestObj1.Product__c = listProducts[0].Id;
            ptestObj1.Locale__c = listProducts[0].LocaleId__c;
            
            insert ptestObj1;
             Test.startTest();           
                LightningLoginFormController.B2C_PTP_LoginWrapper wrapperMethod = 
                LightningLoginFormController.handleJanrainLogin(username, strP6, ptestObj.Id,ptestObj.Product_Test_Number__c, enlistOnly,strLocale,reviewOnly);      
            Test.stopTest();  
       }
   }    
   
   @isTest static void test_handleJanrainLogin_SFUser(){
        List<B2C_JanRainSetting__c> custSettingList = [Select Id, B2C_PTP_Registration_IntUser__c FROM B2C_JanRainSetting__c Limit 1];
        
        UserRole roleObj= B2C_UtilityClass.getUserRole();
        insert roleObj ;
        User userObj,userObj1;
        User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
        insert u;
        
        System.runAs(u){
            
            if(custSettingList != null && !custSettingList.isEmpty()){
                custSettingList[0].B2C_PTP_Registration_IntUser__c = u.Id;
                update custSettingList[0];
            }
            //insert a person account
            //Account accObj= B2C_UtilityClass.getAccountRecordforPTR();
            Account accObj= new account();
            accObj.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
            accObj.FirstName = 'nidhi';
            accObj.LastName = 'dewangan';
            accObj.PersonEmail = 'partner.nidhi.dewangan@philips.com';
            accObj.UUID__c = '9a1dfc46-12dc-4261-a295-adc2df99e7ae';
            insert accObj;  
            
            List<Account> listAccount = [SELECT Id, PersonContactId FROM Account WHERE Id =: accObj.Id];        
            
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = '9a1dfc46-12dc-4261-a295-adc2df99e7ae';
            insert userObj;      
        }
        System.runAs(userObj){            
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResloginForEnlist());
            String username = 'partner.nidhi.dewangan@philips.com';
            String strP7 = StrP;
            Boolean enlistOnly = true;
            String strLocale = B2C_UtilityClass.test_strLocale;
            Boolean reviewOnly = true;
            Product_Test__c  ptestObj= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment(); 
            
            Locale__c  localeObj = B2C_UtilityClass.createLocale(true);                
            List<Product2> listProducts = B2C_UtilityClass.createProductRecords(1,'http://images.philips.com/is/image/PhilipsConsumer/FC8617_01-IMS-global', 
                                                                                localeObj.Id,                                                          
                                                                                true);
            
            Product_Test__c  ptestObj5= B2C_UtilityClass.getProductTestRecordforSubmitEnlistment();
            ptestObj5.Product__c = listProducts[0].Id;
            ptestObj5.Locale__c = listProducts[0].LocaleId__c;
            insert ptestObj5;
             Test.startTest();           
                LightningLoginFormController.B2C_PTP_LoginWrapper wrapperMethod = 
               LightningLoginFormController.handleJanrainLogin(username, strP7, ptestObj.Id,ptestObj.Product_Test_Number__c,enlistOnly,strLocale,reviewOnly);      
            Test.stopTest();  
       }
   }   
   
@isTest static void test_updateSFUser(){
        initData();
        
        List<B2C_JanRainSetting__c> custSettingList = [Select Id, B2C_PTP_Registration_IntUser__c FROM B2C_JanRainSetting__c Limit 1]; 
        Account accObj = new Account(); 
                    accObj.LastName =  B2C_UtilityClass.test_LastName;
                    accObj.UUID__c= B2C_UtilityClass.test_UUID;
                    insert accObj;
       String strLocale = B2C_UtilityClass.test_strLocale; 
       String ownerID = custSettingList[0].B2C_PTP_Registration_IntUser__c; 
       String strResBodyCaptureUser = '{\n' +
        '  "capture_user" : {\n' +
        '     "familyName":"Vatnani",\n'+
        '     "givenName":"Puneet",\n'+
        '     "gender":"Male",\n'+
        '     "email":"partner.Puneet.Vatnani@philips.com",\n'+
        '     "uuid":"9a1dfc46-12dc-4261-a295-adc2df99e7ae",\n'+
        '     "receiveMarketingEmail":false,\n'+
        '     "primaryAddress":{\n' + 
        '         "city":"Delhi",\n' +
        '        "state":"New Delhi",\n' +
        '        "address1":"Green Park",\n' +
        '        "houseNumber":"32",\n' +
        '        "phone":"9876543210",\n' +
        '        "zip":"654323",\n' +
        '        "mobile":"98765444578",\n'+
        '        "country":"IN"\n' +
        '      },\n' +        
        '  },\n' +
        '  "sso_code" : "856155e793e4fbdf",\n' +
        '  "stat" : "ok",\n' +
        '  "access_token":"s2c9fdb9xsdk2vhq"\n' +
        '}';
        system.debug('***strResBodyCaptureUsr****' +strResBodyCaptureUser); 
        
         String strResBodyResults = '{\n' +
        '  "results" : [{\n' +
        '     "familyName":"Batra",\n'+
        '     "givenName":"Diksha  a",\n'+
        '     "email":"diksha19july@gmail.com",\n'+
        '     "gender":"Male",\n'+
        '     "uuid":"818c5902-1fba-4531-952b-62574e4f77ac",\n'+
        '     "receiveMarketingEmail":false,\n'+
        '     "primaryAddress":{\n' + 
        '        "city":"Delhi",\n' +
        '        "state":"New Delhi",\n' +
        '        "address1":"Green Park",\n' +
        '        "houseNumber":"32",\n' +
        '        "phone":"9876543210",\n' +
        '        "zip":"654323",\n' +
        '        "mobile":"98765444578",\n'+
        '        "country":"IN"\n' +
        '      }\n' +        
        '  }],\n' +
        '  "stat" : "ok"\n' +
        '}';
        system.debug('***strResBodyResults****' +strResBodyResults);
         B2C_PTP_UserProfileController.B2C_PTP_JanrainUserProfile results= (B2C_PTP_UserProfileController.B2C_PTP_JanrainUserProfile)JSON.deserialize(strResBodyResults,B2C_PTP_UserProfileController.B2C_PTP_JanrainUserProfile.class);
        Test.startTest();
          LightningLoginFormController.enrichAccount(null, results, accObj, strLocale,ownerID);  
        Test.stopTest();  
}
        
}