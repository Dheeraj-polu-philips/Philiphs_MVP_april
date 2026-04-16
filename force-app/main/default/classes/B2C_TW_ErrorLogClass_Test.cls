/*===================================================================================
* Class :          	B2C_TW_CaseCallout_Test 
* Author :          Srijan Saurya / Deepanshu Soni 
* Version :         1.0
* Description :     Test calss for B2C_TW_ErrorLogClass
* Created Date :    30-September-2020
* Iteration :       1
* Date Modified             Modified By             Description of the update
28-Nov-2025            Mehaboob Arshiya    User Story 4067578: XCARE Simplification: [SonarQube] SonarQube fixes P1 Classes
==================================================================================*/
@isTest
public class B2C_TW_ErrorLogClass_Test {
    @testSetup static void setupMethod(){
        User usr = new User();
        usr.ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
        usr.LastName = 'TestUser';
        usr.Email = 'test@test.com';
        usr.Username = 'test@test.com' + System.currentTimeMillis();
        usr.CompanyName = 'TEST';
        usr.Title = 'title';
        usr.Alias = 'alias';
        usr.TimeZoneSidKey = 'America/Los_Angeles';
        usr.EmailEncodingKey = 'UTF-8';
        usr.LanguageLocaleKey = 'en_US';
        usr.LocaleSidKey = 'en_US';
        insert usr;
        
        TW_Extraction_Detail__c objED = new TW_Extraction_Detail__c();
        objED.Boomi_Last_Extracted_Timestamp__c = System.today();
        Insert objED;
        
        Error_Log__c err = new Error_Log__c();
        err.OwnerId = usr.Id;
        err.Direction__c = 'Inbound';
        err.Error_Description__c = 'Test Description';
        err.Error_Qualification__c = 'Auto Reprocess';
        err.Error_Status__c = 'New';
        err.External_Status__c = 'true';
        err.External_ID__c = 'test12345';
        err.External_System__c = 'SystemXYZ';
        err.Source__c = 'SystemABC';
        err.Interface_Field_1__c = 'Test Error Msg';
        err.Interface_Field_2__c = 'TW-000070';
        err.Interface_Field_3__c = 'test';
        err.Interface_Field_4__c = 'test';
        err.Interface_Field_5__c = 'test';
        err.Internal_ID__c = 'internal123';
        err.Type_of_Error__c = 'technical';
        err.Message_Body__c = '<p:Asset xsi:type="p:Asset" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"> <p:AccountId>001w000001OjIgLAAV</p:AccountId></p:Asset>';
        err.Resolution_Comments__c = 'test resolution';
        insert err;
        
    }
    @istest static void caseErrorLogFromBoomiTestMethod(){
        Error_Log__c errlog = [SELECT ID, OwnerId, Direction__c, Error_Description__c, Error_Qualification__c, Error_Status__c, External_Status__c, External_ID__c, External_System__c, Source__c, Interface_Field_1__c, Interface_Field_2__c, Interface_Field_3__c, Interface_Field_4__c, Interface_Field_5__c, Internal_ID__c, Type_of_Error__c, Message_Body__c, Resolution_Comments__c FROM Error_Log__c WHERE Source__c = 'SystemABC' Limit 1];
    	B2C_TW_ErrorLogClass.responseWrapper b2cWrap = new B2C_TW_ErrorLogClass.responseWrapper();
        b2cWrap.owner = errlog.OwnerId;
        b2cWrap.direction = errlog.Direction__c;
        b2cWrap.errorDescription = errlog.Error_Description__c;
        b2cWrap.errorQualification = errlog.Error_Qualification__c;
        b2cWrap.errorStatus = errlog.Error_Status__c;
        b2cWrap.externalId = errlog.External_ID__c;
        b2cWrap.externalSystem = errlog.External_System__c;
        b2cWrap.interfaceField1 = errlog.Interface_Field_1__c;
        b2cWrap.interfaceField2 = errlog.Interface_Field_2__c;
        b2cWrap.interfaceField3 = errlog.Interface_Field_3__c;
        b2cWrap.interfaceField4 = errlog.Interface_Field_4__c;
        b2cWrap.interfaceField5 = errlog.Interface_Field_5__c;
        b2cWrap.internalId = errlog.Internal_ID__c;
        b2cWrap.messageBody = errlog.Message_Body__c;
        b2cWrap.resolutionComments = errlog.Resolution_Comments__c;
        b2cWrap.sourceSystem = errlog.Source__c;
        b2cWrap.extErrStatus = errlog.External_Status__c;
        b2cWrap.typeOfErr = errlog.Type_of_Error__c;
        String resJSON = JSON.serialize(b2cWrap);
        
        RestRequest request = new RestRequest();
        request.requestUri ='/services/apexrest/v1/caseErrorResponse/';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueof(resJSON);
        
        RestContext.request = request;
        Test.startTest();
        B2C_TW_ErrorLogClass.caseErrorLogFromBoomi();
        Test.stopTest();
        
    }

}