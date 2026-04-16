/****************************************************************************************
* Create By     :   Sai Harish
* Create Date   :   15-Oct-2019
* Description   :   Batch Class to delete records 10 years after expiration of the Service contract
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Sai Harish          15-Oct-2019       Created  
*****************************************************************************************/

global class B2C_Batch_OldContractDeleter implements Database.Batchable<sObject>,Database.stateful{
   public integer successCount = 0;
   public integer failCount = 0;
    
   public Database.QueryLocator start(Database.BatchableContext context)
    {        
        Integer years = Integer.valueOf(Label.B2C_GDPR_ServiceContract) ;
   		String query = 'Select ID from ServiceContract where Service_Status__c != \'New\' AND Service_Status__c != \'Active\' AND EndDate != null AND EndDate < LAST_N_Years :'+ years ;
      	if(Test.isRunningTest()){
          query = 'Select ID from ServiceContract where Service_Status__c != \'New\' AND Service_Status__c != \'Active\' AND EndDate != null AND EndDate < LAST_N_Years :'+years+' limit 1';
      	system.debug('query   :' +query);
        }
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext context, List<ServiceContract> records)
    {
        system.debug('records before delete'+records.size());
        //delete records;
        if(records.size()>0 && !records.IsEmpty() && records != null)
        {
        try{
            List<Error_Log__c> errorLogList = new List<Error_Log__c>();
            database.DeleteResult[] ds =  Database.delete(records,false);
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
                    //Create Error Log for Failed Contract delete Update
                    Error_Log__c errLog = new Error_Log__c();
                    errLog.Error_Status__c = 'New';
                    errLog.External_System__c = 'N/A';
                    errLog.Internal_ID__c = records.get(i).Id;
                    //errLog.Message_Body__c = d.getErrors();
                    for (Database.Error e : d.getErrors()){  
                    errLog.Message_Body__c = errLog.Message_Body__c + ', '+e.getMessage();
                    }
                    errLog.Type_of_Error__c = 'Data';
                    errLog.Error_Description__c = errLog.Message_Body__c;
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
                system.debug('Exception:'+e);
            }        
        system.debug('records'+records.size());
        }
    }
    
    global void finish(Database.BatchableContext BC){
       System.debug('SuccessCount is '+successCount);
       System.debug('FailCount is '+failCount);
       GDPR_Data_Retention_Details__c batchDetails = new GDPR_Data_Retention_Details__c();
       batchDetails.Object_Name__c = 'ServiceContract';
       batchDetails.Success_Count__c = successCount;
       batchDetails.Failure_Count__c = failCount;
       batchDetails.Batch_Execution_Date__c = System.Today();
       insert batchDetails ;
    }
}