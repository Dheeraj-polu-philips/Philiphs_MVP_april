/*===================================================================================
* Class :          	B2C_TW_CaseResponseWebService 
* Author :          Srijan Saurya / Deepanshu Soni 
* Version :         1.0
* Description :     Receive response from Dell Boomi
* Created Date :    08-September-2020
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
@RestResource(urlMapping='/v1/caseResponseCreate/*')
global class B2C_TW_CaseResponseWebService {
    @HttpPost
    webservice Static string caseResponseFromBoomi(){
        RestRequest req = RestContext.request;
        RestResponse res = Restcontext.response;
        string jsonString=req.requestBody.tostring();
        System.debug('JsonString-->>'+jsonString);
        responseWrapper wResp=(responseWrapper) JSON.deserialize(jsonString,responseWrapper.class);
        System.debug('WResp-->>'+wResp);
        
        TW_CaseDetails__c twCaseDetails = new TW_CaseDetails__c();
        //Fetching TW_CaseDetails__c 
        If(wResp.twBatchID!=null){
            twCaseDetails = [Select Id,Status__c,Name,Description__c, Boomi_Last_Extracted_CaseTimestamp__c From TW_CaseDetails__c Where Name =:wResp.twBatchID ];
        }
        
        //Fetching Old Time stamp from TW_Extraction_Detail__c and updating with new if Success
        TW_Extraction_Detail__c twExtDetOldTimeStamp = [SELECT Id, Boomi_Last_Extracted_Timestamp__c FROM TW_Extraction_Detail__c LIMIT 1];
        
        If(wResp.twStatus == 'true'){
            twCaseDetails.Status__c = 'Received by Trackwise';
            twExtDetOldTimeStamp.Boomi_Last_Extracted_Timestamp__c = twCaseDetails.Boomi_Last_Extracted_CaseTimestamp__c;
        }else if(wResp.twStatus == 'false'){
            twCaseDetails.Status__c = 'Error from Trackwise';
            twCaseDetails.Description__c = wResp.twDescription;
        }
        try{
            Update twCaseDetails;
            update twExtDetOldTimeStamp;
        }catch(Exception e){
            system.debug('Exception -->' +e.getMessage());
        }
        return 'Success'; 
    }
    
    public class responseWrapper{
        public string twBatchID;
        public string twStatus;
        public string twDescription;
    }
}