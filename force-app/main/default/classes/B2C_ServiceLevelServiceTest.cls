/**
@Classname :       B2C_ServiceLevelServiceTest
@Description :     This test class is written to cover updateServiceLevel(). 
@Author:           Sandip Padekar
@Last Modified:    09/16/2014
@Last Modified: Nandan S on 2023 Nov Release, US-2718628 Moved the code of the main class to the B2C_CheckWhiteMailActivityAddressService.taskTriggerHelper to fix too many SOQL queries. 
**/

@isTest(SeeAllData=false)
public class B2C_ServiceLevelServiceTest{
    static TestMethod void codeCoverage() {
        String demo;
        demo = B2C_ServiceLevelService.cseDescribe;
    }    
}