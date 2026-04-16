/**
@Classname :       B2C_SetAmbassadorOnCaseServiceTest
@Description :     This test class is written to cover B2C_SetAmbassadorOnCaseService. 
@Author:           Anurag Singh
@Last Modified:    02/04/2015
**/
@isTest(SeeAllData=false)
public class B2C_SetAmbassadorOnCaseServiceTest{
    static TestMethod void B2C_SetAmbassadorOnCaseServiceTest(){
    User runasUser = B2C_OneContact_TestDataUtility.getUser();
    list<case> caseList = B2C_OneContact_TestDataUtility.getCaseList();
       System.RunAs(runasUser) {

            test.startTest();
            insert caselist;
            caselist =[Select Id,Ambassador__c,CreatedbyId from case limit 10];
            for(case verificationVar:caselist ) {
            System.assertEquals(verificationVar.Ambassador__c,runasUser.Id);          
            }
        test.stopTest();
        }
    } 
}