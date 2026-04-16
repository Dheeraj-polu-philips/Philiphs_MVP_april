/*===================================================================================
* Class :           WC_ReimbursementController_Test
* Author :          Sanjay  Jangid
* Version :         1.0
* Description :     Test class for WC WC_ReimbursementController Controller.
* Created Date :    24 March 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________

==================================================================================*/

@isTest
public class WC_ReimbursementController_Test {
    @isTest
    public static void getFieldLabel_test(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            map<string,string> apiToLabel = WC_ReimbursementController.getFieldLabel();
            system.debug('apiToLabel:'+apiToLabel);
            Assert.areEqual('Rejected',apiToLabel.get('WC_Rejected__c'),'Map contains Rejected field');
            Test.StopTest();
        }
    }
    @isTest
    public static void getReportingOrgTest(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            WC_ReimbursementController.getReportingOrg(); 
            Map<String,String> mapLabels = WC_ReimbursementController.getColoumnLabel();
            Assert.isTrue(!mapLabels.isEmpty());
            Test.StopTest();
        }
    }
    @isTest
    public static void getClaims_test(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            Map<String,String> inputMap = new Map<String,String>();
            inputMap.put('POSTARTD',String.valueOf(System.Today()-1));
            inputMap.put('POENDD',String.valueOf(System.Today()));
            Assert.isTrue(!inputMap.isEmpty());
            WC_ReimbursementController.getClaims(inputMap);
            Test.StopTest();
        }
    }
}