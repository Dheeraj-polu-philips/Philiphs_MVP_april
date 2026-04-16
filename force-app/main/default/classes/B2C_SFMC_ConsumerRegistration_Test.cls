@isTest(SeeAllData=false)
private class B2C_SFMC_ConsumerRegistration_Test {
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
    static void newconsumerRegistrationTest(){
		Account a = new Account();
        a.FirstName = 'FirstName';
        a.LastName = 'LastName';
        a.PersonEmail = 'testing@test.com';
        a.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        a.PersonOtherCountry = 'Netherlands';
        insert a;
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
		B2C_SFMC_ConsumerRegistration.janrainCallout('testing@test.com');
        B2C_SFMC_ConsumerRegistrationCallout b2cCon = new B2C_SFMC_ConsumerRegistrationCallout();
        b2cCon.newRegistrationdata = B2C_SFMC_ConsumerRegistrationCallout.newRegistration(a);
        
        B2C_SFMC_ConsumerRegistration.crAfterInsert(a);
        test.stopTest(); 
    }
    @isTest 
    static void janRainNotMatchwithNewAcc(){
		Account a = new Account();
        a.FirstName = 'FtName';
        a.LastName = 'LName';
        a.PersonEmail = 'testing@test.com';
        a.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        a.PersonOtherCountry = 'Netherlands';
        insert a;
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
		B2C_SFMC_ConsumerRegistration.janrainCallout('testing@test.com');
        B2C_SFMC_ConsumerRegistrationCallout b2cCon = new B2C_SFMC_ConsumerRegistrationCallout();
        b2cCon.newRegistrationdata = B2C_SFMC_ConsumerRegistrationCallout.newRegistration(a);
        
        B2C_SFMC_ConsumerRegistration.crAfterInsert(a);
        test.stopTest(); 
    }
    @isTest 
    static void testNewRegistrationNewAcc(){
		Account a = new Account();
        a.FirstName = 'FtName';
        a.LastName = 'LName';
        a.PersonEmail = 'ftnamelname@test.com';
        a.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        a.PersonOtherCountry = 'Netherlands';
        insert a;
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
		B2C_SFMC_ConsumerRegistration.janrainCallout('testingtest@test.com');
        B2C_SFMC_ConsumerRegistrationCallout b2cCon = new B2C_SFMC_ConsumerRegistrationCallout();
        b2cCon.newRegistrationdata = B2C_SFMC_ConsumerRegistrationCallout.newRegistration(a);
        
        B2C_SFMC_ConsumerRegistration.crAfterInsert(a);
        test.stopTest(); 
    }
	@isTest 
    static void testCalloutConsumerRegistrationWeb(){
		Account a = new Account();
        a.FirstName = 'FtName';
        a.LastName = 'LName';
        a.PersonEmail = 'ftnamelname@test.com';
        a.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        a.PersonOtherCountry = 'Netherlands';
        
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
        B2C_SFMC_ConsumerRegistrationCallout b2cCon = new B2C_SFMC_ConsumerRegistrationCallout();
        b2cCon.newRegistrationdata = B2C_SFMC_ConsumerRegistrationCallout.newRegistration(a);
        
        B2C_SFMC_ConsumerRegistration.calloutConsumerRegistrationWeb(a);
        test.stopTest(); 
    }

    @isTest static void trimCountryTest(){
        Test.startTest();
        B2C_SFMC_ConsumerRegistration.trimCountry('Netherlands');
        Test.stopTest();        
    }
    @isTest 
    static void testconsumerCalloutWithUUId(){
		Account a = new Account();
        a.FirstName = 'FtName';
        a.LastName = 'LName';
        a.PersonEmail = 'ftnamelname@test.com';
        a.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        a.PersonOtherCountry = 'Netherlands';
        a.UUID__c = 'zakjdakfja';
        
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
        B2C_SFMC_ConsumerRegistrationCallout b2cCon = new B2C_SFMC_ConsumerRegistrationCallout();
        b2cCon.newRegistrationdata = B2C_SFMC_ConsumerRegistrationCallout.newRegistration(a);
        
        B2C_SFMC_ConsumerRegistration.consumerCalloutWithUUId(a);
        test.stopTest(); 
    }
    
    @isTest static void testcrAfterUpdate(){
        Account a = new Account();
        a.FirstName = 'FirstName';
        a.LastName = 'LastName';
        a.PersonEmail = 'testing@test.com';
        a.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        a.PersonOtherCountry = 'Belgium';
        a.Locale__c = 'nl-BE';
        a.Gender__c = 'Male';
        a.Permission_Granted__c='Opt-In';
        insert a;
        
        a.PTP_Approved_User__c = true;
        update a;
        
        Account b = new Account();
        b.FirstName = 'FirstNameb';
        b.LastName = 'LastNameb';
        b.PersonEmail = 'testingb@test.com';
        b.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        b.PersonOtherCountry = 'Netherlands';
        b.Gender__c = 'Female';
        b.Locale__c = 'nl-NL';
        b.Permission_Granted__c='Opt-Out';
        b.UUID__c = 'xyazzafka';
        insert b;
       // B2C_SFMC_ConsumerRegistration.isSFMCCRRecurssion = false;
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
		B2C_SFMC_JanRainResponseParser janR = B2C_SFMC_ConsumerRegistration.janrainCallout('testingtest@test.com');
        B2C_SFMC_ConsumerRegistrationCallout b2cCon = new B2C_SFMC_ConsumerRegistrationCallout();
        b2cCon.newRegistrationdata = B2C_SFMC_ConsumerRegistrationCallout.newRegistration(a);
        B2C_SFMC_ConsumerRegistration.AccountHelper acctHelperNew = new B2C_SFMC_ConsumerRegistration.AccountHelper(a);
        String AccOld =JSON.serialize(acctHelperNew); 
        B2C_SFMC_ConsumerRegistration.AccountHelper acctHelperNew2 = new B2C_SFMC_ConsumerRegistration.AccountHelper(b);
        String AccNew =JSON.serialize(acctHelperNew2);
        
        B2C_SFMC_ConsumerRegistration.crAfterUpdate(AccOld,AccNew);
        B2C_SFMC_ConsumerRegistration.compareNewOldXCareJanrain(a,b,janR);
        B2C_SFMC_ConsumerRegistration.bicrCallout(a);
        test.stopTest();
    }
	@isTest static void testcrAfterUpdate2(){
        Account a = new Account();
        a.FirstName = 'FirstNameb';
        a.LastName = 'LastNameb';
        a.PersonEmail = 'testingb@test.com';
        a.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        a.PersonOtherCountry = 'Netherlands';
        a.Gender__c = 'Female';
        a.Locale__c = 'nl-BE';
        a.Permission_Granted__c='Opt-Out';
        insert a;
        
        Account b = new Account();
        b.FirstName = 'FirstNameb';
        b.LastName = 'LastNameb';
        b.PersonEmail = 'testingb@test.com';
        b.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        b.PersonOtherCountry = 'Netherlands';
        b.Gender__c = 'Female';
        b.Locale__c = 'nl-BE';
        b.Permission_Granted__c='Opt-Out';
        //insert b;
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
		B2C_SFMC_JanRainResponseParser janR = B2C_SFMC_ConsumerRegistration.janrainCallout('testingtest@test.com');
        B2C_SFMC_ConsumerRegistrationCallout b2cCon = new B2C_SFMC_ConsumerRegistrationCallout();
        b2cCon.newRegistrationdata = B2C_SFMC_ConsumerRegistrationCallout.newRegistration(a);
        
        B2C_SFMC_ConsumerRegistration.compareNewOldXCareJanrain(a,b,janR);
        test.stopTest();
    }
    @isTest static void testcrAfterUpdate3(){
        Account a = new Account();
        a.FirstName = 'FirstNameb';
        a.LastName = 'LastNameb';
        a.PersonEmail = 'testingb@test.com';
        a.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        a.PersonOtherCountry = 'Netherlands';
        a.Gender__c = 'Female';
        a.Locale__c = 'nl-BE';
        a.Permission_Granted__c='Opt-Out';
        //insert a;
        
        Account b = new Account();
        b.FirstName = 'FirstNameb';
        b.LastName = 'LastNameb';
        b.PersonEmail = 'testingb@test.com';
        b.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        b.PersonOtherCountry = 'Netherlands';
        b.Gender__c = 'Female';
        b.Locale__c = 'nl-BE';
        b.UUID__c = 'zyzjaljasd';
        
        b.Permission_Granted__c='Opt-Out';
        //insert b;
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new B2C_SFMC_HttpCalloutMockPositive());
		B2C_SFMC_JanRainResponseParser janR = B2C_SFMC_ConsumerRegistration.janrainCallout('testingtest@test.com');
        B2C_SFMC_ConsumerRegistrationCallout b2cCon = new B2C_SFMC_ConsumerRegistrationCallout();
        b2cCon.newRegistrationdata = B2C_SFMC_ConsumerRegistrationCallout.newRegistration(a);
        
        B2C_SFMC_ConsumerRegistration.compareNewOldXCareJanrain(a,b,janR);
        test.stopTest();
    }
    @isTest static void testupdateAccountWeb(){
        Account b = new Account();
        b.FirstName = 'FirstNameb';
        b.LastName = 'LastNameb';
        b.PersonEmail = 'testingb@test.com';
        b.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        b.PersonOtherCountry = 'Netherlands';
        b.Gender__c = 'Female';
        b.Locale__c = 'nl-BE';
		b.Language__c = 'Dutch';        
        b.Permission_Granted__c='Opt-Out';
        insert b;
        Case c = new Case();
        c.Opt_In__c = true;
        c.First_Name__c = 'cFN';
        c.Last_Name__c = 'cLN';
        //c.Country__c = 'Belgium';
        c.Language__c = 'French';
        c.Email_Address__c = 'xyz_aa@gmail.com';
        c.Subject ='zjaka';
        c.Home_Country__c = 'UnitedStates';
        c.Home_State_Province__c = 'Delhi';
        c.Home_City__c = 'City';
        c.Home_Street_Number__c = '44';
        c.Home_Zip_Postal_Code__c = '201001';
        insert c;
        
        Test.startTest();
        B2C_SFMC_ConsumerRegistration.updateAccountWeb(c,b);
        Test.stopTest();        
    }
    
    @isTest static void testgetMSAPersonAccount(){
        
        Account b = new Account();
        b.FirstName = 'FirstNameb';
        b.LastName = 'LastNameb';
        b.PersonEmail = 'testingb@test.com';
        b.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        b.PersonOtherCountry = 'Netherlands';
        b.Gender__c = 'Female';
        b.Locale__c = 'nl-BE';
		b.Language__c = 'Dutch';        
        b.Permission_Granted__c='Opt-Out';
        b.PersonOtherStreet='';
        b.PersonOtherCity='';
        b.PersonOtherState='';
        b.PersonOtherPostalCode='';
        b.PersonOtherCountryCode='';
        b.UUID__c='ala0ak';
        insert b;
        
        Test.startTest();
        B2C_SFMC_ConsumerRegistration.getMSAPersonAccount('testingb@test.com', null);
        Test.stopTest();        
    }

}