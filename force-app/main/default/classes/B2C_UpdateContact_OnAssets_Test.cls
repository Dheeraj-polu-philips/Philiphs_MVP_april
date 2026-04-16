/*=========================================================================================================================================================================
*Class        :  B2C_UpdateContact_OnAssets_Test
*Author           :  Abhinaba Poddar
*Version      :   1.0
*Description      :  US1116617 - This class is written to validate the classes: B2C_UpdateContact_OnAssets_1 & B2C_UpdateContact_OnAssets_2
*Created Date     :  08-Feb-2021
===========================================================================================================================================================================*/

@isTest
private class B2C_UpdateContact_OnAssets_Test {
    @testSetup 
    static void setup() {
        Test.startTest();
		List<Asset> assetList = new List<Asset>();
        Account accountTest = new Account();
		Product2 testProduct = new Product2(Name='TestProduct1');
        
		Id accRecTyp = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        accountTest.FirstName='Testname';
		accountTest.LastName='Lastname';
        accountTest.RecordTypeId=accRecTyp; 
 		accountTest.Inactive__c=False;
        accountTest.Billing_Street__c='Teststreetc';
        accountTest.BillingStreet='Teststreet';
        accountTest.Billing_House_Number__c='1234';
        accountTest.BillingCity='Testcity';
        accountTest.BillingStateCode='BR';
        accountTest.Billing_Township_Borough_Municipality__c='Testtownship';
        accountTest.PersonHomePhone='1234567890';
        accountTest.Other_Email__c='Testemail@test.com';
        accountTest.BillingPostalCode='123456';
        accountTest.BillingCountry='India';
        accountTest.BillingCountryCode='IN';
        accountTest.Legacy_Id__c = '112144';        
   
        insert accountTest;
        insert testProduct;
        
        asset newAsset;
        for(integer i=0;i< 5;i++) {
            newAsset = new Asset();
            newAsset.Name='Test'+i;
            newAsset.AccountId=accountTest.Id;
            newAsset.Product2Id=testProduct.Id;
            assetList.add(newAsset);
        }		
        insert assetList;
        
		assetList[0].Status = 'Pending Install';
		assetList[1].Status = 'Active';
		assetList[2].Status = 'Pending Swap';
		assetList[3].Status = 'Pending Return';
		assetList[4].Status = 'Deactive';
        update assetList;
        
        assetList[4].Auxillary_Status__c = 'Lost';
        update assetList;
        Test.stopTest();
    }
  
    static testmethod void test() {
		Id accRecTyp = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();        
        Test.startTest();
        B2C_UpdateContact_On_Assets_1 AssetUpdateBatch = new B2C_UpdateContact_On_Assets_1();
        Id batchId = Database.executeBatch(AssetUpdateBatch);
        Test.stopTest();
        System.assertEquals(1, [Select Count() From Asset Where Account.RecordTypeId =:accRecTyp and (ContactId = '' or ContactId = null)]);
    }
    
}