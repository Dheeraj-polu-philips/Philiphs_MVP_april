global class B2C_updateCTNonTranslation implements Database.Batchable<sObject>, Database.Stateful{
    
    global final Map<Id,String> knwids;
    
    public B2C_updateCTNonTranslation(Map<Id,String> knwid)
    {
        knwids = knwid;
        
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        
        Set<id> knowledArtId = knwids.keySet();
        System.debug('***Ids***'+knowledArtId);
        
        String query = 'SELECT Id,All_CTN_Information__c,KnowledgeArticleId,Language FROM Knowledge_Article__kav where KnowledgeArticleId =:knowledArtId  and PublishStatus = '+'\''+ 'Online'+'\' and language != '+'\''+'en_US'+'\'';
        return Database.getQueryLocator(query);
        
    }
    
    global void execute(Database.BatchableContext BC, List<Knowledge_Article__kav> scope){
        System.debug('----SCOPE SIZE----'+(scope.size()));
        Set<Id> Ids = new Set<Id>();
        Set<Id> trnid = new Set<id>();
        for(Knowledge_Article__kav knv : scope)
        {
            String kbId = KbManagement.PublishingService.editPublishedTranslation(knv.KnowledgeArticleId,knv.Language, true);
            Ids.add(knv.KnowledgeArticleId);
            trnid.add(kbId);
        }
        System.debug('***ids***'+ids);
        System.debug('***trnid***'+trnid);
        
        List<Knowledge_Article__kav> updateTranslation = new List<Knowledge_Article__kav>();
        for(Knowledge_Article__kav knRec : [SELECT ID, OWNER__c,All_CTN_Information__c,Assigned_Products_Count__c,KnowledgeArticleId,ArticleNumber,IsMasterLanguage,publishstatus 
                                            FROM Knowledge_Article__kav where KnowledgeArticleId IN:Ids AND 
                                            publishstatus ='Draft' AND language != 'en_US' AND id IN: trnid])
        {
            if(knwids.containskey(knRec.KnowledgeArticleId))  
            {
                knRec.All_CTN_Information__c = knwids.get(knRec.KnowledgeArticleId);
                if((knRec.All_CTN_Information__c).contains(',')){
                    Integer count = (knRec.All_CTN_Information__c).split(',').size();
                    knRec.Assigned_Products_Count__c = count;
                }
                else{
                    knRec.Assigned_Products_Count__c = 1;
                }
                updateTranslation.add(knRec);
                System.debug('*****'+knRec.Id);
                
                
            }
        }
        System.debug('*****'+updateTranslation);
        try{
            if(Schema.sObjectType.Knowledge_Article__kav.fields.Owner__C.isUpdateable()){
                List<Database.SaveResult> resultTKA = Database.update(updateTranslation,false);
                System.debug(resultTKA);
                for(Knowledge_Article__kav kRec :updateTranslation){
                    KbManagement.PublishingService.completeTranslation(kRec.Id);
                }
                
            }
            
        }
        catch(Exception ex){
            System.debug(ex);
            Error_Log__c errLog = new Error_Log__c();
            errLog.Error_Status__c = 'New';
            errLog.External_System__c = 'N/A';
            errLog.Message_Body__c = ex.getMessage();
            errLog.Type_of_Error__c = 'Data';
            errLog.Error_Description__c= 'Onetime CTN batch';
            insert errLog;
        }
        
    }
    //Finish method 
    global void finish(Database.BatchableContext BC){
    }
}