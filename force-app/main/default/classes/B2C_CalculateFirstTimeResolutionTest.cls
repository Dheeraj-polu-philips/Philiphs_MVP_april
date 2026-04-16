/**
@Classname :       B2C_CalculateFirstTimeResolutionServiceTest
@Description :     This test class is written to cover B2C_CalculateFirstTimeResolutionService. 
@Author:           Vishal Kashyap
@Last Modified:    5/28/2013
**/

@isTest(SeeAllData=false)
public class B2C_CalculateFirstTimeResolutionTest{
    
    /**
    @Description: Coverage method to calculateFTR.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void calculateFTRTest() {

        List<Case> caseToInsertList = new List<Case>();
        List<Task> taskToCaseList = new List<Task>();
        caseToInsertList.add(B2C_TestDataUtility.getClosedCaseData());
        test.startTest();
            insert caseToInsertList;
            taskToCaseList = B2C_TestDataUtility.getEmailTaskData(caseToInsertList[0].ID);
            insert taskToCaseList;
            update caseToInsertList;
            B2C_CalculateFirstTimeResolutionService.calculateFTR(caseToInsertList);
        test.stopTest();
    }
}