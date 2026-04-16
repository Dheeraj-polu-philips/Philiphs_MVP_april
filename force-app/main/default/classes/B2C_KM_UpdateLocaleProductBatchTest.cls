/**
@Classname :       B2C_KM_UpdateLocaleProductBatchTest 
@Description :     This class is written to update selflookups on the product2 object after they are inserted or updated by informatica
@Author:           Anurag Singh NS
@Last Modified:    02/26/2016
**/
@isTest(seeAlldata=false)
private class B2C_KM_UpdateLocaleProductBatchTest {
    @testsetup
    Public static void setupTestData() {
        List<product2> localeProductList=Test.loadData(product2.sObjectType,'LocaleProductData');      
    }
    @isTest static void B2C_KM_UpdateLocaleProductBatchTest() {
       Test.startTest();
       B2C_KM_UpdateLocaleProductRefrencesBatch batchinstance = new B2C_KM_UpdateLocaleProductRefrencesBatch();
       Database.executeBatch(batchinstance,2000);
       list<product2> updatedProductList=[select id,ProductReference1__c,ProductReference2__c from product2 where ProductIdPFS__c='1'];
       Database.executeBatch(batchinstance,2000);
       list<product2> blankLookupProductList=[select id,ProductReference1__c,ProductReference2__c from product2 where ProductIdPFS__c='1'];
       system.assertequals(updatedProductList[0].ProductReference1__c,null);
       B2C_KM_UpdateLocaleProductSchedulable sh1 = new B2C_KM_UpdateLocaleProductSchedulable();
       String sch = '0 0 23 * * ?'; system.schedule('Test Locale Product Check', sch, sh1); 
       Test.stopTest();
    }
}