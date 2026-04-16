/***************************************************************************************************************************
Name: B2C_DynamicForm_CaseClosureBatch
Copyright © Philips
============================================================================================================================
Purpose: Daily Batch Job to Close the Unused Cases from Dynamic Contact Form

============================================================================================================================
Test Class:  B2C_DynamicForm_CaseClosureBatchTest
History
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula     	17/Oct/2025      Initial Creation (US-4009654)
***************************************************************************************************************************/


global class B2C_DynamicForm_CaseClosureBatch implements Database.Batchable<SObject>, Database.Stateful {
    String countryCode;
    
    public B2C_DynamicForm_CaseClosureBatch(String countryCode) {
        this.countryCode = countryCode;
    }
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        Date today = Date.today();
        B2C_Concurrency_Batch__c setting = null;
        String query;
        // Get the custom setting record for the country
        setting = [Select Id, Name, B2C_DCF_Date_Time__c , B2C_Countries__c, Batch_DateTime__c, Queue_Id__c from B2C_Concurrency_Batch__c WHERE Name =:countryCode limit 1];
        
        if(setting!=null){
            
            DateTime batchDateTime = setting.B2C_DCF_Date_Time__c;
            System.debug('batchDateTime'+batchDateTime);
            
             List<String> countryList = new List<String>();
                List<String> cList = setting.B2C_Countries__c.split(',');         
                if(!cList.isEmpty()){
                    for(String st: cList){
                        countryList.add(st.trim());
                    }
                }
            
             query = 'SELECT Id,CaseNumber,Origin,Status, CreatedBy.Name, CreatedDate, Country__c, LastModifiedDate, ' +
            'Case_Domain__c, Case_Type__c, B2C_Case_Issue__c, Case_Reason__c,Case_Action_Resolution__c FROM Case ' +
            'WHERE Origin = \'Phone\' ' +
           	'AND Country__c IN :countryList ' +
            'AND Status = \'New\' AND Potential_Safety_Case__c = false ' +
            'AND LastModifiedDate >= :batchDateTime '+
            'AND LastModifiedBy.Name LIKE \'ESW_Philips_Chat_Deploymen%\'';
        }else{
            return null;
        }
        
        return Database.getQueryLocator(query);
        
    }
    
    global void execute(Database.BatchableContext bc, List<Case> scope) {
        List<Case> casesToClose = new List<Case>();
        List<Error_Log__c> errorLogs = new List<Error_Log__c>();
        String fieldValue = 'No Response from Customer';
        if(!scope.isEmpty()){
            for(Case c : scope){
                c.Case_Type__c = fieldValue;
                c.B2C_Case_Issue__c = fieldValue;
                c.Case_Reason__c = fieldValue;
                c.Case_Action_Resolution__c = fieldValue;
                c.Status = 'Closed';
                casesToClose.add(c);
            }
            
            
            if (!casesToClose.isEmpty()) {
                
                List<Database.SaveResult> results = Database.update(casesToClose, false);
                
                for (Integer i = 0; i < results.size(); i++) {
                    if (!results[i].isSuccess()) {
                        String errorMessage = 'Case ID: ' + casesToClose[i].Id +
                            ', Case Number: ' + casesToClose[i].CaseNumber +
                            ', Error: ' + results[i].getErrors()[0].getMessage();
                  Error_Log__c errLogRec = new Error_Log__c(Source__c = 'B2C_DynamicForm_CaseClosureBatch', Message_Body__c = 'B2C_DynamicForm_CaseClosureBatch Error', 
                                                            Error_Status__c = 'New', 
                                                            Error_Description__c = errorMessage);

                        errorLogs.add(errLogRec);
                    }
                }
            }
            
            if (!errorLogs.isEmpty()) {
                    insert errorLogs;
            }
        }
    }
    
    global void finish(Database.BatchableContext bc) {
        
		B2C_Concurrency_Batch__c setting = [Select Id, Name, B2C_DCF_Date_Time__c , B2C_Countries__c, 
                                                   Batch_DateTime__c, Queue_Id__c from B2C_Concurrency_Batch__c WHERE Name =:countryCode limit 1];

        setting.B2C_DCF_Date_Time__c = System.now();
        update setting;
    }
    
}