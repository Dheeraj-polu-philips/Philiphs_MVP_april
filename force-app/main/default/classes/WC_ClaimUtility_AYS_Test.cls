/**
* @description This class is used to unit test for WC_ClaimUtility_AYS class.
*/
@isTest
public class WC_ClaimUtility_AYS_Test {
    /**
* @description This method to test fetchShipto method of WC_ClaimUtility_AYS class.
*/
    @isTest
    static void testFetchShipto() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        test.starttest();
        WC_ClaimUtility_AYS.fetchShipto();
        test.stoptest();
        }
    }
}