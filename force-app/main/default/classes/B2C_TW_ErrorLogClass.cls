/*===================================================================================
* Class :          	B2C_TW_ErrorLogClass 
* Author :          Srijan Saurya / Deepanshu Soni 
* Version :         1.0
* Description :     Receive error in response from Dell Boomi
* Created Date :    17-September-2020
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
@RestResource(urlMapping='/v1/caseErrorResponse/*')
Global class B2C_TW_ErrorLogClass {
    @HttpPost
    webservice Static string caseErrorLogFromBoomi(){
        RestRequest req = RestContext.request;
        RestResponse res = Restcontext.response;
        string jsonString=req.requestBody.tostring();
        System.debug('JsonString-->>'+jsonString);
        //Deserializing the coming JSON 
        responseWrapper wResp=(responseWrapper) JSON.deserialize(jsonString,responseWrapper.class);
        System.debug('WResp-->>'+wResp);
        
        //Creating new error record coming in JSON as response
        Error_Log__c errorLogRecord = new Error_Log__c();
        if(wResp != null)
        {
            if(wResp.owner != null && wResp.owner !=''){
                errorLogRecord.OwnerId = wResp.owner; 
            }
            if(wResp.direction != null){
                errorLogRecord.Direction__c = wResp.direction; 
            }
            if(wResp.errorDescription != null){
                errorLogRecord.Error_Description__c = wResp.errorDescription; 
            }
            if(wResp.errorQualification != null){
                errorLogRecord.Error_Qualification__c = wResp.errorQualification; 
            }
            if(wResp.errorStatus != null){
                errorLogRecord.Error_Status__c = wResp.errorStatus; 
            }
            if(wResp.extErrStatus != null){
                errorLogRecord.External_Status__c = wResp.extErrStatus; 
            }
            if(wResp.externalId != null){
                errorLogRecord.External_ID__c = wResp.externalId; 
            }
            if(wResp.externalSystem != null){
                errorLogRecord.External_System__c = wResp.externalSystem; 
            }
            if(wResp.sourceSystem != null){
                errorLogRecord.Source__c = wResp.sourceSystem; 
            }
            if(wResp.interfaceField1 != null){
                errorLogRecord.Interface_Field_1__c = wResp.interfaceField1; 
            }
            if(wResp.interfaceField2 != null){
                errorLogRecord.Interface_Field_2__c = wResp.interfaceField2; 
            }
            if(wResp.interfaceField3 != null){
                errorLogRecord.Interface_Field_3__c = wResp.interfaceField3; 
            }
            if(wResp.interfaceField4 != null){
                errorLogRecord.Interface_Field_4__c = wResp.interfaceField4; 
            }
            if(wResp.interfaceField5 != null){
                errorLogRecord.Interface_Field_5__c = wResp.interfaceField5; 
            }
            if(wResp.internalId != null){
                errorLogRecord.Internal_ID__c = wResp.internalId; 
            }
            if(wResp.typeOfErr != null){
                errorLogRecord.Type_of_Error__c = wResp.typeOfErr; 
            }
            if(wResp.messageBody != null){
                String msgBody = wResp.messageBody;
                if((msgBody.contains('<') || msgBody.contains('>')) &&( !msgBody.contains('CDATA'))){
                    msgBody.replace('<','&lt;');
                    msgBody.replace('>','&gt;');
                    msgBody='<![CDATA['+msgBody+']]>';
                }
                errorLogRecord.Message_Body__c = msgBody; 
            }
            if(wResp.resolutionComments != null){
                errorLogRecord.Resolution_Comments__c = wResp.resolutionComments; 
            }
            
        }
        try{
            insert errorLogRecord;
        }
        catch (Exception e)
        {
            system.debug('Exception -->' +e.getMessage());
        }
        return 'Error Logged Successfully'; 
    }
    public class responseWrapper{
        public String owner;
        public String direction;
        public String errorDescription;
        public String errorQualification;
        public String errorStatus;
        public String externalId;
        public String externalSystem;
        public String interfaceField1;
        public String interfaceField2;
        public String interfaceField3;
        public String interfaceField4;
        public String interfaceField5;
        public String internalId;
        public String messageBody;
        public String resolutionComments;
        public String sourceSystem;
        public String extErrStatus;
        public String typeOfErr;
    }
    
}