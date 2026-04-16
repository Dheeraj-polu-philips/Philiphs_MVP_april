@isTest(SeeAllData=false)
private class B2C_SFMC_ConsumerProductCallouts_Test {
    @testSetup static void setupMethod(){
        B2C_JanRainSetting__c jR = new B2C_JanRainSetting__c();
        jR.Name = 'JanRainSetting';
        jR.B2C_ID__c = 'testId';
        jR.B2C_URL__c = 'jarainconsumerurl';
        jR.B2C_JanrainURLProductData__c = 'jarainproducturl';
        jR.B2C_Secret__c = 'janrainsecret';
        jR.B2C_Social_JanRain_URL__c = 'janrainsocail';
        insert jR;
        
        B2C_SFMC_Locale_ConsumerRegistraion__c loc = new B2C_SFMC_Locale_ConsumerRegistraion__c();
        loc.Name = 'Netherlands';
        loc.B2C_SFMC_Language__c = '';
        loc.B2C_SFMC_Locale_Default__c = 'nl-NL';
        loc.B2C_SFMC_Locale_LanguageDependent__c = '';
        insert loc;
        
        /*B2C_SFMC_Locale_Settings__c ls = new B2C_SFMC_Locale_Settings__c();
        ls.Name = 'Netherlands';
        ls.B2C_SFMC_Language__c='';
        ls.B2C_SFMC_Locale_Default__c = '';
        ls.B2C_SFMC_Locale_LanguageDependent__c = '';
        insert ls;*/
            
        Account a = new Account();
        a.FirstName = 'FName';
        a.LastName = 'LName';
        //a.PersonOtherCountry = 'Netherlands';
        a.PersonEmail = 'lname@account.com';
        //a.Locale__c = 'test';
        a.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        a.UUID__c = 'xyz123456urv';
        insert a;
        Product2 p = new Product2();
        p.Name = 'TEST/TEST123';
        p.Product_Name__c = 'TEST/TEST123';
        insert p;
        Asset ast = new Asset();
        ast.Name = 'TestAsset';
        ast.AccountId = a.Id;
        ast.Product2Id = p.Id;
        insert ast;
    }
	@isTest
    static void testGetBearerToken(){
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
        B2C_SFMC_ConsumerRegistrationCallout b2cCon = new B2C_SFMC_ConsumerRegistrationCallout();
        b2cCon.bearerResponse = B2C_SFMC_ConsumerRegistrationCallout.getBearerToken();
        System.assert(b2cCon.bearerResponse.response == 'access_token');

        
    }
    @isTest
    static void testNewRegistration(){
        Account a=[Select id,FirstName,LastName,PersonOtherCountry,PersonEmail,Permission_Granted__c,Locale__c,
                   PersonOtherStreet,PersonOtherCity,PersonOtherState,PersonOtherPostalCode,PersonOtherCountryCode,
                   Gender__c,Language__c,UUId__c
                  From Account where LastName='LName' limit 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
        B2C_SFMC_ConsumerRegistrationCallout b2cCon = new B2C_SFMC_ConsumerRegistrationCallout();
        b2cCon.newRegistrationdata = B2C_SFMC_ConsumerRegistrationCallout.newRegistration(a);
        
        System.assert(b2cCon.newRegistrationdata.uuid == 'uuid');
        System.assert(b2cCon.newRegistrationdata.uuidHash == 'uuidHash');
        Test.stopTest();
    }
    @isTest
    static void testNewRegistrationWithLocale(){
        Account a=[Select id,FirstName,LastName,PersonOtherCountry,PersonEmail,Permission_Granted__c,Locale__c,
                   PersonOtherStreet,PersonOtherCity,PersonOtherState,PersonOtherPostalCode,PersonOtherCountryCode,
                   Gender__c,Language__c,UUID__c
                  From Account where LastName='LName' limit 1];
        a.Locale__c = 'test';
        update a;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
        B2C_SFMC_ConsumerRegistrationCallout b2cCon = new B2C_SFMC_ConsumerRegistrationCallout();
        b2cCon.newRegistrationdata = B2C_SFMC_ConsumerRegistrationCallout.newRegistration(a);
        
        System.assert(b2cCon.newRegistrationdata.uuid == 'uuid');
        System.assert(b2cCon.newRegistrationdata.uuidHash == 'uuidHash');
        Test.stopTest();
    }
    @isTest
    static void testExistingCustomerRegistration(){
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
        B2C_SFMC_ConsumerRegistrationCallout b2cCon = new B2C_SFMC_ConsumerRegistrationCallout();
        String exCum = B2C_SFMC_ConsumerRegistrationCallout.existingCustomerRegistration();
    }
    @isTest
    static void testProductRegistrationGetBearerToken(){
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
        B2C_SFMC_ProductRegistrationCallout b2cPro = new B2C_SFMC_ProductRegistrationCallout();
        b2cPro.bearerResponse = B2C_SFMC_ProductRegistrationCallout.getBearerToken();
        System.assert(b2cPro.bearerResponse.response == 'access_token');
    }
    @isTest
    static void testProductNewRegistration(){
        Asset ast = [Select id,PurchaseDate,SerialNumber,
                     Product2Id,Product2.Name,Product2.Category__c,Product2.LocaleId__r.Name,Product2.Sector__c,
                     AccountId,Account.UUID__c,Account.Locale__c,Account.Language__c,Account.PersonOtherCountry					
                    From Asset limit 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
        B2C_SFMC_ProductRegistrationCallout b2cCon = new B2C_SFMC_ProductRegistrationCallout();
        b2cCon.newRegistration = B2C_SFMC_ProductRegistrationCallout.newRegistration(ast);
        system.debug('-----b2cCon.newRegistration---------'+b2cCon.newRegistration);
        Test.stopTest();
    }
    //janrain callout
    @isTest
    static void janrainCalloutTest(){
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
		B2C_SFMC_JanRainResponseParser janrainData = B2C_SFMC_ConsumerRegistration.janrainCallout('testing@test.com');
        system.debug('-----janrainData---------'+janrainData);
    }
    //-ve test cases
    @isTest
    static void testGetBearerTokenNegative(){
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockNegative());
        B2C_SFMC_ConsumerRegistrationCallout b2cCon = new B2C_SFMC_ConsumerRegistrationCallout();
        b2cCon.bearerResponse = B2C_SFMC_ConsumerRegistrationCallout.getBearerToken();
        system.debug('----b2cCon.bearerResponse-----'+b2cCon.bearerResponse);
        //System.assert(b2cCon.bearerResponse.response == 'access_token');
    }
    @isTest
    static void testNewRegistrationNegative(){
        Account a=[Select id,FirstName,LastName,PersonOtherCountry,PersonEmail,Permission_Granted__c,Locale__c,
                   PersonOtherStreet,PersonOtherCity,PersonOtherState,PersonOtherPostalCode,PersonOtherCountryCode,
                   Gender__c,Language__c
                  From Account where LastName='LName' limit 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockNegative());
        B2C_SFMC_ConsumerRegistrationCallout b2cCon = new B2C_SFMC_ConsumerRegistrationCallout();
        b2cCon.newRegistrationdata = B2C_SFMC_ConsumerRegistrationCallout.newRegistration(a);
        system.debug('-----b2cCon.newRegistrationdata-----'+b2cCon.newRegistrationdata);
        Test.stopTest();
    }
    @isTest
    static void testExistingCustomerRegistrationNegative(){
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockNegative());
        B2C_SFMC_ConsumerRegistrationCallout b2cCon = new B2C_SFMC_ConsumerRegistrationCallout();
        String exCum = B2C_SFMC_ConsumerRegistrationCallout.existingCustomerRegistration();
        system.debug('----exCum-----'+exCum);
    }
    @isTest
    static void testProductRegistrationGetBearerTokenNegative(){
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockNegative());
        B2C_SFMC_ProductRegistrationCallout b2cPro = new B2C_SFMC_ProductRegistrationCallout();
        b2cPro.bearerResponse = B2C_SFMC_ProductRegistrationCallout.getBearerToken();
        //System.assert(b2cPro.bearerResponse.response == 'access_token');
        system.debug('---b2cPro.bearerResponse----'+b2cPro.bearerResponse);
    }
    @isTest
    static void testProductNewRegistrationNegative(){
        Asset ast = [Select id,PurchaseDate,SerialNumber,
                     Product2Id,Product2.Name,Product2.Category__c,Product2.LocaleId__r.Name,Product2.Sector__c,
                     AccountId,Account.UUID__c,Account.Locale__c,Account.Language__c,Account.PersonOtherCountry
                    From Asset limit 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockNegative());
        B2C_SFMC_ProductRegistrationCallout b2cCon = new B2C_SFMC_ProductRegistrationCallout();
        b2cCon.newRegistration = B2C_SFMC_ProductRegistrationCallout.newRegistration(ast);
        system.debug('----b2cCon.newRegistration-----'+b2cCon.newRegistration);
        Test.stopTest();
    }
}