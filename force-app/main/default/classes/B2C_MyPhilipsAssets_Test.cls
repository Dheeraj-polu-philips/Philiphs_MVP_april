/***************************************************************************************************************************
Name: B2C_MyPhilipsAssets_Test
Copyright © Philips
============================================================================================================================
Purpose: This is the Test class for B2C_MyPhilipsAssets
============================================================================================================================
Test Class:  B2C_MyPhilipsAssets_Test
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula	     19/Feb/2024      This is the Test class for B2C_MyPhilipsAssets
 
***************************************************************************************************************************/

@isTest
public class B2C_MyPhilipsAssets_Test {
    // Test method to cover getJanrainProducts method
    @isTest
    static void testGetJanrainProducts() {
        // Prepare test data 
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account acc = new Account();
        acc.LastName = 'Test';
        acc.FirstName = 'Account';
        acc.PersonMobilePhone = '12-34567890';
        acc.PersonOtherCountry = 'India';
        acc.PersonEmail = 'Test123@gmail.com';
        acc.RecordTypeId = accountRecordTypeId;
        acc.UUID__c = '1b9f67c1-9b06-4d55-8e07-3b44937f4d7';
        Insert acc;
        
        Product2 testProduct = new Product2(
         Name = 'Test Product',
         Group_Code__c = 'Test Group',
         Category_Code__c = 'Test Category',
         SubCategory_Code__c = 'Test Subcategory',
         isActive = true,
         Product_Country__c = 'US'
     );
     insert testProduct;
        
        Asset ast = new Asset();
        ast.accountId = acc.id;
        ast.Name = testProduct.Name;
        ast.Product2Id = testProduct.id;
        ast.PurchaseDate = Date.today();
        ast.Registration_Date__c = Date.today();
        Insert ast;
        
        Case ca = new Case();
        ca.Subject = 'Test Case';
        ca.AccountId = acc.Id;
        insert ca;
        
        
        test.startTest();
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
            if(mycs == null) { 
                mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
                mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
                mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
                mycs.B2C_URL__c= 'https://philips.dev.janraincapture.com/entity.find?type_name=user&filter=email=%27abdul.munaff@philips.com%27';
                insert mycs;
            }  
        
        String uuid = '1b9f67c1-9b06-4d55-8e07-3b44937f4d7';
        String jainrainResponse = B2C_MyPhilipsAssets.account360('test@gmail.com', '98980988');
        //jainrainResponse = '{"result_count":1,"results":[{"lastModifiedDate":null,"providerMergedLast":null,"preferredLanguage":"en","post_login_confirmation":[],"streamiumServicesTCAgreed":null,"birthday":"1990-04-14","consumerPoints":null,"batchId":null,"familyName":"Lall","friends":[],"weddingDate":null,"interestStreamiumSurveys":null,"interestAvent":null,"lastModifiedSource":"web","catalogLocaleItem":"en_GB_CONSUMER","receiveMarketingEmail":false,"familyId":null,"children":[],"consumerInterests":[],"profiles":[],"legacyID":null,"id":16148235,"deactivatedAccount":null,"avmTCAgreed":null,"interestCommunications":null,"campaigns":[],"badgeVillePlayerIDs":[],"nettvTCAgreed":true,"visitedMicroSites":[{"microSiteID":"81145","id":16148237,"timestamp":"2014-08-01 09:27:17 +0000"},{"microSiteID":"81145","id":16149126,"timestamp":"2014-08-01 11:09:28 +0000"},{"microSiteID":"81145","id":16149250,"timestamp":"2014-08-01 09:27:41 +0000"},{"microSiteID":"81145","id":16149252,"timestamp":"2014-08-01 09:27:43 +0000"}],"middleName":null,"familyRole":null,"emailVerified":"2014-08-01 09:27:28.647891 +0000","primaryAddress":{"company":null,"address2":"","zipPlus4":null,"city":"Eindhoven","state":"Nitherlands ","address1":"24 Jan ","houseNumber":"24 E ","phone":null,"dayTimePhoneNumber":null,"zip":"5656 EE","mobile":null,"country":"NL","address3":""},"gender":"male","lastUpdated":"2014-08-01 11:10:34.647416 +0000","password":{"value":"$2a$04$yuAZhY7jOIoHkzg/B3sqseTS8JSt.vKx03jQG2AHbY5pbk3KEkaam","type":"password-bcrypt"},"roles":[{"id":16148236,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:17 +0000","verifier":null},{"id":16149125,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 11:09:28 +0000","verifier":null},{"id":16149249,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:41 +0000","verifier":null},{"id":16149251,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:43 +0000","verifier":null}],"wishList":null,"photos":[],"email":"partner.abhik.lall@philips.com","givenName":"Abhik","nettvTermsAgreedDate":"2014-08-01 09:28:13 +0000","currentLocation":null,"lastLogin":"2014-08-01 11:09:28 +0000","interestPromotions":null,"ssn":null,"NRIC":null,"interestCampaigns":null,"interestSurveys":null,"avmTermsAgreedDate":null,"interestWULsounds":null,"interestCategories":null,"created":"2014-08-01 09:27:17.015277 +0000","interestStreamiumUpgrades":null,"nickName":null,"CPF":null,"displayName":null,"uuid":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","olderThanAgeLimit":null,"aboutMe":null,"salutation":null,"display":null,"statuses":[],"maritalStatus":null}],"stat":"ok"}';
       	B2C_MyPhilipsAssets.getJanrainProducts(uuid, acc.Id, acc.Id , jainrainResponse) ;
        
        B2C_MyPhilipsAssets.B2C_360AccountSearch accSearchWrapper = new B2C_MyPhilipsAssets.B2C_360AccountSearch();
            List<B2C_MyPhilipsAssets.B2C_360AccountSearch> accList = new List<B2C_MyPhilipsAssets.B2C_360AccountSearch>();
        	//accSearchWrapper.uuid360 = '1b9f67c1-9b06-4d55-8e07-3b44937f4d7b';
        	B2C_MyPhilipsAssets.uuid = '1b9f67c1-9b06-4d55-8e07-3b44937f4d7';
        	accSearchWrapper.uuid360 = '1b9f67c1-9b06-4d55-8e07-3b44937f4d7';
            accSearchWrapper.mobile360 = '12-34567890';
            accSearchWrapper.givenname360 ='name';
            accSearchWrapper.LastName360 = 'last';
            accSearchWrapper.gender360 ='Male';
            accSearchWrapper.email360 = 'dummy@email.com';
            accSearchWrapper.city360= 'pune';
           	//accSearchWrapper.birthday360 = '12/27/2015';
            accSearchWrapper.primaryAddress1360 = 'address';
            accSearchWrapper.zip360 = '411057';
            accSearchWrapper.givenname360 ='gvnname';
            accSearchWrapper.state360 = 'maharashtra';
            accSearchWrapper.country360 = 'India';
        	accSearchWrapper.lastlogin360 = 'last login';
            accSearchWrapper.FullName360 = 'last name';
            accSearchWrapper.primaryAddress2360 = 'primaryAddress2360';
            accSearchWrapper.primaryAddress3360 = 'primaryAddress3360';
            accSearchWrapper.receiveMarketingEmail360 = '';
            accSearchWrapper.receiveMarketingEmailStatus360 = false;
        	accList.add(accSearchWrapper);
        	
        	List<B2C_MyPhilipsAssets.B2C_ConsumerProducts> assetList = new List<B2C_MyPhilipsAssets.B2C_ConsumerProducts>();
        	B2C_MyPhilipsAssets.B2C_ConsumerProducts astList = new B2C_MyPhilipsAssets.B2C_ConsumerProducts();
                    astList.productRegistrationID = 'HYBVNA123';
                    astList.productModelNumber = 'HZW123';
                    astList.userUUID = '1b9f67c1-9b06-4d55-8e07-3b44937f4d7';
                    astList.deviceName = 'AVC';
                    astList.productId = 'YUD234';
                    astList.uuid = '1b9f67c1-9b06-4d55-8e07-3b4493734df';
                    astList.purchaseDate = '2022-10-10';
                    astList.contractNumber = '1234';
                    astList.warrantyInMonths = '12';
                    astList.extendedWarranty = 'false';
                    astList.productSerialNumber = '90890';
                    astList.registrationDate = '2022-10-10';
                    astList.warrantyEndDate = '';
                    astList.productCatalogLocaleId = null;
                    astList.lastSolicitDate = null;
        			assetList.add(astList);
        
        			B2C_MyPhilipsAssets.updateSFAccount(accList, uuid, null, null,ca.Id,'Case');
        			B2C_MyPhilipsAssets.createJanrainAccount(accList, uuid, assetList, null,ca.Id,'Case');
        
        
        
        test.stopTest();
    }
    
    @isTest
    public static void createJanrainAccountTest(){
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
        
        Case ca = new Case();
        ca.Subject = 'Test Case';
        ca.AccountId = acc.Id;
        insert ca; 
        String uuid = '1b9f67c1-9b06-4d55-8e07-3b44937f4d7';
        List<B2C_MyPhilipsAssets.B2C_ConsumerProducts> assetList = new List<B2C_MyPhilipsAssets.B2C_ConsumerProducts>();
        B2C_MyPhilipsAssets.B2C_ConsumerProducts astList1 = new B2C_MyPhilipsAssets.B2C_ConsumerProducts();
                    astList1.productRegistrationID = 'BVNA123';
                    astList1.productModelNumber = 'HZW321';
                    astList1.userUUID = '1b9f67c1-9b06-4d55-8e07-3b44937f4d9';
                    astList1.deviceName = 'AVC';
                    astList1.productId = 'YUD234';
                    astList1.uuid = '909f67c1-9b06-4d55-8e07-3b44937f3f2';
                    astList1.purchaseDate = '2022-10-11';
                    astList1.contractNumber = '12345';
                    astList1.warrantyInMonths = '10';
                    astList1.extendedWarranty = 'false';
                    astList1.productSerialNumber = '1089012';
                    astList1.registrationDate = '2022-10-11';
                    astList1.warrantyEndDate = '2023-10-11';
                    astList1.productCatalogLocaleId = null;
                    astList1.lastSolicitDate = '2022-10-11';
        			astList1.sfAssetId = ast.Id;
        			assetList.add(astList1);
        
        			test.startTest();
        			B2C_MyPhilipsAssets.createJanrainAccount(null, uuid, assetList, acc.Id,ca.Id,'Case');
        			test.stopTest();
    }
    @isTest
    static void updateSFAccountTest(){
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account acc1 = new Account();
        acc1.LastName = 'Test1';
        acc1.FirstName = 'Account1';
        acc1.PersonEmail = 'dummy1@email.com';
        acc1.RecordTypeId = accountRecordTypeId;
        Insert acc1;
        System.debug('Test Account inserted '+acc1);
        
        Case ca = new Case();
        ca.Subject = 'Test Case1';
        ca.AccountId = acc1.Id;
        insert ca;
        String uuid = '5b9f67c1-9b06-4d55-8e07-3b44937f4a7';
        
        B2C_MyPhilipsAssets.B2C_360AccountSearch accSearchWrapper = new B2C_MyPhilipsAssets.B2C_360AccountSearch();
            List<B2C_MyPhilipsAssets.B2C_360AccountSearch> accList = new List<B2C_MyPhilipsAssets.B2C_360AccountSearch>();

        	B2C_MyPhilipsAssets.uuid = '5b9f67c1-9b06-4d55-8e07-3b44937f4a7';
        	accSearchWrapper.uuid360 = '5b9f67c1-9b06-4d55-8e07-3b44937f4a7';
            accSearchWrapper.mobile360 = '52-3456789014';
            accSearchWrapper.givenname360 ='name';
            accSearchWrapper.LastName360 = 'last1';
            accSearchWrapper.gender360 ='Male';
            accSearchWrapper.email360 = 'dummy1@email.com';
            accSearchWrapper.city360= 'pune';
            accSearchWrapper.primaryAddress1360 = 'address';
            accSearchWrapper.zip360 = '411057';
            accSearchWrapper.givenname360 ='gvnname';
            accSearchWrapper.state360 = 'Karnataka';
            accSearchWrapper.country360 = 'IN';
        	accSearchWrapper.lastlogin360 = 'last login';
            accSearchWrapper.FullName360 = 'last name';
            accSearchWrapper.primaryAddress2360 = 'primaryAddress2360';
            accSearchWrapper.primaryAddress3360 = 'primaryAddress3360';
            accSearchWrapper.receiveMarketingEmail360 = '';
            accSearchWrapper.receiveMarketingEmailStatus360 = false;
        	accList.add(accSearchWrapper);
        
        test.startTest();
        	B2C_MyPhilipsAssets.updateSFAccount(accList, uuid, null, null,ca.Id,'Case');
        test.stopTest();
        
    }
    
    @isTest
    public static void JanrainAccountCacheCtrl_Test(){
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account acc1 = new Account();
        acc1.LastName = 'Test1';
        acc1.FirstName = 'Account1';
        acc1.PersonEmail = 'dummy1@email.com';
        acc1.RecordTypeId = accountRecordTypeId;
        Insert acc1;
        System.debug('Test Account inserted '+acc1);
        
        Case ca = new Case();
        ca.Subject = 'Test Case1';
        ca.AccountId = acc1.Id;
        insert ca;
        String jainrainResponse = '{"result_count":1,"results":[{"lastModifiedDate":null,"providerMergedLast":null,"preferredLanguage":"en","post_login_confirmation":[],"streamiumServicesTCAgreed":null,"birthday":"1990-04-14","consumerPoints":null,"batchId":null,"familyName":"Lall","friends":[],"weddingDate":null,"interestStreamiumSurveys":null,"interestAvent":null,"lastModifiedSource":"web","catalogLocaleItem":"en_GB_CONSUMER","receiveMarketingEmail":false,"familyId":null,"children":[],"consumerInterests":[],"profiles":[],"legacyID":null,"id":16148235,"deactivatedAccount":null,"avmTCAgreed":null,"interestCommunications":null,"campaigns":[],"badgeVillePlayerIDs":[],"nettvTCAgreed":true,"visitedMicroSites":[{"microSiteID":"81145","id":16148237,"timestamp":"2014-08-01 09:27:17 +0000"},{"microSiteID":"81145","id":16149126,"timestamp":"2014-08-01 11:09:28 +0000"},{"microSiteID":"81145","id":16149250,"timestamp":"2014-08-01 09:27:41 +0000"},{"microSiteID":"81145","id":16149252,"timestamp":"2014-08-01 09:27:43 +0000"}],"middleName":null,"familyRole":null,"emailVerified":"2014-08-01 09:27:28.647891 +0000","primaryAddress":{"company":null,"address2":"","zipPlus4":null,"city":"Eindhoven","state":"Nitherlands ","address1":"24 Jan ","houseNumber":"24 E ","phone":null,"dayTimePhoneNumber":null,"zip":"5656 EE","mobile":null,"country":"NL","address3":""},"gender":"male","lastUpdated":"2014-08-01 11:10:34.647416 +0000","password":{"value":"$2a$04$yuAZhY7jOIoHkzg/B3sqseTS8JSt.vKx03jQG2AHbY5pbk3KEkaam","type":"password-bcrypt"},"roles":[{"id":16148236,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:17 +0000","verifier":null},{"id":16149125,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 11:09:28 +0000","verifier":null},{"id":16149249,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:41 +0000","verifier":null},{"id":16149251,"role":"consumer","expiryDate":null,"role_assigned":"2014-08-01 09:27:43 +0000","verifier":null}],"wishList":null,"photos":[],"email":"partner.abhik.lall@philips.com","givenName":"Abhik","nettvTermsAgreedDate":"2014-08-01 09:28:13 +0000","currentLocation":null,"lastLogin":"2014-08-01 11:09:28 +0000","interestPromotions":null,"ssn":null,"NRIC":null,"interestCampaigns":null,"interestSurveys":null,"avmTermsAgreedDate":null,"interestWULsounds":null,"interestCategories":null,"created":"2014-08-01 09:27:17.015277 +0000","interestStreamiumUpgrades":null,"nickName":null,"CPF":null,"displayName":null,"uuid":"1b9f67c1-9b06-4d55-8e07-3b44937f4d7b","olderThanAgeLimit":null,"aboutMe":null,"salutation":null,"display":null,"statuses":[],"maritalStatus":null}],"stat":"ok"}';
        test.startTest();
        	B2C_MyPhilipsAssets.JanrainAccountCacheCtrl(ca.id);
        	B2C_MyPhilipsAssets.syncSFAccount(jainrainResponse, 'true', acc1.id);
        test.stopTest();
    }
    
    
   }