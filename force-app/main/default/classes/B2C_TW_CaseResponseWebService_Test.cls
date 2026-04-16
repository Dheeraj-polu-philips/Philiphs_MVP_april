/*=============================================================================================================
* Class :          	B2C_TW_CaseCallout_Test 
* Author :          Srijan Saurya / Deepanshu Soni 
* Version :         1.0
* Description :     Test calss for B2C_TW_CaseResponseWebService
* Created Date :    29-September-2020
* Iteration :       1
* Date Modified             Modified By             Description of the update
28-Nov-2025            Mehaboob Arshiya    User Story 4067578: XCARE Simplification: [SonarQube] SonarQube fixes P1 Classes
======================================================================================================================================*/
@isTest
public class B2C_TW_CaseResponseWebService_Test {
    @testSetup static void setupMethod(){
        TW_CaseDetails__c twcd = new TW_CaseDetails__c();
        twcd.Status__c = 'Received by Trackwise';
        twcd.Description__c = 'Test Description';
        twcd.Boomi_Last_Extracted_CaseTimestamp__c = System.now();
        insert twcd;
        
        TW_Extraction_Detail__c txd = new TW_Extraction_Detail__c();
        txd.Boomi_Last_Extracted_Timestamp__c = DateTime.Now().AddDays(-1);
        insert txd;
        
    }
    
     //test method when status is true
    @istest static void caseResponseFromBoomiTestMethod1(){
        TW_CaseDetails__c twcd = [SELECT Id, Name, Status__c From TW_CaseDetails__c Where Status__c = 'Received by Trackwise'];
        
        B2C_TW_CaseResponseWebService.responseWrapper caseRes = new B2C_TW_CaseResponseWebService.responseWrapper();
        caseRes.twBatchID = twcd.Name;
        caseRes.twStatus = 'true';
        caseRes.twDescription = 'Test Description';
        String resJSON = JSON.serialize(caseRes);
        
        RestRequest request = new RestRequest();
        request.requestUri ='/services/apexrest/v1/caseResponseCreate/';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueof(resJSON);
        
        RestContext.request = request;
        Test.startTest();
        B2C_TW_CaseResponseWebService.caseResponseFromBoomi();
        Test.stopTest();
    }
    
    //test method when status is false
    @istest static void caseResponseFromBoomiTestMethod2(){
        TW_CaseDetails__c twcd = [SELECT Id, Name, Status__c From TW_CaseDetails__c Where Status__c = 'Received by Trackwise'];
        
        B2C_TW_CaseResponseWebService.responseWrapper caseRes = new B2C_TW_CaseResponseWebService.responseWrapper();
        caseRes.twBatchID = twcd.Name;
        caseRes.twStatus = 'false';
        caseRes.twDescription = 'Test Description';
        String resJSON = JSON.serialize(caseRes);
        
        RestRequest request = new RestRequest();
        request.requestUri ='/services/apexrest/v1/caseResponseCreate/';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueof(resJSON);
        
        RestContext.request = request;
        Test.startTest();
        B2C_TW_CaseResponseWebService.caseResponseFromBoomi();
        Test.stopTest();
    }
}