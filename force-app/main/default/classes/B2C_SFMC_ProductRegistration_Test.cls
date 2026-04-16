@isTest(SeeAllData=false)
private class B2C_SFMC_ProductRegistration_Test {
    @testSetup
    static void setupMethod(){
        B2C_SFMC_Locale_ConsumerRegistraion__c lc = new B2C_SFMC_Locale_ConsumerRegistraion__c();
        lc.Name='Netherlands';
        lc.B2C_SFMC_CountryCode__c = 'NL';
        lc.B2C_SFMC_Language__c='';
        lc.B2C_SFMC_Locale_Default__c='nl-NL';
        insert lc;
        B2C_CountrySettings__c cs = new B2C_CountrySettings__c();
        cs.Name='NL';
        cs.SFMC_Enabled__c=true;
        insert cs;
        B2C_JanRainSetting__c jR = new B2C_JanRainSetting__c();
        jR.Name = 'JanRainSetting';
        jR.B2C_ID__c = 'testId';
        jR.B2C_URL__c = 'jarainconsumerurl';
        jR.B2C_JanrainURLProductData__c = 'jarainproducturl';
        jR.B2C_Secret__c = 'janrainsecret';
        jR.B2C_Social_JanRain_URL__c = 'janrainsocail';
        insert jR;
    }
	@isTest
    static void testUpdateProductUUIDonAsset(){
        Account a = new Account();
        a.FirstName = 'FName';
        a.LastName = 'LName';
        a.PersonOtherCountry = 'Netherlands';
        a.PersonEmail = 'lname@account.com';
        a.Locale__c = 'test';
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
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
        B2C_SFMC_ProductRegistrationCallout b2cPro = new B2C_SFMC_ProductRegistrationCallout();
        b2cPro.bearerResponse = B2C_SFMC_ProductRegistrationCallout.getBearerToken();
        b2cPro.newRegistration = B2C_SFMC_ProductRegistrationCallout.newRegistration(ast);
        B2C_SFMC_ProductRegistration.updateProductUUIDonAsset(ast.ID);
        Test.stopTest();
    }
    @isTest
    static void testCalloutNewProductRegistration(){
        Account a = new Account();
        a.FirstName = 'FName';
        a.LastName = 'LName';
        a.PersonOtherCountry = 'Netherlands';
        a.PersonEmail = 'lname@account.com';
        a.Locale__c = 'test';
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
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
        B2C_SFMC_ProductRegistrationCallout b2cPro = new B2C_SFMC_ProductRegistrationCallout();
        b2cPro.bearerResponse = B2C_SFMC_ProductRegistrationCallout.getBearerToken();
        b2cPro.newRegistration = B2C_SFMC_ProductRegistrationCallout.newRegistration(ast);
        B2C_SFMC_ProductRegistration.calloutNewProductRegistration(ast);
        Test.stopTest();
    }
}