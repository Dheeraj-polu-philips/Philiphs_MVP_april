@isTest(seeAllData=false)

private class B2C_PTP_UserProfileControllerTest{
    
    @TestSetup
    static void initData(){ 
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
        
        insert janrainSettingObj;
    }
    static Locale__c  localeObj = B2C_UtilityClass.createLocale(true);
    
    @isTest static void test_fetchProfile_JanrainInfo1() {
        initData();
        String emailAddress = B2C_UtilityClass.test_UUID;
        
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        acList[0].ShippingStreet = '32,mystreet';
        upsert acList;
        String UUID = acList[0].UUID__c;
        String strfle=acList[0].FirstName.remove(' ')+acList[0].LastName.remove(' ')+acList[0].personemail.remove(' ');
        User userObj = B2C_UtilityClass.createUserRecord1(acList);
        system.debug('mydebug------'+userObj);
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
        B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation userProfileInfo = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(UUID,localeObj.Id,strfle);            
        Test.stopTest();
    }
    //Added by mukul 
    @isTest static void test_fetchProfile_JanrainInfo2() {
        initData();
        String emailAddress = B2C_UtilityClass.test_UUID;
        
        List<Account> acList= B2C_UtilityClass.getPerAccountRecordList();
        acList[0].ShippingStreet = '32,mystreet';
        upsert acList;
        String UUID = acList[0].UUID__c;
        String strfle=acList[0].FirstName.remove(' ')+acList[0].LastName.remove(' ')+acList[0].personemail.remove(' ');
        User userObj = B2C_UtilityClass.createUserRecord1(acList);
        system.debug('mydebug------'+userObj);
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
        B2C_PTP_UserProfileController.B2C_PTP_UserProfileInformation userProfileInfo = B2C_PTP_UserProfileController.fetchProfile_JanrainInfo(UUID,'ru_RU',strfle);            
        Test.stopTest();
    }
    
    @isTest static void test_update_JanrainInfo() {
        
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
        insert janrainSettingObj;
        //initData();
        
        String userProfileInfo1 = '{\n' +
            '  "accountId" : "001m000000ZpuOFAAZ",\n' +
            '  "firstName":"Diksha",\n' +
            '  "lastName":"testing",\n'+
            '  "salutation":"Female",\n'+
            '  "street":"Moonlight",\n'+
            '  "houseNumber":"444",\n'+
            '  "city":"galaxy",\n'+
            '  "zip":"456321",\n'+
            '  "country":"Bhutan",\n'+
            '  "state":"ABC",\n'+     
            //'  "countryList":{"picklable":"Bhutan","pickVal":"Bhutan"},\n'+
            '  "mobile":"145244545",\n'+
            '  "perGranted":true,\n'+
            '  "emailAddress":"diksha19july@gmail.com",\n'+
            '  "phoneCode":"12",\n'+
            '  "Ms":true,\n'+
            '  "Mr":false,\n'+
            //'  "listStateEnabled":"listStateEnabled":{"LastModifiedDate":"2017-01-19T11:22:35.000Z","IsDeleted":false,"IsStateEnabled__c":false,"CreatedById":"005m0000000iYUmAAM","CreatedDate":"2017-01-19T11:22:24.000Z","Id":"a3Um0000001MHyiEAG","CountryCode__c":"SG","LastModifiedById":"005m0000000iYUmAAM","SetupOwnerId":"00Dm00000001t5REAQ","Name":"SG","SystemModstamp":"2017-01-20T11:32:18.000Z"},\n'+
            '  "isBlacklisted":false \n' +
            '}';
        
        system.debug('mydebug4444------'+userProfileInfo1);
        String updateSectionString1 = 'PersonalDetailUpdate';
        String strLocale1 = 'en_US';
        String strMessage = 'null';
        String janrainLocale = 'en-US';
        String StateCode = 'IN';
        String CountryCode= 'US';
        //system.debug('mydebug------'+userObj);
        //system.runAs(userObj){
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainConfirmPwd());
        String userProfileInfo = B2C_PTP_UserProfileController.update_JanrainInfo(userProfileInfo1, CountryCode, StateCode, updateSectionString1, strLocale1,  false);            
        Test.stopTest();
    }
    @isTest static void test_update_JanrainInfo1() {
        
        
        initData();
     
        String userProfileInfo1 = '{\n' +
            '  "accountId" : "001m000000ZpuOFAAZ",\n' +
            '  "firstName":"Diksha",\n' +
            '  "lastName":"testing",\n'+
            '  "salutation":"Female",\n'+
            '  "street":"Moonlight",\n'+
            '  "houseNumber":"444",\n'+
            '  "city":"galaxy",\n'+
            '  "zip":"456321",\n'+
            '  "country":"Bhutan",\n'+
            '  "state":"ABC",\n'+     
            //'  "countryList":{"picklable":"Bhutan","pickVal":"Bhutan"},\n'+
            '  "mobile":"145244545",\n'+
            '  "perGranted":false,\n'+
            '  "emailAddress":"diksha19july@gmail.com",\n'+
            '  "phoneCode":"12",\n'+
            '  "Ms":true,\n'+
            '  "Mr":false,\n'+
            '  "isBlacklisted":false \n' +
            '}';
        
        system.debug('mydebug4444------'+userProfileInfo1);
        String updateSectionString1 = 'CommunicationSettingUpdate';
        String strLocale1 = 'en_US';
        String strMessage = 'null';
        String janrainLocale = 'en-US';
        String StateCode = 'IN';
        String CountryCode= 'US';
        //system.debug('mydebug------'+userObj);
        //system.runAs(userObj){
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainConfirmPwd());
        String userProfileInfo = B2C_PTP_UserProfileController.update_JanrainInfo(userProfileInfo1, CountryCode, StateCode, updateSectionString1, strLocale1,  false);             
        Test.stopTest();
    }
    @isTest static void test_update_JanrainInfo2() {
        
        
        initData();
        String userProfileInfo1 = '{\n' +
            '  "accountId" : "001m000000ZpuOFAAZ",\n' +
            '  "firstName":"Diksha",\n' +
            '  "lastName":"testing",\n'+
            '  "salutation":"Female",\n'+
            '  "street":"Moonlight",\n'+
            '  "houseNumber":"444",\n'+
            '  "city":"galaxy",\n'+
            '  "zip":"456321",\n'+
            '  "country":"Bhutan",\n'+
            '  "state":"ABC",\n'+     
            //'  "countryList":{"picklable":"Bhutan","pickVal":"Bhutan"},\n'+
            '  "mobile":"145244545",\n'+
            '  "perGranted":true,\n'+
            '  "emailAddress":"diksha19july@gmail.com",\n'+
            '  "phoneCode":"12",\n'+
            '  "Ms":true,\n'+
            '  "Mr":false,\n'+
            '  "cnfEmail":"diksha19july@gmail.com",\n'+
            '  "newEmail":"diksha19july@gmail.com",\n'+
            '  "isBlacklisted":false \n' +
            '}';
        
        system.debug('mydebug4444------'+userProfileInfo1);
        String updateSectionString1 = 'EmailUpdate';
        String strLocale1 = 'en_US';
        String strMessage = 'null';
        String janrainLocale = 'en-US';
        String StateCode = 'IN';
        String CountryCode= 'US';
   
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainConfirmPwd());
        // Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainForgotPassword());
        String userProfileInfo = B2C_PTP_UserProfileController.update_JanrainInfo(userProfileInfo1, CountryCode, StateCode, updateSectionString1, strLocale1,  false);             
        Test.stopTest();
    }
    @isTest static void test_update_JanrainInfo3() {
        
        
        initData();
        String userProfileInfo1 = '{\n' +
            '  "accountId" : "001m000000ZpuOFAAZ",\n' +
            '  "firstName":"Diksha",\n' +
            '  "lastName":"testing",\n'+
            '  "salutation":"Female",\n'+
            '  "street":"Moonlight",\n'+
            '  "houseNumber":"444",\n'+
            '  "city":"galaxy",\n'+
            '  "zip":"456321",\n'+
            '  "country":"Bhutan",\n'+
            '  "state":"ABC",\n'+     
            //'  "countryList":{"picklable":"Bhutan","pickVal":"Bhutan"},\n'+
            '  "mobile":"145244545",\n'+
            '  "perGranted":true,\n'+
            '  "emailAddress":"diksha19july@gmail.com",\n'+
            '  "phoneCode":"12",\n'+
            '  "Ms":true,\n'+
            '  "Mr":false,\n'+
            //'  "listStateEnabled":"listStateEnabled":{"LastModifiedDate":"2017-01-19T11:22:35.000Z","IsDeleted":false,"IsStateEnabled__c":false,"CreatedById":"005m0000000iYUmAAM","CreatedDate":"2017-01-19T11:22:24.000Z","Id":"a3Um0000001MHyiEAG","CountryCode__c":"SG","LastModifiedById":"005m0000000iYUmAAM","SetupOwnerId":"00Dm00000001t5REAQ","Name":"SG","SystemModstamp":"2017-01-20T11:32:18.000Z"},\n'+
            '  "isBlacklisted":false \n' +
            '}';
        
        system.debug('mydebug4444------'+userProfileInfo1);
        String updateSectionString1 = 'AddressDetailUpdate';
        String strLocale1 = 'en_US';
        String strMessage = 'null';
        String janrainLocale = 'en-US';
        String StateCode = 'IN';
        String CountryCode= 'US';
        //system.debug('mydebug------'+userObj);
        //system.runAs(userObj){
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainConfirmPwd());
        String userProfileInfo = B2C_PTP_UserProfileController.update_JanrainInfo(userProfileInfo1, CountryCode, StateCode, updateSectionString1, strLocale1,  false);             
        Test.stopTest();
    }
    @isTest static void test_update_JanrainInfo4() {
        
        
        initData();
        String userProfileInfo1 = '{\n' +
            '  "accountId" : "001m000000ZpuOFAAZ",\n' +
            '  "firstName":"Diksha",\n' +
            '  "lastName":"testing",\n'+
            '  "salutation":"Female",\n'+
            '  "street":"Moonlight",\n'+
            '  "houseNumber":"444",\n'+
            '  "city":"galaxy",\n'+
            '  "zip":"456321",\n'+
            '  "country":"Bhutan",\n'+
            '  "state":"ABC",\n'+     
            //'  "countryList":{"picklable":"Bhutan","pickVal":"Bhutan"},\n'+
            '  "mobile":"145244545",\n'+
            '  "perGranted":true,\n'+
            '  "emailAddress":"diksha19july@gmail.com",\n'+
            '  "phoneCode":"12",\n'+
            '  "Ms":true,\n'+
            '  "Mr":false,\n'+
            '  "isBlacklisted":false \n' +
            '}';
        
        system.debug('mydebug4444------'+userProfileInfo1);
        String updateSectionString1 = 'contactUpdate';
        String strLocale1 = 'en_US';
        String strMessage = 'null';
        String janrainLocale = 'en-US';
        String StateCode = 'IN';
        String CountryCode= 'US';
        //system.debug('mydebug------'+userObj);
        //system.runAs(userObj){
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainConfirmPwd());
        String userProfileInfo = B2C_PTP_UserProfileController.update_JanrainInfo(userProfileInfo1, CountryCode, StateCode, updateSectionString1, strLocale1,  false);             
        Test.stopTest();
    }
    @isTest static void test_update_JanrainInfo5() {
        
        
        initData();
        String userProfileInfo1 = '{\n' +
            '  "accountId" : "001m000000ZpuOFAAZ",\n' +
            '  "firstName":"Diksha",\n' +
            '  "lastName":"testing",\n'+
            '  "salutation":"Female",\n'+
            '  "street":"Moonlight",\n'+
            '  "houseNumber":"444",\n'+
            '  "city":"galaxy",\n'+
            '  "zip":"456321",\n'+
            '  "country":"Bhutan",\n'+
            '  "state":"ABC",\n'+     
            //'  "countryList":{"picklable":"Bhutan","pickVal":"Bhutan"},\n'+
            '  "mobile":"145244545",\n'+
            '  "perGranted":true,\n'+
            '  "emailAddress":"diksha19july@gmail.com",\n'+
            '  "phoneCode":"12",\n'+
            '  "Ms":true,\n'+
            '  "Mr":false,\n'+
            ' "currentPwd":"Philips@12",\n'+
            ' "newPwd":"Philips@12",\n'+
            //'  "listStateEnabled":"listStateEnabled":{"LastModifiedDate":"2017-01-19T11:22:35.000Z","IsDeleted":false,"IsStateEnabled__c":false,"CreatedById":"005m0000000iYUmAAM","CreatedDate":"2017-01-19T11:22:24.000Z","Id":"a3Um0000001MHyiEAG","CountryCode__c":"SG","LastModifiedById":"005m0000000iYUmAAM","SetupOwnerId":"00Dm00000001t5REAQ","Name":"SG","SystemModstamp":"2017-01-20T11:32:18.000Z"},\n'+
            '  "isBlacklisted":false \n' +
            '}';
        
        system.debug('mydebug4444------'+userProfileInfo1);
        String updateSectionString1 = 'PasswordUpdate';
        String strLocale1 = 'en_US';
        String strMessage = 'null';
        String janrainLocale = 'en-US';
        String StateCode = 'IN';
        String CountryCode= 'US';
        //system.debug('mydebug------'+userObj);
        //system.runAs(userObj){
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainConfirmPwd());
        String userProfileInfo = B2C_PTP_UserProfileController.update_JanrainInfo(userProfileInfo1, CountryCode, StateCode, updateSectionString1, strLocale1,  false);             
        Test.stopTest();
    }
    @isTest static void test_update_JanrainInfo6() {
        
        
        initData();
        String userProfileInfo1 = '{\n' +
            '  "accountId" : "001m000000ZpuOFAAZ",\n' +
            '  "firstName":"Diksha",\n' +
            '  "lastName":"testing",\n'+
            '  "salutation":"Male",\n'+
            '  "street":"Moonlight",\n'+
            '  "houseNumber":"444",\n'+
            '  "city":"galaxy",\n'+
            '  "zip":"456321",\n'+
            '  "country":"Bhutan",\n'+
            '  "state":"ABC",\n'+     
            //'  "countryList":{"picklable":"Bhutan","pickVal":"Bhutan"},\n'+
            '  "mobile":"145244545",\n'+
            '  "perGranted":false,\n'+
            '  "emailAddress":"diksha19july@gmail.com",\n'+
            '  "phoneCode":"12",\n'+
            '  "Ms":false,\n'+
            '  "Mr":true,\n'+
            //'  "listStateEnabled":"listStateEnabled":{"LastModifiedDate":"2017-01-19T11:22:35.000Z","IsDeleted":false,"IsStateEnabled__c":false,"CreatedById":"005m0000000iYUmAAM","CreatedDate":"2017-01-19T11:22:24.000Z","Id":"a3Um0000001MHyiEAG","CountryCode__c":"SG","LastModifiedById":"005m0000000iYUmAAM","SetupOwnerId":"00Dm00000001t5REAQ","Name":"SG","SystemModstamp":"2017-01-20T11:32:18.000Z"},\n'+
            '  "isBlacklisted":false \n' +
            '}';
        
        system.debug('mydebug4444------'+userProfileInfo1);
        String updateSectionString1 = 'PasswordUpdate';
        String strLocale1 = 'en_US';
        String strMessage = 'null';
        String janrainLocale = 'en-US';
        String StateCode = 'IN';
        String CountryCode= 'US';
        //system.debug('mydebug------'+userObj);
        //system.runAs(userObj){
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainConfirmPwd());
        String userProfileInfo = B2C_PTP_UserProfileController.update_JanrainInfo(userProfileInfo1, CountryCode, StateCode, updateSectionString1, strLocale1,  false);             
        Test.stopTest();
    }
    
    @isTest static void test_update_JanrainInfo7() {
        
        
        initData();
        String userProfileInfo1 = '{\n' +
            '  "accountId" : "001m000000ZpuOFAAZ",\n' +
            '  "firstName":"Diksha",\n' +
            '  "lastName":"testing",\n'+
            '  "salutation":"Male",\n'+
            '  "street":"Moonlight",\n'+
            '  "houseNumber":"444",\n'+
            '  "city":"galaxy",\n'+
            '  "zip":"456321",\n'+
            '  "country":"Bhutan",\n'+
            '  "state":"ABC",\n'+     
            //'  "countryList":{"picklable":"Bhutan","pickVal":"Bhutan"},\n'+
            '  "mobile":"145244545",\n'+
            '  "perGranted":false,\n'+
            '  "emailAddress":"diksha19july@gmail.com",\n'+
            '  "phoneCode":"12",\n'+
            '  "Ms":false,\n'+
            '  "Mr":true,\n'+
            //'  "listStateEnabled":"listStateEnabled":{"LastModifiedDate":"2017-01-19T11:22:35.000Z","IsDeleted":false,"IsStateEnabled__c":false,"CreatedById":"005m0000000iYUmAAM","CreatedDate":"2017-01-19T11:22:24.000Z","Id":"a3Um0000001MHyiEAG","CountryCode__c":"SG","LastModifiedById":"005m0000000iYUmAAM","SetupOwnerId":"00Dm00000001t5REAQ","Name":"SG","SystemModstamp":"2017-01-20T11:32:18.000Z"},\n'+
            '  "isBlacklisted":false \n' +
            '}';
        
        system.debug('mydebug4444------'+userProfileInfo1);
        
        String strLocale1 = 'en_US';
        //system.debug('mydebug------'+userObj);
        //system.runAs(userObj){
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainConfirmPwd());
        Boolean completed = B2C_PTP_UserProfileController.update_JanrainInfoMethod(userProfileInfo1,strLocale1); //changed method name due to fix Overload of AuraEnabled method as a part of Apexclass Version Update
            
        Test.stopTest();
    }
    
    //method modified to cover updateSFUser mehtod and running as system user
   @isTest static void test_updateSFUser() {
        
      
        
        String updateSectionString1 = 'PasswordUpdate';
        String strBody = '{\n' +
            '   "Email" : "diksha19july@gmail.com" \n' +
            '}';
        
        
        Account accObj;  
        accObj= B2C_UtilityClass.getAccountRecordforPTR();
        insert accObj;
       // UserRole roleObj= B2C_UtilityClass.getUserRole();
       // insert roleObj ;
        User userObj;
        

        //User u= B2C_UtilityClass.getUserRecordSystemAdmin(roleObj);
      //  System.runAs(u){
            //insert a person account
            //accObj= B2C_UtilityClass.getAccountRecordforPTR();
            //insert accObj;
            List<Account> listAccount = [SELECT Id, PersonContactId,FLE_Key__c FROM Account WHERE Id =: accObj.Id];
            //insert a community user
            userObj= B2C_UtilityClass.getCommunityUserRecord();
            userObj.ContactId = listAccount[0].PersonContactId ;
            userObj.FederationIdentifier = 'Test-123';
            
            //insert userObj;
       // }
        System.runAs(userObj){
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockJanRainUserDetails());
            B2C_PTP_UserProfileController.updateSFUser(strBody, accObj.Id); 
            Test.stopTest();
        }
    }
    //Method return to cover the methods and to increase coverage
    @isTest static void test_stateCountry() {
        
        String strLocale = 'en_US'; 
        
        Test.startTest();
        B2C_PTP_UserProfileController.fetchCountryStateDependency();
        B2C_PTP_UserProfileController.getPrivacyNoticeLink(strLocale);
        B2C_PTP_UserProfileController.update_ProfileInfoInJanrain();
        
        Test.stopTest();
        
    }
    
  
 @isTest
static void test_getUserCountry_covered_correctly() {

    Account acc = new Account(
        Name = 'Test Account',
        ShippingCountryCode = 'IN',
        ShippingStateCode = 'KA'
    );
    insert acc;

    Contact con = new Contact(
        LastName = 'Test Contact',
        AccountId = acc.Id
    );
    insert con;

    User communityUser = B2C_UtilityClass.getCommunityUserRecord();
    communityUser.ContactId = con.Id;
    insert communityUser;

    User usr = [
        SELECT Id
        FROM User
        WHERE Id = :communityUser.Id
    ];

    System.runAs(usr) {
        Test.startTest();

        Account result =
            B2C_PTP_UserProfileController.getUserCountry();

        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('IN', result.ShippingCountryCode);
        System.assertEquals('KA', result.ShippingStateCode);
    }
}
@isTest
static void test_results_constructor_covered() {

    User usr = [
        SELECT Id
        FROM User
        WHERE Id = :UserInfo.getUserId()
    ];

    System.runAs(usr) {
        Test.startTest();

        B2C_PTP_UserProfileController.primaryAddress addr =
            new B2C_PTP_UserProfileController.primaryAddress();
        addr.address1 = 'Test Street';
        addr.city = 'Test City';
        addr.country = 'TC';
        addr.zip = '000000';

        LightningLoginFormController.consumerInterests[] interests =
            new LightningLoginFormController.consumerInterests[]{};

        B2C_PTP_UserProfileController.results res =
            new B2C_PTP_UserProfileController.results(
                'TestFamily',
                'TestGiven',
                'testuser@test.com',
                addr,
                true,
                'Other',
                interests
            );

        Test.stopTest();

        System.assertEquals('TestFamily', res.familyName);
        System.assertEquals('TestGiven', res.givenName);
        System.assertEquals(true, res.receiveMarketingEmail);
    }
}


    
}