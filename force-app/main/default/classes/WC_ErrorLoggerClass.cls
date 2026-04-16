/**  ===================================================================================
* @Class :           WC_ErrorLoggerClass
* @Author :          Mayank Agarwal
* @Version :         1.0
* @description :     This class is used to create Error Logs.
* @Created Date :    15-Aug-2024
* @Iteration :       1
* @Date Modified             Modified By             Description of the update
________________________________________________________________________________
  15-Aug-2024               LTIMindtree             First version (MVP 1.0)
================================================================================== */

global inherited sharing class WC_ErrorLoggerClass{

    /**
      * @description : Inner Wrapper Class to Store Error Log Details
    */
    
    global class ErrorLog{
        WebService String appName;
        WebService String direction;
        WebService String errorDescription;
        WebService String errorStatus;
        WebService String externalSystem;
        WebService String internalId;
        WebService String messageBody;
        WebService String opType;
        public ErrorLog(){}
    }
    
    /**
      * @description : Method use to add and create Error Logs records
      * @param : ErrorLog errorLog
      * @return : void
    */
    
    WebService Static void addErrorLog(ErrorLog errorLog){
        WC_Error_Log__c errorLogRecord = new WC_Error_Log__c();
        if(errorLog != null){
            if(errorLog.appName != null && errorLog.appName !=''){
                errorLogRecord.WC_Application_Name__c = errorLog.appName; 
            }
            if(errorLog.direction != null){
                errorLogRecord.WC_Direction__c = errorLog.direction; 
            }
            if(errorLog.errorDescription != null){
                errorLogRecord.WC_Error_Description__c = errorLog.errorDescription; 
            }
            if(errorLog.errorStatus != null){
                errorLogRecord.WC_Error_Status__c = errorLog.errorStatus; 
            }
            if(errorLog.externalSystem != null){
                errorLogRecord.WC_External_System__c = errorLog.externalSystem; 
            }
            if(errorLog.internalId != null){
                errorLogRecord.WC_Claims__c = errorLog.internalId; 
            }
            if(errorLog.internalId != null){
                errorLogRecord.WC_Internal_ID__c = errorLog.internalId; 
            }
            if(errorLog.messageBody != null){
                String msgBody = errorLog.messageBody;
                if((msgBody.contains('<') || msgBody.contains('<')) &&( !msgBody.contains('CDATA'))){
                    msgBody.replace('<','&lt;');
                    msgBody.replace('>','&gt;');
                    msgBody='<![CDATA['+msgBody+']]>';
                }
                errorLogRecord.WC_Message_Body__c = msgBody; 
            }
            if(errorLog.opType != null){
                errorLogRecord.WC_Operation_Type__c = errorLog.opType ; 
            }
        }
        try{
            insert errorLogRecord;
        }
        catch (Exception e){
            //Here we can log error if error logging itself fails to log error (eg. due to any validation rule)
            System.debug(e.getMessage());
        }
    }
    
    /**
      * @description : Method use to create Error Logs records
      * @param : String strAppName,String strDir,String strDes,Exception ex,String strExtSys,Id recId,String strOpType
      * @return : void
    */
    
    public static void createErrorLog(String strAppName,String strDir,String strDes,Exception ex,String strExtSys,Id recId,String strOpType){
        WC_ErrorLoggerClass.ErrorLog log=new WC_ErrorLoggerClass.ErrorLog();
        log.appName=strAppName;
        log.direction=strDir;
        if(ex != null){
            log.errorDescription='Error in '+strDes+'  - ' + ex.getMessage();
            log.messageBody=ex.getCause()+' - Line Number : '+ex.getLineNumber()+' - Stack Trace '+ex.getStackTraceString();
        }else{
            log.errorDescription='Error in '+strDes+'  - ' +strOpType;
        }
        log.errorStatus='New';
        log.externalSystem=strExtSys;
        if(recId != null){
            log.internalId=recId;
        }
        log.opType=strOpType;
        WC_ErrorLoggerClass.addErrorLog(Log);
    } 
    
    /**
      * @description : Method use to create Error Logs records for File Import
      * @param : String source,String claimIdentification, Id claimId,String errorDes,String operationType
      * @return : void
    */
    
    public static void createErrorLogFileImport(String source,String claimIdentification, Id claimId,String errorDes,String operationType){
        WC_Error_Log__c errorLogRecord = new WC_Error_Log__c();
        errorLogRecord.WC_Application_Name__c ='WCMS';
        errorLogRecord.WC_Source__c =source;
        errorLogRecord.WC_Internal_ID__c= claimIdentification;
        errorLogRecord.WC_Operation_Type__c =operationType;
        errorLogRecord.WC_Error_Status__c ='New';
        if(claimId != null){
            errorLogRecord.WC_Claims__c =claimId;
        }
        errorLogRecord.WC_Error_Description__c =errorDes;
        try{
            insert errorLogRecord;
        }
        catch (Exception e){
            System.debug(e.getMessage());
        }
    }
    
}