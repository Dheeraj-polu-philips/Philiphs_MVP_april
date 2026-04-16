/**  ===================================================================================
* @Class :           WC_ErrorLoggerClassTest 
* @Author :          Mayank Agarwal
* @Version :         1.0
* @description :     This test class is used for WC_ErrorLoggerClass .
* @Created Date :    07-July-2025
* @Iteration :       1
* @Date Modified             Modified By             Description of the update
________________________________________________________________________________
07-July-2025               LTIMindtree             First version (MVP 1.0)
================================================================================== */
@isTest
public class WC_ErrorLoggerClassTest {
    /**
* @description: Setuptest data for Account WC_ErrorLoggerClass class
*/
    static testMethod void testWithAllValues() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        Test.StartTest();
        System.assertEquals(testuser!=null, true);
        WC_ErrorLoggerClass.ErrorLog errorLog= new WC_ErrorLoggerClass.ErrorLog();
        errorLog.direction = 'Inbound';
        errorLog.errorDescription = 'Test Error Log';
        errorLog.errorStatus = 'New';
        errorLog.externalSystem = 'Test System';
        errorLog.messageBody = '<p:Asset xsi:type="p:Asset" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:p="urn:sobject.enterprise.soap.sforce.com"> <p:AccountId>001m000000ALbVY</p:AccountId> <p:Asset_External_Id__c>2348Q09q29m8329598</p:Asset_External_Id__c> <p:Device_Id__c>3214</p:Device_Id__c> <p:Event_Code__c>MD002</p:Event_Code__c> <p:Model_Type__c>6700</p:Model_Type__c> <p:Reporting_Model_Type__c>6700</p:Reporting_Model_Type__c> <p:SerialNumber>1234567898</p:SerialNumber> <p:Source_System__c>DM</p:Source_System__c></p:Asset>';
        WC_ErrorLoggerClass.addErrorLog(errorLog);
        WC_ErrorLoggerClass.createErrorLog('WCMS','Inbound','Error',null,'ABC',null,'BulkUpload');
        WC_ErrorLoggerClass.createErrorLogFileImport('EACEM','Null',null,'EACEM Issue','Bul Upload');
        Test.StopTest();
        }
    }
    /**
* @description: testmethod for WC_ErrorLoggerClass class
*/
    static testMethod void testWithNoValues() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        Test.StartTest();
		 System.assertEquals(testuser!=null, true);
        WC_ErrorLoggerClass.ErrorLog errorLog= new WC_ErrorLoggerClass.ErrorLog();
        WC_ErrorLoggerClass.addErrorLog(errorLog);
        Test.StopTest();
        }
    }
}