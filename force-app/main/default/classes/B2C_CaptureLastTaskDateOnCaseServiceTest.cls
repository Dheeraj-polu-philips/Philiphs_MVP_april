/**
@Classname :       B2C_CaptureLastTaskDateOnCaseServiceTest
@Description :     This test class is written to cover B2C_CaptureLastTaskDateOnCaseService. 
@Author:           Vishal Kashyap
@Last Modified:    6/19/2013
@Last Modified: Nandan S on 2023 Nov Release, US-2718628 Moved the code of the main class to the B2C_CheckWhiteMailActivityAddressService.taskTriggerHelper to fix too many SOQL queries. 
**/

@isTest(SeeAllData=false)
public class B2C_CaptureLastTaskDateOnCaseServiceTest{
    static TestMethod void codeCoverage() {
        String demo;
        demo = B2C_CaptureLastTaskDateOnCaseService.cseDescribe;
    }    
}