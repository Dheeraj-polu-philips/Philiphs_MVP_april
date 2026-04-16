/**
@Classname :       B2C_TaskTriggerTest
@Description :     This test class is written to cover B2C_TaskTrigger. 
@Author:           Vishal Kashyap
@Last Modified:    8/7/2017 (Sujit)
@ Updated for US258633  implementation of entitlement process email SLA for countries contd plus changes - Adding a automated Task
**/

@isTest(SeeAllData=false)
public class B2C_TaskTriggerTest{
    
    /**
    @Description: Covers BeforeUpdate/BeforeInsert/AfterUpdate/AfterInsert/BeforeDelete/AfterDelete trigger.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void invokeBeforeUpdate() {

        List<Task> taskToUpdateList = new List<Task>();
        List<Case> caseToUpdateList = new List<Case>();
        caseToUpdateList = B2C_TestDataUtility.getCaseData();
        test.startTest();
            //insert caseToUpdateList;
            taskToUpdateList  = B2C_TestDataUtility.getTaskData(caseToUpdateList);
            if(taskToUpdateList.size() > 0){
                taskToUpdateList[0].Subject = '2 Days Waiting Reminder Email Outbound';
            }
            insert taskToUpdateList;
            update taskToUpdateList;
            delete taskToUpdateList;
        test.stopTest();
    }
    
}