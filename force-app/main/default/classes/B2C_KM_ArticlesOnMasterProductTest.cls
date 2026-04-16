/**
@Classname :       B2C_KM_ArticlesOnMasterProductTest
@Description :     This class is written to cover B2C_KM_ArticlesOnMasterProductController class code.
@Author:           Piyush Sharma - November 8, 2022
@Modified:         NA
**/
@isTest
public class B2C_KM_ArticlesOnMasterProductTest {

    @isTest
    static void test_GetArticlesOfMasterProduct() {

        User testUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        System.runAs(testUser) {
            // Create Master Product
            Master_Product__c mp = new Master_Product__c(
                Name = 'HD4462/28'
            );
            insert mp;

            Test.startTest();

            // Call Controller Method
            Map<String, List<sObject>> result =
                B2C_KM_ArticlesOnMasterProductController.GetArticlesOfMasterProduct(mp.Id);

            Test.stopTest();

            // Assertions for Coverage + Validity
            System.assertNotEquals(null, result);
            System.assert(result.containsKey('articles'));
            System.assert(result.containsKey('headers'));
        }
    }
}