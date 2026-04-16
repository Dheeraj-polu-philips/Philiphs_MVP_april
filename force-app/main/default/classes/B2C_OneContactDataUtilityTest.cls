/**
@Classname :       B2C_OneContactDataUtilityTest
@Description :     This test class is written to cover B2C_OneContactTestDataUtility. 
@Author:           Anurag Singh
@Last Modified:    02/04/2015
**/
@isTest(SeeAllData=false)
public class B2C_OneContactDataUtilityTest{
    static TestMethod void B2C_OneContactDataUtilityTest(){
    test.startTest();
    B2C_OneContact_TestDataUtility.getCaseList(); 
    B2C_OneContact_TestDataUtility.getAccountList(); 
    B2C_OneContact_TestDataUtility.getProductList(); 
    B2C_OneContact_TestDataUtility.getCustomSettingList(); 
    B2C_OneContact_TestDataUtility.getAmbassadorCaseList(B2C_OneContact_TestDataUtility.getAccountList(),B2C_OneContact_TestDataUtility.getProductList()); 
    B2C_OneContact_TestDataUtility.getUser(); 
    B2C_OneContact_TestDataUtility.getintegrationUser();
    test.stopTest();
    
    }

}