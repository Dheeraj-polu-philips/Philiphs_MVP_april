/**
@Classname :       B2C_CheckWhiteMailActivityAddressServiceTest
@Description :     This test class is written to cover B2C_CheckWhiteMailActivityAddressService. 
@Author:           Anurag Singh
@Last Modified:    07/21/2014
@last Modified:  Nandan S on 2023 Nov Release (US2718628: PIL : Technical Debt - Fix too many SOQL queries Made)
**/

@isTest(SeeAllData=false)
public class B2C_CheckWhiteMailActivityServiceTest {
    
    static TestMethod void sendTaskInsertToCaseTest() {
        List<Case> caseToInsertList = new List<Case>();
        List<Task> taskToCaseList = new List<Task>();            
        caseToInsertList.add(new Case(Origin='Email', Status='Close', Priority='Medium'));
        test.startTest();
        insert caseToInsertList;
        taskToCaseList = B2C_TestDataUtility.getEmailTaskData(caseToInsertList[0].ID);
        taskToCaseList[0].Status = 'Completed';
        taskToCaseList[0].Priority='Low';
        taskToCaseList[0].Description='Test';
        taskToCaseList[0].Subject = 'Email:';
        taskToCaseList[0].Description='Attachment: ChatTranscript_';
        taskToCaseList[0].Type='Email Outbound';
        taskToCaseList[1].SoundBiteCampaignId__c = 'Demo1';
        taskToCaseList[1].Subject = '2 Days Waiting Reminder Email Outbound';
        taskToCaseList[1].SoundBiteCampaignId__c = 'Demo2';
        insert taskToCaseList;
        B2C_CheckWhiteMailActivityAddressService.taskTriggerHelper(taskToCaseList, true, false);
        test.stopTest();
    }
    
    static TestMethod void sendTaskUpdateToCaseTest() {
        
        List<Case> caseToInsertList = new List<Case>();
        List<Task> taskToCaseList = new List<Task>();
        caseToInsertList.add(B2C_TestDataUtility.getClosedCaseData());
        task taskData = new task();
        test.startTest();
        insert caseToInsertList;
        taskToCaseList = B2C_TestDataUtility.getEmailTaskData(caseToInsertList[0].ID);
        insert taskToCaseList;
        taskData = taskToCaseList[0];
        taskToCaseList = new List<Task>();
        taskToCaseList.add(taskData);
        B2C_CheckWhiteMailActivityAddressService.taskTriggerHelper(taskToCaseList, true, false);
        test.stopTest();
    }
    
    static TestMethod void taskOnCaseMethodTest() {
        
        List<Case> caseToInsertList = new List<Case>();
        List<Task> taskToCaseList = new List<Task>();
        caseToInsertList.add(B2C_TestDataUtility.getClosedCaseData());
        task taskData = new task();
        test.startTest();
        insert caseToInsertList;
        taskToCaseList = B2C_TestDataUtility.getEmailTaskData(caseToInsertList[0].ID);
        insert taskToCaseList;
        taskData = taskToCaseList[0];
        taskToCaseList = new List<Task>();
        taskToCaseList.add(taskData);
        B2C_CheckWhiteMailActivityAddressService.taskTriggerHelper(taskToCaseList, false, true);
        test.stopTest();
    }
}