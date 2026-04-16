@isTest(seeAllData=false)
private class B2C_PTP_JanRainRegistrationTest {
    @isTest static void test_getParameters_StausOK() {
    //HttpResponse res 
    Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainRegistration());
    
    String salutationVal = B2C_UtilityClass.test_salutationVal;
    String passwordField = B2C_UtilityClass.test_pField;
    String cnfpasswordField = B2C_UtilityClass.test_cnfpField;
    String selectedProductTypes = B2C_UtilityClass.test_selectedProductTypes;
    String strLocale = B2C_UtilityClass.test_strLocale;
    String strLanguage = B2C_UtilityClass.test_strLanguage;
    String permGranted = B2C_UtilityClass.test_permGranted;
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
    janrainSettingObj.B2C_PTP_Registration_IntUser__c = userObj.Id;
            
    insert janrainSettingObj;
    
       // Set mock callout class
        Test.startTest();

        String returnStatus = B2C_PTP_JanRainRegistration.getParameters(accObj ,salutationVal,passwordField,cnfpasswordField,selectedProductTypes,
                              strLocale,strLanguage, permGranted);
        Test.stopTest();
        system.debug('****returnStatus in test:'+returnStatus);
        system.assertEquals(returnStatus,System.Label.B2C_PTP_RegistrationSuccessful);
        
        List<Account> peronAccountList = [SELECT id,firstName,Lastname, recordtype.name, PersonEmail, BillingCountryCode, Permission_Granted__c,
                                            Salutation,Type_of_products__c FROM Account];
        /*system.assert(peronAccountList != null);
        system.assert(peronAccountList.size() == 1);
        system.assertEquals(peronAccountList[0].FirstName, B2C_UtilityClass.test_FirstName);
        system.assertEquals(peronAccountList[0].LastName, B2C_UtilityClass.test_LastName);
        system.assertEquals(peronAccountList[0].PersonEmail, B2C_UtilityClass.test_PersonEmail);
        system.assertEquals(peronAccountList[0].recordtype.name, B2C_UtilityClass.test_PersonAccountRT);
        system.assertEquals(peronAccountList[0].BillingCountryCode, B2C_UtilityClass.test_BillingCountryCode);
        system.assertEquals(peronAccountList[0].Permission_Granted__c, B2C_UtilityClass.test_permGranted);
        //system.assertEquals(peronAccountList[0].Salutation, B2C_UtilityClass.test_salutationVal);
        system.assertEquals(peronAccountList[0].Type_of_products__c, B2C_UtilityClass.test_selectedProductTypes);*/
        
    }
    
    @isTest static void test_getParameters_Exception() {
    //HttpResponse res 
    Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainRegistration());
    
    String salutationVal = B2C_UtilityClass.test_salutationVal;
    String passwordField = B2C_UtilityClass.test_pField; 
    String cnfpasswordField = B2C_UtilityClass.test_cnfpField;
    String selectedProductTypes = B2C_UtilityClass.test_selectedProductTypes;
    String strLocale = B2C_UtilityClass.test_strLocale;
    String strLanguage = B2C_UtilityClass.test_strLanguage;
    String permGranted = B2C_UtilityClass.test_permGranted;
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
    janrainSettingObj.B2C_PTP_Registration_IntUser__c = userObj.Id;
    insert janrainSettingObj;
       // Set mock callout class
        Test.startTest();

        String returnStatus = B2C_PTP_JanRainRegistration.getParameters(accObj ,salutationVal,passwordField,cnfpasswordField,selectedProductTypes,
                              strLocale,strLanguage , permGranted);
        
        
        system.assertEquals(returnStatus,System.Label.B2C_PTP_RegistrationSuccessful);
        
        List<Account> peronAccountList = [SELECT id,firstName,Lastname, recordtype.name, PersonEmail, BillingCountryCode, Permission_Granted__c,
                                            Salutation,Type_of_products__c FROM Account];
        /*system.assert(peronAccountList != null);
        system.assert(peronAccountList.size() == 1);
        system.assertEquals(peronAccountList[0].FirstName, B2C_UtilityClass.test_FirstName);
        system.assertEquals(peronAccountList[0].LastName, B2C_UtilityClass.test_LastName);
        system.assertEquals(peronAccountList[0].PersonEmail, B2C_UtilityClass.test_PersonEmail);
        system.assertEquals(peronAccountList[0].recordtype.name, B2C_UtilityClass.test_PersonAccountRT);
        system.assertEquals(peronAccountList[0].BillingCountryCode, B2C_UtilityClass.test_BillingCountryCode);
        system.assertEquals(peronAccountList[0].Permission_Granted__c, B2C_UtilityClass.test_permGranted);
       // system.assertEquals(peronAccountList[0].Salutation, B2C_UtilityClass.test_salutationVal);
        system.assertEquals(peronAccountList[0].Type_of_products__c, B2C_UtilityClass.test_selectedProductTypes);*/
        
        String returnStatus1 = B2C_PTP_JanRainRegistration.getParameters(accObj ,salutationVal,passwordField,cnfpasswordField,selectedProductTypes,
                              strLocale,strLanguage , permGranted);
        Test.stopTest();
        system.debug('****returnStatus1 in test:'+returnStatus1);
        //system.assertNotEquals(returnStatus1,System.Label.B2C_PTP_RegistrationSuccessful);
        
    }
    
    @isTest static void test_getParameters_LocaleNull() {
    //HttpResponse res 
    Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpResJanRainRegistration());
    
    String salutationVal = B2C_UtilityClass.test_salutationVal;
    String passwordField = B2C_UtilityClass.test_pField; 
    String cnfpasswordField = B2C_UtilityClass.test_cnfpField;
    String selectedProductTypes = B2C_UtilityClass.test_selectedProductTypes;
    String strLocale = null;
    String strLanguage = B2C_UtilityClass.test_strLanguage;
    String permGranted = B2C_UtilityClass.test_permGranted;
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
    janrainSettingObj.B2C_PTP_Registration_IntUser__c = userObj.Id;
    insert janrainSettingObj;
       // Set mock callout class
        Test.startTest();
        B2C_PTP_ResponseWrapper resWrapObj = new B2C_PTP_ResponseWrapper('test','testError','testStat','testCode');
        String returnStatus = B2C_PTP_JanRainRegistration.getParameters(accObj ,salutationVal,passwordField,cnfpasswordField,selectedProductTypes,
                              strLocale,strLanguage , permGranted);
        Test.stopTest();
        system.debug('****returnStatus in test:'+returnStatus);
        system.assertEquals(returnStatus,System.Label.B2C_PTP_RegistrationSuccessful);
        
        List<Account> peronAccountList = [SELECT id,firstName,Lastname, recordtype.name, PersonEmail, BillingCountryCode, Permission_Granted__c,
                                            Salutation,Type_of_products__c FROM Account];
       /* system.assert(peronAccountList != null);
        system.assert(peronAccountList.size() == 1);
        system.assertEquals(peronAccountList[0].FirstName, B2C_UtilityClass.test_FirstName);
        system.assertEquals(peronAccountList[0].LastName, B2C_UtilityClass.test_LastName);
        system.assertEquals(peronAccountList[0].PersonEmail, B2C_UtilityClass.test_PersonEmail);
        system.assertEquals(peronAccountList[0].recordtype.name, B2C_UtilityClass.test_PersonAccountRT);
        system.assertEquals(peronAccountList[0].BillingCountryCode, B2C_UtilityClass.test_BillingCountryCode);
        system.assertEquals(peronAccountList[0].Permission_Granted__c, B2C_UtilityClass.test_permGranted);
       // system.assertEquals(peronAccountList[0].Salutation, B2C_UtilityClass.test_salutationVal);
        system.assertEquals(peronAccountList[0].Type_of_products__c, B2C_UtilityClass.test_selectedProductTypes);*/
        
    }
    
     @isTest static void test_getPrivacyNoticeLink() {
        Test.startTest();
            Locale__c  localeList = B2C_PTP_JanRainRegistration.getPrivacyNoticeLink('en_US');
        Test.stopTest();  
        System.assert(localeList != null);
    }
    
     @isTest static void test_processWidgetResponse1() {
      String strResBodyResults = '{\n' +
        '  "userData" : {\n' +
        '     "familyName":"Batra",\n'+
        '     "givenName":"Diksha  a",\n'+
        '     "email":"diksha19july2222@gmail.com",\n'+
        '     "gender":"Female",\n'+
        '     "uuid":"1c4d6af7-4438-42d6-8367-dfce2096f709",\n'+
        '     "receiveMarketingEmail":true,\n'+
        '     "status":"success",\n'+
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
        '  },\n' +
        '  "status" : "success"\n' +
        '}';
        system.debug('---> strResBodyResults'+strResBodyResults);
        
         B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
    janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
    janrainSettingObj.B2C_PTP_DirectAccessClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
    janrainSettingObj.B2C_PTP_DirectAccessClientSecret__c = B2C_UtilityClass.test_JanRainSettingClientId;
    janrainSettingObj.B2C_PTP_RegistrationUpdateEntity__c = B2C_UtilityClass.test_JanRainSettingEndPoint;            
    insert janrainSettingObj;
    String selectedProductTypes = B2C_UtilityClass.test_selectedProductTypes;
         Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpWidgetResponse());
         B2C_PTP_JanRainRegistration.B2C_PTP_RegistrationWidgetResponse results= (B2C_PTP_JanRainRegistration.B2C_PTP_RegistrationWidgetResponse)JSON.deserialize(strResBodyResults,B2C_PTP_JanRainRegistration.B2C_PTP_RegistrationWidgetResponse.class);

        Test.startTest();
            String returnStatus = B2C_PTP_JanRainRegistration.processWidgetResponse(strResBodyResults,'en-US',selectedProductTypes,false);
            system.debug('---> returnStatus debug'+returnStatus);
        Test.stopTest();  
    }
    
    @isTest static void test_processWidgetResponse2() {
      String strResBodyResults = '{\n' +
        '  "userData" : {\n' +
        '     "familyName":"Batra",\n'+
        '     "givenName":"Diksha  a",\n'+
        '     "email":"diksha19july@gmail.com",\n'+
        '     "gender":"Female",\n'+
        '     "uuid":"1c4d6af7-4438-42d6-8367-dfce2096f709",\n'+
        '     "receiveMarketingEmail":false,\n'+
        '     "status":"success",\n'+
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
        '  },\n' +
        '  "status" : "success"\n' +
        '}';
        system.debug('---> strResBodyResults'+strResBodyResults);
          Profile prof = [SELECT Id FROM Profile WHERE Name = 'Integration Agent'];
    User userObj = B2C_UtilityClass.integrationUserRecord(prof);
    insert userObj;
      Account accObj = new Account(); 
    accObj.FirstName = B2C_UtilityClass.test_FirstName;
    accObj.LastName =  B2C_UtilityClass.test_LastName;
    accObj.PersonEmail= 'diksha19july@gmail.com';
    accObj.UUID__c= '1c4d6af7-4438-42d6-8367-dfce2096f709';
    insert accObj;
         B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
    janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
    janrainSettingObj.B2C_PTP_DirectAccessClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
    janrainSettingObj.B2C_PTP_DirectAccessClientSecret__c = B2C_UtilityClass.test_JanRainSettingClientId;
    janrainSettingObj.B2C_PTP_RegistrationUpdateEntity__c = B2C_UtilityClass.test_JanRainSettingEndPoint;  
    janrainSettingObj.B2C_PTP_Registration_IntUser__c = userObj.Id;            
    insert janrainSettingObj;
    String selectedProductTypes = B2C_UtilityClass.test_selectedProductTypes;
         Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpWidgetResponse());
         B2C_PTP_JanRainRegistration.B2C_PTP_RegistrationWidgetResponse results= (B2C_PTP_JanRainRegistration.B2C_PTP_RegistrationWidgetResponse)JSON.deserialize(strResBodyResults,B2C_PTP_JanRainRegistration.B2C_PTP_RegistrationWidgetResponse.class);

        Test.startTest();
            String returnStatus = B2C_PTP_JanRainRegistration.processWidgetResponse(strResBodyResults,'en-US',selectedProductTypes,false);
            system.debug('---> returnStatus debug'+returnStatus);
        Test.stopTest();  
    }
    @isTest static void test_getValidAccountForLogin2(){
     /*  List<Account> acc=  B2C_UtilityClass.getPerAccountRecordList();
        String strUUID = acc[0].UUID__c;
        String strFLEKey = acc[0].FirstName+acc[0].LastName+acc[0].PersonEmail;
        String strUserName = 'DummyUser';
        String strLastName= acc[0].LastName;
        String strEmailId= acc[0].PersonEmail;
        String StrPersonMobilePhone = acc[0].Phone; 
        String strOtherPhone = acc[0].PersonOtherPhone;*/
  
       List<Account> accList=  new List<Account>();
       Account acc1 = new Account();
       Account acc2 = new Account();  
         
        acc1.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        acc1.UUID__c='Test1-123';
        acc1.FirstName='new';
        acc1.LastName = 'test';
        acc1.PersonEmail ='abc1@gmail.com';
        acc2.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId(); 
        acc2.UUID__c='Test1-123';
        acc2.FirstName='new';
        acc2.LastName = 'test';
        acc2.PersonEmail ='abc1@gmail.com';
      
         accList.add(acc1);
         accList.add(acc2);
         
         
         insert accList;
         
         String strFLEKey = accList[0].FirstName+accList[0].LastName+accList[0].PersonEmail;
         String strUUID = accList[0].UUID__c;
         String strEmailId= accList[0].PersonEmail;
         String strUserName =accList[0].FirstName;
         String strLastName= accList[0].LastName;
        
        
    Account TestAcc = B2C_PTP_JanRainRegistration.getValidAccountForLogin(strUUID, strFLEKey, strUserName, strLastName, strEmailId, null, null);

    } 
    @isTest static void test_getValidAccountForLogin(){
     /*  List<Account> acc=  B2C_UtilityClass.getPerAccountRecordList();
        String strUUID = acc[0].UUID__c;
        String strFLEKey = acc[0].FirstName+acc[0].LastName+acc[0].PersonEmail;
        String strUserName = 'DummyUser';
        String strLastName= acc[0].LastName;
        String strEmailId= acc[0].PersonEmail;
        String StrPersonMobilePhone = acc[0].Phone; 
        String strOtherPhone = acc[0].PersonOtherPhone;*/
  
       List<Account> accList=  new List<Account>();
       Account acc1 = new Account();
       Account acc2 = new Account();  
         
        acc1.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        acc1.UUID__c='Test-123';
        acc1.FirstName='new';
        acc1.LastName = 'test';
        acc1.PersonEmail ='abc@gmail.com';
        acc2.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId(); 
        acc2.UUID__c='Test-123';
        acc2.FirstName='new';
        acc2.LastName = 'test';
        acc2.PersonEmail ='abc@gmail.com';
      
         accList.add(acc1);
         accList.add(acc2);
         
         
         insert accList;
         
         String strFLEKey = accList[0].FirstName+accList[0].LastName+accList[0].PersonEmail;
         String strUUID = accList[0].UUID__c;
         String strEmailId= accList[0].PersonEmail;
         String strUserName =accList[0].FirstName;
         String strLastName= accList[0].LastName;
        
        
        Account TestAcc = B2C_PTP_JanRainRegistration.getValidAccountForLogin(strUUID, strFLEKey, strUserName, strLastName, strEmailId, null, null);

    }
    
     @isTest static void test_getValidAccountForLogin1(){
     /*  List<Account> acc=  B2C_UtilityClass.getPerAccountRecordList();
        String strUUID = acc[0].UUID__c;
        String strFLEKey = acc[0].FirstName+acc[0].LastName+acc[0].PersonEmail;
        String strUserName = 'DummyUser';
        String strLastName= acc[0].LastName;
        String strEmailId= acc[0].PersonEmail;
        String StrPersonMobilePhone = acc[0].Phone; 
        String strOtherPhone = acc[0].PersonOtherPhone;*/
  
       List<Account> accList=  new List<Account>();
       Account acc1 = new Account();
       Account acc2 = new Account();  
         
        acc1.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        acc1.UUID__c='Test-123';
     	acc1.FLE_Key__c = 'test10';
        acc1.FirstName='new1';
        acc1.LastName = 'test';
        acc1.PersonEmail ='abc@gmail.com';
        acc2.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId(); 
        acc2.UUID__c='Test-123';
    	acc2.FLE_Key__c = 'test10';
        acc2.FirstName='new';
        acc2.LastName = 'test';
        acc2.PersonEmail ='abc@gmail.com';
      
         accList.add(acc1);
         accList.add(acc2);
         
         
         insert accList;
         
         String strFLEKey = accList[0].FirstName+accList[0].LastName+'3'+accList[0].PersonEmail;
         String strUUID = accList[0].UUID__c;
         String strEmailId= accList[0].PersonEmail;
         String strUserName =accList[0].FirstName;
         String strLastName= accList[0].LastName+'3';
        
        
        Account TestAcc = B2C_PTP_JanRainRegistration.getValidAccountForLogin(strUUID, strFLEKey, strUserName, strLastName, strEmailId, null, null);

    }
    
      @isTest static void test_getValidAccountUDI(){
       List<Account> acc=  B2C_UtilityClass.getPerAccountRecordList();
        String strUUID = acc[0].UUID__c;
        String strFLEKey = acc[0].FLE_Key__c;
        String strUserName = 'DummyUser';
        String strLastName= acc[0].LastName;
        String strEmailId= acc[0].PersonEmail;
        String StrPersonMobilePhone = acc[0].Phone; 
        String strOtherPhone = acc[0].PersonOtherPhone;
        
        Account TestAcc = B2C_PTP_JanRainRegistration.getValidAccountUDI(strUUID, strFLEKey, strEmailId);
        

    }
    
    @isTest static void test_getValidAccountUDI1(){
        User userObj;
        List<Account> listAccount; 
        Account accObj; 
        accObj= B2C_UtilityClass.getAccountRecordforPTR();
        insert accObj;
        listAccount = [SELECT Id,UUID__c,FirstName,LastName,Phone,PersonOtherPhone, PersonContactId,FLE_Key__c,PersonEmail  FROM Account WHERE Id =: accObj.Id];
        
        userObj= B2C_UtilityClass.getCommunityUserRecord();
        userObj.ContactId = listAccount[0].PersonContactId ;
        userObj.FederationIdentifier = 'Test-123';
        insert userObj;
        
        String strUUID = listAccount[0].UUID__c;
        String strFLEKey = listAccount[0].FirstName+listAccount[0].LastName+listAccount[0].PersonEmail;
        String strUserName = 'DummyUser';
        String strLastName= listAccount[0].LastName;
        String strEmailId= listAccount[0].PersonEmail;
        String StrPersonMobilePhone = listAccount[0].Phone; 
        String strOtherPhone = listAccount[0].PersonOtherPhone;
        
        Account TestAcc = B2C_PTP_JanRainRegistration.getValidAccountUDI(strUUID, strFLEKey, strEmailId);
            System.runas(userObj) {
            Test.startTest();
            Account TestAcc1 = B2C_PTP_JanRainRegistration.getValidAccountForLoginwithCommunityUser();
            Test.stopTest();   
        }

    }
    
     @isTest static void test_getValidAccountUDI2(){
       List<Account> accList=  new List<Account>();
       Account acc1 = new Account();
       Account acc2 = new Account();  
         
        acc1.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        acc1.UUID__c='Test-123';
        acc1.FirstName='new';
        acc1.LastName = 'test';
        acc1.PersonEmail ='abc@gmail.com';
        acc1.PTP_User__c = true;
        acc2.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId(); 
        acc2.UUID__c='Test-123';
        acc2.FirstName='new';
        acc2.LastName = 'test';
        acc2.PersonEmail ='abc@gmail.com';
      	acc2.PTP_User__c = true;
         
         accList.add(acc1);
         accList.add(acc2);
         
         
         insert accList;
         
         String strFLEKey = accList[0].FirstName+accList[0].LastName;
         String strUUID = accList[0].UUID__c;
         String strEmailId= accList[0].PersonEmail;

        Account TestAcc = B2C_PTP_JanRainRegistration.getValidAccountUDI(strUUID, strFLEKey, strEmailId);
        Account TestAcc1 = B2C_PTP_JanRainRegistration.getValidAccount(strUUID, strFLEKey);  
        Account TestAcc2 = B2C_PTP_JanRainRegistration.getValidAccountForLoginwithoutUUID(strFLEKey); 
		Account testAcc3 = B2C_PTP_JanRainRegistration.getValidAccountUDI2(strUUID, strFLEKey, strEmailId);

    }
    
    @isTest static void test_getValidAccountForLoginwithoutUUIDUDI(){
       List<Account> accList=  new List<Account>();
       Account acc1 = new Account();
       Account acc2 = new Account();  
         
        acc1.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        acc1.FirstName='new';
        acc1.LastName = 'test';
        acc1.PersonEmail ='abc@gmail.com';
        acc1.FLE_Key__c = 'test10';
        acc2.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId(); 
        acc2.FirstName='new';
        acc2.LastName = 'test';
        acc2.PersonEmail ='abc@gmail.com';
        acc2.FLE_Key__c = 'test10';
         accList.add(acc1);
         accList.add(acc2);
         
         
         insert accList;
         
         String strFLEKey = accList[0].FLE_Key__c;
         String strEmailId= accList[0].PersonEmail;
		Test.startTest();
        Account testAcc = B2C_PTP_JanRainRegistration.getValidAccountForLoginwithoutUUIDUDI(strFLEKey, 'testuuid', strEmailId);
       Test.stopTest();
    }
    
     @isTest static void test_getValidAccountForLoginwithoutUUIDUDIemail(){
       List<Account> accList=  new List<Account>();
       Account acc1 = new Account();
       Account acc2 = new Account();  
         
        acc1.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
      	acc1.UUID__c='Test-123';
        acc1.FirstName='new';
        acc1.LastName = 'test';
        acc1.PersonEmail ='abc@gmail.com';
        acc1.FLE_Key__c = 'test10';
        acc2.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId(); 
      	acc2.UUID__c='Test-123';
        acc2.FirstName='new';
        acc2.LastName = 'test';
        acc2.PersonEmail ='abc@gmail.com';
        acc2.FLE_Key__c = 'test10';
         accList.add(acc1);
         accList.add(acc2);
         
         
         insert accList;
         
         String strFLEKey = accList[0].FLE_Key__c;
         String strEmailId= accList[0].PersonEmail;
		Test.startTest();
        Account testAcc = B2C_PTP_JanRainRegistration.getValidAccountForLoginwithoutUUIDUDIemail(strFLEKey, 'testuuid', strEmailId);
       Test.stopTest();
    }
    
    
    @isTest static void test_getValidAccountForLoginwithoutUUID(){
       List<Account> accList=  new List<Account>();
       Account acc1 = new Account();
       Account acc2 = new Account();  
         
        acc1.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
      	acc1.UUID__c='Test-123';
        acc1.FirstName='new';
        acc1.LastName = 'test';
        acc1.PersonEmail ='abc@gmail.com';
        acc1.FLE_Key__c = 'test10';
        acc2.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId(); 
      	acc2.UUID__c='Test-123';
        acc2.FirstName='new';
        acc2.LastName = 'test';
        acc2.PersonEmail ='abc@gmail.com';
        acc2.FLE_Key__c = 'test10';
         accList.add(acc1);
         accList.add(acc2);
         
         
         insert accList;
         
         String strFLEKey = accList[0].FLE_Key__c;
            Account testAcc = B2C_PTP_JanRainRegistration.getValidAccountForLoginwithoutUUID(strFLEKey);
    
    }
  
   
    @isTest static void test_getValidAccountUDI3(){
       List<Account> accList=  new List<Account>();
       Account acc1 = new Account();
       Account acc2 = new Account();  
         
        acc1.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        acc1.UUID__c='Test-123';
        acc1.FirstName='new';
        acc1.LastName = 'test';
        acc1.PersonEmail ='abc@gmail.com';
        acc2.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId(); 
        acc2.UUID__c='Test-123';
        acc2.FirstName='new';
        acc2.LastName = 'test';
        acc2.PersonEmail ='abc@gmail.com';
      
         accList.add(acc1);
         accList.add(acc2);
         
         
         insert accList;
         
         String strFLEKey = accList[0].FirstName+accList[0].LastName;
         String strUUID = accList[0].UUID__c;
         String strEmailId= 'Test1@gmail.com';

        Account TestAcc = B2C_PTP_JanRainRegistration.getValidAccountUDI(strUUID, strFLEKey, strEmailId);

    }
    
      @isTest static void test_getValidAccountUDI4(){
       List<Account> accList=  new List<Account>();
       Account acc1 = new Account();
       Account acc2 = new Account();  
         
        acc1.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        acc1.UUID__c='Test-123';
        acc1.FirstName='new';
        acc1.LastName = 'test';
        acc1.PersonEmail ='abc@gmail.com';
        acc2.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId(); 
        acc2.UUID__c='Test-123';
        acc2.FirstName='new';
        acc2.LastName = 'test';
        acc2.PersonEmail ='abc@gmail.com';
      
         accList.add(acc1);
         accList.add(acc2);
         
         
         insert accList;
         
         String strFLEKey = accList[0].FirstName+accList[0].LastName+accList[0].PersonEmail;
         String strUUID = 'abc123';
         String strEmailId= 'Test@gmail.com';

        Account TestAcc = B2C_PTP_JanRainRegistration.getValidAccountUDI(strUUID, strFLEKey, strEmailId);

    }
    
    @isTest static void test_getValidAccountUDI5(){
       List<Account> accList=  new List<Account>();
       Account acc1 = new Account();
       Account acc2 = new Account();  
         
        acc1.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        acc1.UUID__c='Test-123';
        acc1.FirstName='new';
        acc1.LastName = 'test';
        acc1.PersonEmail ='abc@gmail.com';
        acc2.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId(); 
        acc2.UUID__c='Test-123';
        acc2.FirstName='new';
        acc2.LastName = 'test';
        acc2.PersonEmail ='abc@gmail.com';
      
         accList.add(acc1);
         accList.add(acc2);
         
         
         insert accList;
         
         String strFLEKey = accList[0].FirstName+accList[0].LastName+accList[0].PersonEmail;
         String strUUID = 'abc123';
         String strEmailId= 'Test@gmail.com';

        Account TestAcc = B2C_PTP_JanRainRegistration.getValidAccountUDI(strUUID, strFLEKey, strEmailId);

    }
    
     @isTest static void test_getValidAccountUDI6(){
       List<Account> accList=  new List<Account>();
       Account acc1 = new Account();
       Account acc2 = new Account();  
         
        acc1.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        acc1.UUID__c='Test-123';
        acc1.FirstName='new';
        acc1.LastName = 'test';
        acc1.PersonEmail ='abc@gmail.com';
        acc2.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId(); 
        acc2.UUID__c='Test-123';
        acc2.FirstName='new';
        acc2.LastName = 'test';
        acc2.PersonEmail ='abc@gmail.com';
      
         accList.add(acc1);
         accList.add(acc2);
         
         
         insert accList;
         
         String strFLEKey = accList[0].FirstName+accList[0].LastName+accList[0].PersonEmail;
         String strUUID = accList[0].UUID__c;
         String strEmailId= accList[0].PersonEmail;

        Account TestAcc = B2C_PTP_JanRainRegistration.getValidAccountUDI(strUUID, strFLEKey, strEmailId);
        Account TestAcc1 = B2C_PTP_JanRainRegistration.getValidAccount(strUUID, strFLEKey);  
        Account TestAcc2 = B2C_PTP_JanRainRegistration.getValidAccountForLoginwithoutUUID(strFLEKey); 

    }
    
    
    
 /*   @isTest static void test_getValidAccountForLoginwithCommunityUser(){
       List<Account> accList=  new List<Account>();
       Account acc1 = new Account();
       
         
        acc1.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        acc1.UUID__c='Test-123';
        acc1.FirstName='new';
        acc1.LastName = 'test';
        acc1.PersonEmail ='abc@gmail.com';
      
      
         accList.add(acc1);

         insert accList;


        Account TestAcc = B2C_PTP_JanRainRegistration.getValidAccountForLoginwithCommunityUser();
    }*/

    @isTest static void test_getValidAccount(){
       List<Account> acc=  B2C_UtilityClass.getPerAccountRecordList();
        String strUUID = acc[0].UUID__c;
        String strFLEKey = acc[0].FirstName+acc[0].LastName+acc[0].PersonEmail;
        String strUserName = 'DummyUser';
        String strLastName= acc[0].LastName;
        String strEmailId= acc[0].PersonEmail;
        String StrPersonMobilePhone = acc[0].Phone; 
        String strOtherPhone = acc[0].PersonOtherPhone;      
        Account accObj = B2C_PTP_JanRainRegistration.getValidAccount(strUUID, strFLEKey);
    }
    
      @isTest static void test_processWidgetResponse3() {
      String strResBodyResults = '{\n' +
        '  "userData" : {\n' +
        '     "familyName":"Batra",\n'+
        '     "givenName":"Diksha  a",\n'+
        '     "email":"diksha19july@gmail.com",\n'+
        '     "gender":"Female",\n'+
        '     "uuid":"1c4d6af7-4438-42d6-8367-dfce2096f709",\n'+
        '     "receiveMarketingEmail":false,\n'+
        '     "status":"success",\n'+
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
        '  },\n' +
        '  "status" : "success"\n' +
        '}';
        system.debug('---> strResBodyResults'+strResBodyResults);
          Profile prof = [SELECT Id FROM Profile WHERE Name = 'Integration Agent'];
    User userObj = B2C_UtilityClass.integrationUserRecord(prof);
    insert userObj;
      Account accObj = new Account(); 
    accObj.FirstName = B2C_UtilityClass.test_FirstName;
    accObj.LastName =  B2C_UtilityClass.test_LastName;
    accObj.PersonEmail= 'diksha19july@gmail.com';
    accObj.UUID__c= '1c4d6af7-4438-42d6-8367-dfce2096f709';
    insert accObj;
         B2C_JanRainSetting__c janrainSettingObj = new B2C_JanRainSetting__c();
    janrainSettingObj.Name = B2C_UtilityClass.test_JanRainSettingName;
    janrainSettingObj.B2C_PTP_DirectAccessClientId__c = B2C_UtilityClass.test_JanRainSettingClientId;
    janrainSettingObj.B2C_PTP_DirectAccessClientSecret__c = B2C_UtilityClass.test_JanRainSettingClientId;
    janrainSettingObj.B2C_PTP_RegistrationUpdateEntity__c = B2C_UtilityClass.test_JanRainSettingEndPoint;  
    janrainSettingObj.B2C_PTP_Registration_IntUser__c = userObj.Id;            
    insert janrainSettingObj;
    String selectedProductTypes = B2C_UtilityClass.test_selectedProductTypes;
         Test.setMock(HttpCalloutMock.class, new B2C_PTP_MockHttpWidgetResponse());
         B2C_PTP_JanRainRegistration.B2C_PTP_RegistrationWidgetResponse results= (B2C_PTP_JanRainRegistration.B2C_PTP_RegistrationWidgetResponse)JSON.deserialize(strResBodyResults,B2C_PTP_JanRainRegistration.B2C_PTP_RegistrationWidgetResponse.class);

        Test.startTest();
            String returnStatus = B2C_PTP_JanRainRegistration.processWidgetResponse(strResBodyResults,'ru_RU',selectedProductTypes,false);
            system.debug('---> returnStatus debug'+returnStatus);
        Test.stopTest();  
    }
    
    
    @isTest   
    public static void runEmailMass() {
        EmailTemplate validEmailTemplate = new EmailTemplate();
        validEmailTemplate.isActive = true;
        validEmailTemplate.Name = 'name';
        validEmailTemplate.DeveloperName = 'unique_name_addSomethingSpecialHere';
        validEmailTemplate.TemplateType = 'text';
        validEmailTemplate.FolderId = UserInfo.getUserId();
        
        insert validEmailTemplate;
        
        Id profileId =  [SELECT Id FROM Profile WHERE Name='System Administrator'][0].Id;
        
        User userObj = B2C_UtilityClass.createUserRecord(profileId);        
        
        System.runAs(userObj){
            Locale__c localeObj = new Locale__c();
            localeObj.Name = 'en_US';
            localeObj.Loacle_ID__c = 'en_US';
            localeObj.PTP_Public_Group_Name__c = 'United States Public Group';
            localeObj.Country_Code__c='US';
            localeObj.PTP_Mass_Email_Template__c='unique_name_addSomethingSpecialHere';
            insert localeObj;
            
            List<Account> lstAcc1 = new List<Account>();
            for (integer i = 0; i < 5; i++)
            {
                Account acc = new account();
                acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
                acc.FirstName = 'Test' ;
                acc.LastName = 'Account';
                acc.Phone = '903443454'+i;
                acc.PersonOtherPhone ='903443454'+i;
                acc.Email_Address__c='wasim'+1+'.shaikh'+i+'@wipro.com';
                acc.PersonEmail ='wasim'+1+'.shaikh'+i+'@wipro.com';//Added by mukul
                lstAcc1.add(acc);
                
            }
            insert lstAcc1;
            Test.startTest();   
            B2C_PTP_PrivateProductTestEmail.sendOptin('SELECT Id FROM Account LIMIT 100','en_US'); 
            Test.stopTest();
        }
    }
}