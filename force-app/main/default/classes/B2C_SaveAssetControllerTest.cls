@isTest(SeeAllData=false)
public class B2C_SaveAssetControllerTest{
    static TestMethod void B2C_Save_Asset_Method_Test(){
        Account personAccount = new Account();
         
        PageReference assetRef = Page.B2C_AssetSave;
        Test.setCurrentPage(assetRef);
         
        Product2 productDetails = new Product2();
        Asset assetToinsert = new Asset();
        productDetails = B2C_TestDataUtility.getProduct();
        personAccount = B2C_TestDataUtility.getPersonAccount();
        
        test.startTest();
        insert productDetails;
        insert personAccount;
       
        B2C_SaveAssetController controller = new B2C_SaveAssetController(new ApexPages.StandardController(assetToinsert));
        controller.asset.Product2Id= productDetails.Id;
        controller.asset.AccountId= personAccount.Id;
        controller.B2C_Save_Asset_Method();
        test.stopTest();
    }
}