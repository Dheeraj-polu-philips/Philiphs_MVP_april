/** * File Name: B2C_DeviceMasterErrorHandlingUtility
* Description : Remote Call-In Interfaces to Allow  Logging in SFDC
* Copyright : Wipro Ltd. 
* * @author : Sujit Nirkhe
* Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
5.5     03/28/2016  Sujit Nirkhe        Created webservice
* */
global inherited sharing class B2C_ErrorLoggerClass {
    global class ErrorLog
    {
        WebService String owner;
        WebService String direction;
        WebService String errorDescription;
        WebService String errorQualification;
        WebService String errorStatus;
        WebService String externalId;
        WebService String externalSystem;
        WebService String interfaceField1;
        WebService String interfaceField2;
        WebService String interfaceField3;
        WebService String interfaceField4;
        WebService String interfaceField5;
        WebService String internalId;
        WebService String messageBody;
        WebService String resolutionComments;
        public ErrorLog(){}
    }
    
    WebService Static void addErrorLog(ErrorLog errorLog)
    {
        Error_Log__c errorLogRecord = new Error_Log__c();
        if(errorLog != null)
        {
            if(errorLog.owner != null && errorLog.owner !=''){
                errorLogRecord.OwnerId = errorLog.owner; 
            }
            if(errorLog.direction != null){
                errorLogRecord.Direction__c = errorLog.direction; 
            }
            if(errorLog.errorDescription != null){
                errorLogRecord.Error_Description__c = errorLog.errorDescription; 
            }
            if(errorLog.errorQualification != null){
                errorLogRecord.Error_Qualification__c = errorLog.errorQualification; 
            }
            if(errorLog.errorStatus != null){
                errorLogRecord.Error_Status__c = errorLog.errorStatus; 
            }
            if(errorLog.externalId != null){
                errorLogRecord.External_ID__c = errorLog.externalId; 
            }
            if(errorLog.externalSystem != null){
                errorLogRecord.External_System__c = errorLog.externalSystem; 
            }
            if(errorLog.interfaceField1 != null){
                errorLogRecord.Interface_Field_1__c = errorLog.interfaceField1; 
            }
            if(errorLog.interfaceField2 != null){
                errorLogRecord.Interface_Field_2__c = errorLog.interfaceField2; 
            }
            if(errorLog.interfaceField3 != null){
                errorLogRecord.Interface_Field_3__c = errorLog.interfaceField3; 
            }
            if(errorLog.interfaceField4 != null){
                errorLogRecord.Interface_Field_4__c = errorLog.interfaceField4; 
            }
            if(errorLog.interfaceField5 != null){
                errorLogRecord.Interface_Field_5__c = errorLog.interfaceField5; 
            }
            if(errorLog.internalId != null){
                errorLogRecord.Internal_ID__c = errorLog.internalId; 
            }
            if(errorLog.messageBody != null){
                String msgBody = errorLog.messageBody;
                if((msgBody.contains('<') || msgBody.contains('>')) &&( !msgBody.contains('CDATA'))){
                    msgBody.replace('<','&lt;');
                    msgBody.replace('>','&gt;');
                    msgBody='<![CDATA['+msgBody+']]>';
                }
                errorLogRecord.Message_Body__c = msgBody; 
            }
            if(errorLog.resolutionComments != null){
                errorLogRecord.Resolution_Comments__c = errorLog.resolutionComments; 
            }
            
        }
        try{
            insert errorLogRecord;
        }
        catch (Exception e)
        {
            //Here we can log error if error logging itself fails to log error (eg. due to any validation rule)
        }
    }
}