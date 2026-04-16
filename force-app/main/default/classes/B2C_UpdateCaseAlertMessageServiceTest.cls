/**
@Classname :       B2C_UpdateCaseAlertMessageServiceTest
@Description :     This test class is written to cover B2C_UpdateCaseAlertMessageService. 
@Author:           Anurag Singh
@Last Modified:    3/27/2017
@Last Modified By: Sujit
**/
@isTest(SeeAllData=false)
public class B2C_UpdateCaseAlertMessageServiceTest{
    static TestMethod void B2C_Update_Alert_Message_Test(){
     
    Account personAccount=B2C_TestDataUtility.getPersonAccount(); 
    insert personAccount;
    
    list<product2> productList =B2C_TestDataUtility.getProductList(); 
    insert productList;
    
    list<Asset> assetList =B2C_TestDataUtility.getAssetList(personAccount,productList);
     insert assetList; 
   test.startTest();
    //modify test coverage
     List<B2C_WebToCaseSetting__c> webToCaseSettingsList = new list<B2C_WebToCaseSetting__c>();
     webToCaseSettingsList=B2C_TestDataUtility.getB2C_WebToCaseCustomSetting();
     insert webToCaseSettingsList;
     
        
    list<case> caseList =B2C_TestDataUtility.getCaseList(assetList ,productList);
       insert caselist;
    
   /* list<task> taskToInsertList =B2C_TestDataUtility.getTaskData(caseList);
        insert taskToInsertList;*/
      test.stopTest();         
        B2C_UpdateCaseAlertMessageService.insertCaseAlertMessage(caselist,caselist,true,true);
	      
    }
}