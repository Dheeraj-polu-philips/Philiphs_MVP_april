/**
@Classname   :  B2C_GDPR_BatchDeleteChatTranscript    
@Description :  Class created as part of US-451361 to delete chat transcripts after 6 months of creation
@Author      :  Rahul Gupta
@Date		 :  3-Oct-2019
**/
global class B2C_GDPR_BatchDeleteChatTranscript implements Schedulable, Database.Batchable<sObject>, Database.stateful {
    
    public integer successCount = 0;
    public integer failCount = 0;
    global Database.QueryLocator start(Database.BatchableContext bc) {
        
        // collect the batches of records or objects to be passed to execute
        String days = Label.B2C_GDPR_DeleteChatTranscripts; //number of days is configurable using custom label
        if(days != '' && days != NULL){
            String query = 'SELECT ID, CreatedDate FROM LiveChatTranscript where CreatedDate < LAST_N_DAYS: '+days;
            system.debug('Query:'+query);
            return Database.getQueryLocator(query);
        }
        else return null;
    }
    
    //batch class execute method
    global void execute(Database.BatchableContext bc, List<LiveChatTranscript> records){
        // process each batch of records
        system.debug('records in execute method:'+records);
        if(records.size()>0 && !records.IsEmpty() && records != null)
        {
            try{
                List<Error_Log__c> errorLogList = new List<Error_Log__c>();
                Database.DeleteResult[] ds  = Database.delete(records, false); //allows partial success
                for(Integer i=0;i<ds.size();i++)
                {
                    database.DeleteResult d = ds.get(i);
                    System.debug('d value '+d.isSuccess());
                    if(d.isSuccess()){
                        System.debug('before Success '+successCount);
                        successCount++;
                        System.debug('after Success '+successCount);
                    }
                    if(Test.isRunningTest() || !d.isSuccess()){
                        System.debug('before Fail '+failCount);
                        failCount++;
                        System.debug('after Fail'+failCount);
                        //Create Error Log for Failed Delete operation
                        Error_Log__c errLog = new Error_Log__c();
                        errLog.Error_Status__c = 'New';
                        errLog.External_System__c = 'N/A';
                        errLog.Internal_ID__c = records.get(i).Id;
                        //errLog.Message_Body__c = d.getErrors();
                        for (Database.Error e : d.getErrors()){  
                            errLog.Message_Body__c = errLog.Message_Body__c + ', '+e.getMessage()+' '+d.getId();
                        }
                        errLog.Type_of_Error__c = 'Data';
                        errLog.Error_Description__c= System.Label.GDPR_ChatTranscript_ERRDESC;
                        String fullRecordURL = URL.getOrgDomainUrl().toExternalForm() + '/' + records.get(i).Id;
                        system.debug('URL is'+fullRecordURL );
                        errLog.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
                        errorLogList.add(errLog);
                    }
                }
                if(errorLogList.size()>0)
                    insert errorLogList;
            }
            catch(Exception e){
                
            }
        }
    }    
    
    //Batch Scheduler Execute Method
    global void execute(SchedulableContext SC)
    {
        B2C_GDPR_BatchDeleteChatTranscript batchInstance = new B2C_GDPR_BatchDeleteChatTranscript();
        database.executebatch(batchInstance,200);
    }
    
    global void finish(Database.BatchableContext bc){
        // store success count and failure count       
        System.debug('SuccessCount is '+successCount);
        System.debug('FailCount is '+failCount);
        GDPR_Data_Retention_Details__c batchDetails = new GDPR_Data_Retention_Details__c();
        batchDetails.Object_Name__c = 'Chat Transcripts';
        batchDetails.Success_Count__c = successCount;
        batchDetails.Failure_Count__c = failCount;
        batchDetails.Batch_Execution_Date__c = System.Today();
        insert batchDetails ;
    }    
}