@isTest(SeeAllData=false)
private class B2C_SFMC_ConsumerRequestBuilder_Test {
	@isTest
    static void testGenerateJSONWithMale(){
        Account a = new Account();
        a.FirstName = 'FName';
        a.LastName = 'LName';
        a.PersonEmail = 'lname@account.com';
        a.Gender__c = 'Male';
        a.Locale__c = 'test';
        a.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        a.UUID__c = 'xyz123456urv';
        a.PersonOtherStreet = 'TestStreet';
        a.PersonOtherCity = 'Amsterdam';
        a.PersonOtherCountry = 'United States';
        a.PersonOtherState = 'Massachusetts';
        a.PersonOtherPostalCode = 'XXX123';
        a.PersonOtherCountryCode = 'US';
        a.Permission_Granted__c = 'Opt In';
        insert a;
        Test.startTest();
        B2C_SFMC_ConsumerRequestBuilder.generateJSON(a);
        Test.stopTest();	
    }
    @isTest
    static void testGenerateJSONWithFemale(){
        Account a = new Account();
        a.FirstName = 'FName';
        a.LastName = 'LName';
        a.PersonEmail = 'lname@account.com';
        a.Gender__c = 'Female';
        a.Locale__c = 'test';
        a.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        a.UUID__c = 'xyz123456urv';
        a.PersonOtherStreet = 'TestStreet';
        a.PersonOtherCity = 'Amsterdam';
        a.PersonOtherCountry = 'United States';
        a.PersonOtherState = 'Massachusetts';
        a.PersonOtherPostalCode = 'XXX123';
        a.PersonOtherCountryCode = 'US';
        a.Permission_Granted__c = 'Opt In';
        insert a;
        Test.startTest();
        B2C_SFMC_ConsumerRequestBuilder.generateJSON(a);
        Test.stopTest();	
    }
    @isTest
    static void testGenerateJSONWithoutLocale(){
        B2C_SFMC_Locale_ConsumerRegistraion__c loConsu = new B2C_SFMC_Locale_ConsumerRegistraion__c();
        loConsu.Name = 'Netherlands';
        loConsu.B2C_SFMC_Locale_Default__c='test';
        insert loConsu;
        B2C_CountrySettings__c cs = new B2C_CountrySettings__c();
        cs.Name='NL';
        insert cs;
        
        Account a = new Account();
        a.FirstName = 'FName';
        a.LastName = 'LName';
        a.PersonEmail = 'lname@account.com';
        a.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        a.PersonOtherCountry = 'Netherlands';
        a.Language__c = '';
        insert a;
        Test.startTest();
        B2C_SFMC_ConsumerRequestBuilder.getLocaleCountryCode(loConsu.Name);
        B2C_SFMC_ConsumerRequestBuilder.generateJSON(a);
        Test.stopTest();	
    }
}