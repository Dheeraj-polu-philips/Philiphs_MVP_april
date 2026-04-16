global inherited sharing class B2C_ReprocessErrorLogsBatch implements Schedulable, Database.Batchable<sObject>, Database.Stateful{
  
    public map<Id, String> caseIdWOStatusMap ;
    Map <string,List<Error_Log__c>> externalIdErrorLogListMap = new Map <string,List<Error_Log__c>>();
    Map <string,Case> externalIdCaseMap = new  Map <string,Case>();
    Map<id,string> caseIdExIdMap = new Map<id,string>();
 
    /* This method processes query result in batches */
    global void execute(SchedulableContext SC)
    {
      B2C_ReprocessErrorLogsBatch batchInstance = new B2C_ReprocessErrorLogsBatch ();
      database.executebatch(batchInstance);
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT Id, External_ID__c, Internal_ID__c, External_Status__c,Error_Status__c FROM Error_Log__c WHERE short_Description__c = \'UNABLE_TO_LOCK_ROW\' AND Operation_Type__c = \'ORU\' AND Direction__c = \'Inbound\' AND Error_Status__c = \'New\' AND External_Status__c  like \'%Order Closed%\' ORDER BY External_ID__c, Internal_ID__c, CreatedDate DESC';
        return Database.getQueryLocator(query);
    }
   
    global void execute(Database.BatchableContext BC, List<sObject> scope){
    Id profileId=userinfo.getProfileId();
    String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        caseIdWOStatusMap = new map<Id, String>();
        Set <String> internalIds = new Set <String> ();
        Set <String> externalIds = new Set <String> ();
        
        for(Error_Log__c errorlog : (list<Error_Log__c>) scope){
            
            // Process Error log with Internal Id first else process on the basis of external id
            if(errorlog.Internal_ID__c !=null){
                internalIds.add(errorlog.Internal_ID__c);
                String key ='IN:'+errorlog.Internal_ID__c;
                
                if(externalIdErrorLogListMap.containsKey(key)){
                    List<Error_Log__c> lstiderrorlog = externalIdErrorLogListMap.get(key);
                    lstiderrorlog.add(errorlog);
                }
                else{
                    List<Error_Log__c> lsterrorlog = new List<Error_Log__c>();
                    lsterrorlog.add(errorlog);
                    externalIdErrorLogListMap.put(key,lsterrorlog);
                }
            }else if(errorlog.External_ID__c !=null){
                externalIds.add(errorlog.External_ID__c);
                String key ='EX:'+errorlog.External_ID__c;
                if(externalIdErrorLogListMap.containsKey(key)){
                    List<Error_Log__c> lstiderrorlog = externalIdErrorLogListMap.get(key);
                    lstiderrorlog.add(errorlog);                    
                }
                else{
                   List<Error_Log__c> lsterrorlog = new List<Error_Log__c>();
                   lsterrorlog.add(errorlog);
                   externalIdErrorLogListMap.put(key, lsterrorlog);
                }
            }
        }
        //Get all the cases related to error logs
        getCaseRecords(internalIds, externalIds);
        //Process Error log messages
        processErrorLogs ((list<Error_Log__c>) scope,externalIdCaseMap);
    }
   

    global void finish(Database.BatchableContext BC){
     
    }
    
   private void processErrorLogs ( List<Error_Log__c> scope , Map<String, Case> caseExternalIdCaseMap){     
        String lastProcessedCaseInternalId = '';
        String lastProcessedCaseExternalId = '';
        list<Case> lstCaseToUpdate = new list<Case>();
        set<Id> caseIDsToUpdateCase = new set<Id>();
        for(Error_Log__c el : scope){
            String processId = '';
            Boolean isInternalId = true;
            if(el.Internal_Id__c != null){
                processId = 'IN:'+el.Internal_Id__c;    
                            
            }
            else if(el.external_Id__c  != null){
                processId = 'EX:'+el.external_Id__c;    
                    isInternalId = false;
            }
            if(!(lastProcessedCaseInternalId.equalsIgnoreCase(processId) || lastProcessedCaseExternalId.equalsIgnoreCase(processId))){
                Case  caseInstance = caseExternalIdCaseMap.get(processId);
                if(caseInstance != null && !caseIDsToUpdateCase.contains(caseInstance.id)){
                    caseInstance.Work_Order_Status_Consumer__c = 'Order Closed';
                    caseInstance.Work_Order_Status__c = el.External_Status__c;
                    lstCaseToUpdate.add(caseInstance);
                    caseIdWOStatusMap.put(caseInstance.id,el.External_Status__c);
                    if(processId != '' && isInternalId){
                        lastProcessedCaseInternalId = processId;
                    }else{
                        lastProcessedCaseExternalId = processId;
                    }
                    caseIDsToUpdateCase.add(caseInstance.id);
                }
                
            }
        }       
        Database.SaveResult[] results = Database.Update(lstCaseToUpdate, false);
        // Update Error log on the basis of successfully case modification
        UpadateErrorLogs(results,lstCaseToUpdate);
        
    }
   

    
    private void UpadateErrorLogs( Database.SaveResult[] results, list<Case> lstCaseToUpdate){
        try{
        list<Error_Log__c> lstErrorLogsToUpdate = new list<Error_Log__c>();
        set<Id> caseIds = new set<Id>();
        for(Integer index = 0 ; index < results.size() ; index++){
            if (results.get(index).isSuccess()){
                    
                String caseId = results.get(index).getId();                 
                String caseNumber_ExternalWONStr = caseIdExIdMap.get(caseId);
                String[] caseNumber_ExternalWO = caseNumber_ExternalWONStr.split('#');    
                // match error logs with Internal ids
                if(caseNumber_ExternalWO.size() > 0){                   
                    list<Error_log__c> lstErrorLogs = externalIdErrorLogListMap.get(caseNumber_ExternalWO[0]);
                    if(lstErrorLogs != null && lstErrorLogs.size()  > 0){
                        for(Error_Log__c el :lstErrorLogs){
                            el.Error_Status__c = 'Closed';
                        }
                        lstErrorLogsToUpdate.addAll(lstErrorLogs);
                    }                   
                }   
                // match error logs with External ids
                if(caseNumber_ExternalWO.size() == 2){ 
                    list<Error_log__c> lstErrorLogs = externalIdErrorLogListMap.get(caseNumber_ExternalWO[1]);                  
                    if(lstErrorLogs != null && lstErrorLogs.size()  > 0){
                        for(Error_Log__c el :lstErrorLogs){
                            el.Error_Status__c = 'Closed';
                        }
                        lstErrorLogsToUpdate.addAll(lstErrorLogs);
                    }
                }    
            }
            else if (!results.get(index).isSuccess()){
                // DML operation failed
                Database.Error error = results.get(index).getErrors().get(0);
                String failedDML = error.getStatusCode().name();               
                String caseId = lstCaseToUpdate.get(index).id;                
                if(failedDML.equalsIgnoreCase('UNABLE_TO_LOCK_ROW')){
                    caseIds.add(caseId);
                }
            }

        }
        update  lstErrorLogsToUpdate;       
        if(caseIds != null && caseIds.size()  > 0){
            reprocessCases(caseIds);
        }
         }
       Catch(DmlException e){
            System.debug('An error occurs :- '+ e.getMessage());
               } 
    }
    
    
    private void reprocessCases( set<Id> caseIds){
        list<Case> lstCaseToUpdate = new list<Case>();
        if(caseIds != null && caseIds.size()  > 0){
            for(Id caseId : caseIds){
                Case caseInstance =  new Case( id = caseId,  Work_Order_Status_Consumer__c = 'Order Closed',  Work_Order_Status__c =  caseIdWOStatusMap.get(caseId));
                lstCaseToUpdate.add(caseInstance);
            }   
            Database.SaveResult[] results = Database.Update(lstCaseToUpdate, false);
            UpadateErrorLogs(results,lstCaseToUpdate);
        }
    }
    
    private void getCaseRecords(Set<String> internalIds,Set<String> externalIds){
        for(Case caseobject:[SELECT id,CaseNumber,External_Work_Order_Number__c,Work_Order_Status__c,Work_Order_Status_Consumer__c FROM Case WHERE CaseNumber IN :internalIds or External_Work_Order_Number__c IN :externalIds ]){
            String externalIdStr = '';
            if(caseobject.CaseNumber!=null){
                externalIdStr = 'IN:'+caseobject.CaseNumber;
                externalIdCaseMap.put('IN:'+caseobject.CaseNumber, caseobject);    
            }
            if(caseobject.External_Work_Order_Number__c!=null){
                if(externalIdStr!=''){
                    externalIdStr += '#EX:'+caseobject.External_Work_Order_Number__c;
                }
                else{
                    externalIdStr = 'EX:'+caseobject.External_Work_Order_Number__c;
                }
                    
                externalIdCaseMap.put('EX:'+caseobject.External_Work_Order_Number__c, caseobject);    
            }
            
            caseIdExIdMap.put(caseobject.Id, externalIdStr);
            
       }
    }
}