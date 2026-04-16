/** * File Name: B2C_DeviceMasterErrorHandlingUtility
* Description : Test Class for B2C_ErrorLoggerClassTest
* Copyright : Wipro Ltd. 
* * @author : Sujit Nirkhe
* Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
5.5     03/28/2016  Sujit Nirkhe        
* */
@isTest
public class B2C_ErrorLoggerClassTest {

    static testMethod void testWithAllValues() {
        B2C_ErrorLoggerClass.ErrorLog errorLog= new B2C_ErrorLoggerClass.ErrorLog();
        errorLog.owner = UserInfo.getUserId();
        errorLog.direction = 'Inbound';
        errorLog.errorQualification = 'N/A';
        errorLog.externalId = 'N/A';
        errorLog.interfaceField1 = 'Field1';
        errorLog.interfaceField2 = 'Field2';
        errorLog.interfaceField3 = 'Field3';
        errorLog.interfaceField4 = 'Field4';
        errorLog.interfaceField5 = 'Field5';
        errorLog.errorDescription = 'Test Error Log';
        errorLog.errorStatus = 'New';
        errorLog.externalSystem = 'Test System';
        errorLog.messageBody = '<p:Asset xsi:type="p:Asset" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:p="urn:sobject.enterprise.soap.sforce.com"> <p:AccountId>001m000000ALbVY</p:AccountId> <p:Asset_External_Id__c>2348Q09q29m8329598</p:Asset_External_Id__c> <p:Device_Id__c>3214</p:Device_Id__c> <p:Event_Code__c>MD002</p:Event_Code__c> <p:Model_Type__c>6700</p:Model_Type__c> <p:Reporting_Model_Type__c>6700</p:Reporting_Model_Type__c> <p:SerialNumber>1234567898</p:SerialNumber> <p:Source_System__c>DM</p:Source_System__c></p:Asset>';
        errorLog.resolutionComments = 'N/A';
        errorLog.internalId = 'N/A';
        B2C_ErrorLoggerClass.addErrorLog(errorLog);
        Error_Log__c err = [SELECT Id,Direction__c,Error_Description__c, Error_Status__c,External_System__c, Message_Body__c FROM Error_Log__c LIMIT 1];
        System.assertNotEquals(err.Id,null);
        System.assertEquals(err.Direction__c, errorLog.direction);
    }
     static testMethod void testWithNoValues() {
        B2C_ErrorLoggerClass.ErrorLog errorLog= new B2C_ErrorLoggerClass.ErrorLog();
        B2C_ErrorLoggerClass.addErrorLog(errorLog);
        Error_Log__c err = [SELECT Id,Direction__c,Error_Description__c, Error_Status__c,External_System__c, Message_Body__c FROM Error_Log__c LIMIT 1];
        System.assertNotEquals(err.Id,null);
        System.assertEquals(err.Direction__c, null);
    }
    
}