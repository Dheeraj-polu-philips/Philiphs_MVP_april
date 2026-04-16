/**
@Classname :       B2C_DLWeb2CaseServiceTest
@Description :     This test class is written to cover  B2C_DLWebToCaseService. 
@Author:           Anurag Singh
@Last Modified:    01/19/2105
**/

@isTest(SeeAllData=false)
public class B2C_DLWeb2CaseServiceTest{
    
    /**
    @Description: Coverage method to submit.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void DL_Web2CaseServiceHandlerTest() {
        List<Case> testCaseListMatch = new List<Case>();
        List<Case> testCaseListNoMatch = new List<Case>();
        list<B2C_WebToCaseSetting__c> B2C_WebToCaseSetting =B2C_TestDataUtility.getB2C_DLWebToCaseSetting();
        List<Account> personAccountList = new List<Account>();
        B2C_TestDataUtility.insertAccount_DL_Match();
        test.startTest();  
            
            testCaseListMatch = B2C_TestDataUtility.getCaseDataDirectLife();
            insert testCaseListMatch[0];
            insert testCaseListMatch[9];
       
        test.stopTest();
    }
}