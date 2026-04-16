/**
@Classname :       B2C_WebToCaseController
@Description :     This test class is written to cover B2C_WebToCaseController. 
@Author:           Vishal Kashyap
@Last Modified:    5/28/2013
**/

@isTest(SeeAllData=false)
public class B2C_Email2CaseServiceTest{
    
    /**
    @Description: Coverage method to Email2CaseHandler.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void Email2CaseHandlerTest() {
        Account personAccount = new Account();
        List<Case> caseToInsertList = new List<Case>();
        personAccount = B2C_TestDataUtility.getPersonAccount();
        test.startTest();
            personAccount.LastName = 'Test';
        	personAccount.PersonEmail='alh@hi.com';
            insert personAccount;
            caseToInsertList = B2C_TestDataUtility.getCaseData(personAccount.ID, personAccount.PersonEmail);
            insert caseToInsertList;
            personAccount.PersonEmail='alh@hi.com';
            update personAccount;
            
            //B2C_Email2CaseService.Email2CaseHandler(caseToInsertList);
        test.stopTest();
    }
}