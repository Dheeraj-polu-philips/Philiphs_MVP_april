@isTest
private class B2C_MyPhilipsAssetsITAAPTest {

    private static String uuid = 'UUID-123';
    private static String email = 'test@example.com';
    private static String dateValue = '2022-10-11';
    
    @testSetup
    static void setupData() {
        // Create Account
        Account acc = new Account(LastName = 'Test Account', UUID__c = uuid, personEmail=email);
        insert acc;

        // Create Product2
        Product2 prod = new Product2(Name = 'ModelX', IsActive = true);
        insert prod;

        // Create Case
        Case testCase = new Case(Subject = 'Test Case', AccountId = acc.Id);
        insert testCase;

        // Create Asset
        Asset asset = new Asset(
            AccountId = acc.Id,
            Name = prod.Name,
            Product2Id = prod.Id,
            SerialNumber = 'SN123456',
            PurchaseDate = Date.today().addDays(-10),
            Registration_Date__c = Date.today().addDays(-5),
            Contract_Number__c = 'CN123',
            Warranty_End_Date__c = Date.today().addYears(1),
            Product_UUID__c = null
        );
        insert asset;
    }

    @isTest
    static void testUpdateSFAccount() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        B2C_MyPhilipsAssetsITAAP.ConsumerWrapper wrapper = new B2C_MyPhilipsAssetsITAAP.ConsumerWrapper();
        wrapper.uuid = uuid;
        wrapper.name = 'Test User';
        wrapper.emailAdd = email;
        wrapper.givenName = 'Test';
        wrapper.familyName = 'User';
        wrapper.emailOPT = true;
        wrapper.city = 'Bengaluru';
        wrapper.homePh = '08012345678';
        wrapper.mobilePh = '08012345678';
        wrapper.source = 'Janrain';
        wrapper.language = 'English';
        wrapper.houseNo = '123';
        wrapper.streetAdressLine1 = 'MG Road';
        wrapper.streetAdressLine2 = 'Near Metro';
        wrapper.streetAdressLine3 = 'Opp Mall';
        wrapper.poBox = '560001';
       	wrapper.country = 'IN';
        wrapper.region = 'Karnataka';
        wrapper.address = 'India';
        wrapper.AddressId = 'NBJ143';
        wrapper.middleName = 't12';
        wrapper.type = 'acc';
        wrapper.POBoxPostalCode = '560001';

        List<B2C_MyPhilipsAssetsITAAP.ConsumerWrapper> wrapperList = new List<B2C_MyPhilipsAssetsITAAP.ConsumerWrapper>{ wrapper };

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            B2C_MyPhilipsAssetsITAAP.updateSFAccount(wrapperList, wrapper.uuid, null, testCase.Id, 'Case');
        }
        Test.stopTest();
    }

    @isTest
    static void testCreateJanrainAccount() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        B2C_MyPhilipsAssetsITAAP.ConsumerWrapper wrapper = new B2C_MyPhilipsAssetsITAAP.ConsumerWrapper();
        wrapper.uuid = uuid;
        wrapper.name = 'Test User';
        wrapper.emailAdd = email;
        wrapper.givenName = 'Test';
        wrapper.familyName = 'User';
        wrapper.emailOPT = true;
        wrapper.city = 'Bengaluru';
        wrapper.homePh = '08012345678';
        wrapper.mobilePh = '08012345678';
        wrapper.source = 'Janrain';
        wrapper.language = 'English';
        wrapper.houseNo = '123';
        wrapper.streetAdressLine1 = 'MG Road';
        wrapper.streetAdressLine2 = 'Near Metro';
        wrapper.streetAdressLine3 = 'Opp Mall';
        wrapper.poBox = '560001';
        wrapper.region = 'Karnataka';
        wrapper.country = 'India';
        wrapper.address = 'India';
        wrapper.AddressId = 'NBJ143';
        wrapper.middleName = 't12';
        wrapper.type = 'acc';
        wrapper.POBoxPostalCode = '560001';

        List<B2C_MyPhilipsAssetsITAAP.ConsumerWrapper> wrapperList = new List<B2C_MyPhilipsAssetsITAAP.ConsumerWrapper>{ wrapper };

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            B2C_MyPhilipsAssetsITAAP.createJanrainAccount(wrapperList, 'UUID-123', null, testCase.Id, 'Case');
        }
        Test.stopTest();
    }

    @isTest
    static void testGetSFAssets() {
        Account acc = [SELECT Id FROM Account LIMIT 1];

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
             B2C_MyPhilipsAssetsITAAP.getSFAssets(acc.Id);
        }
        
        Test.stopTest();
    }

    @isTest
    static void testCreateAssetInSF() {
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account acc = new Account();
        acc.LastName = 'Test';
        acc.FirstName = 'Account';
        acc.PersonMobilePhone = '908908909';
        acc.PersonOtherCountry = 'India';
        acc.PersonEmail = 'Test123@gmail.com';
        acc.RecordTypeId = accountRecordTypeId;
        acc.UUID__c = '1b9f67c1-9b06-4d55-8e07-3b44937f4d9';
        Insert acc;
        
        Product2 testProduct = new Product2(
         Name = 'HZW321',
         Group_Code__c = 'Test Group',
         Category_Code__c = 'Test Category',
         SubCategory_Code__c = 'Test Subcategory',
         isActive = true,
         Locale__c = 'en_US',
         Product_Country__c = 'US'
     );
     insert testProduct;
        
        Asset ast = new Asset();
        ast.accountId = acc.id;
        ast.Name = testProduct.Name;
        ast.SerialNumber = '10890';
        ast.Product_UUID__c = '1b9f67c1-9b06-4d55-8e07-3b44937f3r4';
        ast.Product2Id = testProduct.id;
        ast.PurchaseDate = Date.today();
        ast.Registration_Date__c = Date.today();
        Insert ast;
        
        Case testCase = new Case();
        testCase.Subject = 'Test Case';
        testCase.AccountId = acc.Id;
        insert testCase; 
        String uuid = '1b9f67c1-9b06-4d55-8e07-3b44937f4d7';
        List<B2C_MyPhilipsAssetsITAAP.AssetWrapper> wrapperList = new List<B2C_MyPhilipsAssetsITAAP.AssetWrapper>();
        B2C_MyPhilipsAssetsITAAP.AssetWrapper wrapper = new B2C_MyPhilipsAssetsITAAP.AssetWrapper();
        wrapper.productModelNumber = 'HZW321';
        wrapper.productSerialNumber = '1089012';
        wrapper.purchaseDate = dateValue;
        wrapper.registrationDate = dateValue;
        wrapper.contractNumber = '12345';
        wrapper.lastSolicitDate = dateValue;
        wrapper.extendedWarranty = false;
        wrapper.uuid = '909f67c1-9b06-4d55-8e07-3b44937f3f2';
        wrapper.url = 'www.google.com';
        wrapper.warrantyInMonths = 2;
        wrapper.productCatalogLocaleId = null;
        wrapper.sfAssetId = ast.Id;
		wrapperList.add(wrapper);

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            B2C_MyPhilipsAssetsITAAP.createAssetInSF(wrapperList, acc.Id, testCase.Id, 'Case');
        }
        
        Test.stopTest();
    }

    @isTest
    static void testjanrainAccountCacheCtrl() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            B2C_MyPhilipsAssetsITAAP.janrainAccountCacheCtrl(testCase.Id);
        }
        Test.stopTest();
    }
}