/**
@Classname :       B2C_ActivityDAOTest
@Description :     This test class is written to cover B2C_CalculateFirstTimeResolutionService. 
@Author:           Vishal Kashyap
@Last Modified:    5/28/2013
**/

@isTest(SeeAllData=false)
public class B2C_ActivityDAOTest{
    
    /**
    @Description: Cover getTaskRelatedToWhatID method.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void calculateFTRTest() {

        List<Case> caseToInsertList = new List<Case>();
        List<Task> taskToCaseList = new List<Task>();
        Set<ID> whatIDSet = new Set<ID>();
        caseToInsertList.add(B2C_TestDataUtility.getClosedCaseData());
        test.startTest();
            insert caseToInsertList;
            taskToCaseList = B2C_TestDataUtility.getEmailTaskData(caseToInsertList[0].ID);
            insert taskToCaseList;
            whatIDSet.add(caseToInsertList[0].ID);
            B2C_ActivityDAO.getTaskRelatedToWhatID(whatIDSet);
             /*Aarti J : As per the clayton code review comments, commenting below hardcoded id, as these lines are not needed in the test class.
            No additional functionality is covered in below lines which will add/change the code coverage*/
            //whatIDSet.add('01pg00000001Cgc');
            //B2C_ActivityDAO.getTaskRelatedToWhatID(whatIDSet);
            //whatIDSet.add('01pg00000001Cgc');
            //B2C_ActivityDAO.getTaskRelatedToWhatID(whatIDSet);
        
        B2C_ActivityDAO.insertTaskList(taskToCaseList);
                B2C_ActivityDAO.queryOpenActivitiesList(whatIDSet);
        B2C_ActivityDAO.insertFraudConsumerTasks(taskToCaseList);
        B2C_ActivityDAO.insertTaskforSMSOpenMarket(taskToCaseList[0]);
        test.stopTest();
    }
}