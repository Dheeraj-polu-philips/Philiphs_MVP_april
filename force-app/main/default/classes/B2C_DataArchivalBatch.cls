global class B2C_DataArchivalBatch implements Database.Batchable<Sobject>, Database.AllowsCallouts,Database.stateful {
    List<Exception> errors = new List<Exception>();
    Set<Id> successDocIds = new Set<Id>();
    global String objectname;
    global String filtercon;
    
    global B2C_DataArchivalBatch(String objectname,String filtercon) {
        this.objectname = objectname;
        this.filtercon = filtercon;
    }
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        Boolean hasPermission = True;
        hasPermission = FeatureManagement.checkPermission('Data_Archival_PermissionSet');
        
        if (!hasPermission){            
            throw new StringException('Please assign Data Archival PermissionSet to user before proceeding');
        }
        else {
            String Snote='SNOTE';
            String retquery =' SELECT ContentDocumentId, LinkedEntityId,ContentDocument.Title,ContentDocument.ContentSize,ContentDocument.FileType '+
                ' FROM ContentDocumentLink WHERE ContentDocument.FileType !=:Snote  and ' +
                ' ContentDocument.ContentSize <= 6291456 AND LinkedEntityId in  ' + '(' + 'select id from  ' + objectname+ '  where ' +filtercon+ ') '+ 'order by ContentDocument.CreatedDate desc';
            if(Test.isRunningTest()){
                retquery = retquery +  ' Limit 1';
            }
            return Database.getQueryLocator(retquery);
        }
    }
    
    global void execute(Database.BatchableContext bc, List<ContentDocumentLink> cs){
        List<id> recordids=new List<id>();
         successDocIds.clear();
        errors.clear();
        try{
            if (cs.size()>0){
                for (ContentDocumentLink contentDocumentLink : cs) {
                    recordids.add(contentDocumentLink.id);                    
                }
                B2C_S3_File_Utility RequesttoS3=new B2C_S3_File_Utility();
                RequesttoS3.uploadFilesInS3(recordids);
                successDocIds.addall(RequesttoS3.successDocIds);
                
                if(successDocIds.size()>0){
                    Data_Archival_Log__c ArchivalLog = new Data_Archival_Log__c();
                    ArchivalLog.Response_Message__c = 'Document Ids uploaded Successfully:' + String.Valueof(successDocIds);
                    ArchivalLog.Status__c = 'Success';
                    ArchivalLog.Status_Code__c = '200';
                    insert ArchivalLog;
              }
            }
        }
        Catch(Exception e){            
            errors.add(e);
            System.debug('Error uploading record '+ contentDocumentLink.id + ':' +e.getMessage()+ ' at '+e.getLineNumber());
        }       
    }
    
    global void finish(Database.BatchableContext bc){
      
        if(!errors.isEmpty()){
            Data_Archival_Log__c ArchivalLog = new Data_Archival_Log__c();
            ArchivalLog.Status__c = 'Errors/callout failed';
            ArchivalLog.Source__c = 'Data Archival Exceptions in B2C_S3_File_Utility for below 6MB Files';
            ArchivalLog.Response_Message__c = String.join(errors, ',');
            insert ArchivalLog;
        }
        
    }
}