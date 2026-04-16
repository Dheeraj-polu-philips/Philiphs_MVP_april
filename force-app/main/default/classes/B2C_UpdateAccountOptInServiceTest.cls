/**
@Classname :       B2C_UpdateAccountOptInServiceTest
@Description :     This test class is written to cover B2C_UpdateAccountOptInService. 
@Author:           Anurag Singh
@Last Modified:    04/01/2015
**/
@isTest(SeeAllData=false)
public class B2C_UpdateAccountOptInServiceTest {
    static TestMethod void B2C_UpdateAccountOptInServiceTest(){
    List<Account> newAccountList=B2C_OneContact_TestDataUtility.getAccountList();
    Insert newAccountList;
    list<case> caseList = B2C_OneContact_TestDataUtility.getCaseList();
    for(integer loopvar=0;loopvar<=caseList.size();loopvar++){
        if(loopvar==0) {
        caseList[loopvar].AccountId=newAccountList[0].Id;
        }else If(loopvar==1) {
        caseList[loopvar].AccountId=newAccountList[1].Id;
        }
        //else if(loopvar>10&& loopvar<=15) {
        //caseList[loopvar].AccountId=newAccountList[2].Id;
        //}else if(loopvar>15&& loopvar<=20) {
       // caseList[loopvar].AccountId=newAccountList[3].Id;
        //}
    }
    
    insert caseList;
    List<Task> callTasksList =B2c_OneContact_TestDataUtility.getTaskList();
    insert  callTasksList;
    callTasksList=B2c_OneContact_TestDataUtility.getUpdatedTaskList(callTasksList,caseList);
    Test.startTest();
    Update callTasksList;    
    Test.stopTest();
    }
}