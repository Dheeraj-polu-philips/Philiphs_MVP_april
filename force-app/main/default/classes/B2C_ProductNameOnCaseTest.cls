/**
@Classname :       B2C_ProductNameOnCase
@Description :     This test class is written to cover B2C_ProductNameOnCase. 
@Author:           Neha Garg
@Last Modified:    06/03/2014
**/

@isTest(SeeAllData=false)
public class B2C_ProductNameOnCaseTest{
    
    /**
    @Description: Coverage method to Email2CaseHandler.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void productNameOnCaseFromAssetTest() {
        Account personAccount = new Account();
        Product2 productDetails = new Product2();
        Asset assetToinsert = new Asset();
        List<Case> caseToInsert = new List<Case>();
        productDetails = B2C_TestDataUtility.getProduct();
        personAccount = B2C_TestDataUtility.getPersonAccount();
        MAG_Product_Category_Mapping__c magCode = new MAG_Product_Category_Mapping__c();
        magCode.Product_Group__c = 'Espresso';
        magCode.MAG_Code__c = 'E38';
        insert magCode;
        productDetails.Main_Article_Group_Code__c = 'E38';
        insert productDetails;
        insert personAccount;
        assetToinsert = B2C_TestDataUtility.getAssetData(personAccount.ID,productDetails.ID);
        insert assetToinsert;
        caseToInsert = B2C_TestDataUtility.getCaseDataForProduct(assetToinsert);
        insert caseToInsert;
        test.startTest();
        B2C_ProductNameOnCase.productNameOnCaseFromAsset(caseToInsert);
        test.stopTest();
    }
}