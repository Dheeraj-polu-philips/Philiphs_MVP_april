/**
@Classname :       B2C_JanRainDataTest
@Description :     This test class is written to cover B2C_B2C_JanRainData. 
@Author:           Neha Garg
@Last Modified:    09/04/2014
**/

@isTest(SeeAllData=false)
public class  B2C_JanRainDataTest{
    static TestMethod void getgetJanrainConsumerDataTest(){
        
        System.runAs(new User(Id = UserInfo.getUserId())){
            B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
            if(mycs == null) { 
                mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
                mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
                mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
                mycs.B2C_URL__c= 'https://philips.dev.janraincapture.com/entity.find?type_name=user';
                insert mycs;
            }
            test.startTest(); 
            Case caseJanRain = B2C_TestDataUtility.getCasejanRain();
            Product2 productJanRain = B2C_TestDataUtility.getProductjanRain();
            insert caseJanRain ;  
            insert productJanRain;    
            B2C_JanRainData.getJanrainConsumerData('TestNull@mail.com','jack','jill');
            test.stopTest();
        }
    }
    static TestMethod void getgetJanrainConsTest(){
        System.runAs(new User(Id = UserInfo.getUserId())){
            B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
            if(mycs == null) { 
                mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
                mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
                mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
                mycs.B2C_URL__c= 'https://philips.dev.janraincapture.com/entity.find?type_name=user';
                insert mycs;
            }
            test.startTest(); 
            Case caseJanRain = B2C_TestDataUtility.getCasejanRain();
            Product2 productJanRain = B2C_TestDataUtility.getProductjanRain();
            insert caseJanRain ;  
            insert productJanRain;    
            B2C_JanRainData.getJanrainConsumerData('jack.jill@philips.com','jack','jill');
            test.stopTest();
        }
    }
    
    @isTest
    static void testInsertJanrainProducts() {
        System.runAs(new User(Id = UserInfo.getUserId())){
            Account acc = new Account(FirstName='Test', LastName='User', PersonEmail='testuser@example.com');
            insert acc;
            List<Account> accList = new List<Account>{acc};
                
                Product2 prod = new Product2(Name='TP001', ProductCode='TP001',Product_Country__c ='GB',Locale__c ='en_GB' );
            insert prod;
            // Prepare a product wrapper with productmodelNumber
            B2C_JanrainProductDataWrapper prodWrapper = new B2C_JanrainProductDataWrapper();
            prodWrapper.productmodelNumber = 'TP001'; 
            prodWrapper.purchaseDate = '2024-08-31';
            prodWrapper.contractNumber = 'C123';
            prodWrapper.warrantyInMonths = '12';
            prodWrapper.productSerialNumber = 'SN123';
            prodWrapper.registrationDate = '2024-08-31';
            prodWrapper.warrantyEndDate = '2025-08-31';
            prodWrapper.extendedWarranty = true;
            prodWrapper.UUID = 'uuid-123';
            prodWrapper.productCatalogLocaleId = 'en_GB';
            
            // Set static list
            B2C_JanRainData.consumerProductsList = new List<B2C_JanrainProductDataWrapper>{prodWrapper};
                
                Map<String, Object> prodMap = new Map<String, Object>();
            prodMap.put('productmodelNumber', 'TP001');
            B2C_JanRainData.productModelNumberMap = new Map<String, Object>{'TP001' => prodMap};
              
            Test.startTest();
            Map<String, String> mockProductNameCountryMap = new Map<String, String>{'TP001' => 'fakeProduct2Id'};
            System.debug(mockProductNameCountryMap);
            B2C_JanRainData.insertJanrainProducts(accList);
            Test.stopTest();
        }
    }
    
    @isTest
    static void getProductsTest(){
        System.runAs(new User(Id = UserInfo.getUserId())){
            String dateValue = '2022-10-11';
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
            
            WC_ProofOfPurchaseCallout.AssetWrapper wrapper = new WC_ProofOfPurchaseCallout.AssetWrapper();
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
            wrapper.productCatalogLocaleId = 'en_US';
            B2C_JanRainData.assetWrapper = wrapper;
            Test.startTest();   
            B2C_JanRainData.getJanrainProductsData('1b9f67c1-9b06-4d55-8e07-3b44937f4d9');
            Test.stopTest();
        }
    }
    
    
}