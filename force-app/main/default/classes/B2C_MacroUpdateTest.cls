/**
@Triggername :   B2C_MacroUpdateTest
@Description :   This class covers B2C_MacroUpdate
@Author:         Anjali Shukla
@Last Modified:  05/10/2018
@Last Modified: Nandan S on 2023 Nov Release, US-2718628 Moved the code of the Method  check_TaskAutomatedActivityTrue to the B2C_CheckWhiteMailActivityAddressService.taskTriggerHelper to fix too many SOQL queries. 

**/
@isTest(seeAlldata=false)
public class B2C_MacroUpdateTest {
     static TestMethod void getMacroRecordTest() {
         Macro m= new Macro();
         Case c = new Case();
         Task t = new Task();
         
         List<Task> taskList = new List<Task>();
         
         c = B2C_TestDataUtility.getCaseForTask();
         insert c;
         
         t = B2C_TestDataUtility.getTaskForMacro(c);
         insert t;
         taskList.add(t);
         
         List<Task> tskList = B2C_TestDataUtility.getTaskFoAutoActivity(c);
         
         m.Name = 'TestMacro123';
         m.Run_Count__c = null;
         insert m;
         test.startTest();
         B2C_MacroUpdate.updateMacroCounter(taskList);
         system.assertNotEquals(m.Name,'','Name should not be blank');
         test.stopTest();
    
     }
 
}