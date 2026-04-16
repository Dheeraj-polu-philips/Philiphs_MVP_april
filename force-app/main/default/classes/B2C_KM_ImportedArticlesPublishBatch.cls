global class B2C_KM_ImportedArticlesPublishBatch implements Database.Batchable<sObject> {
    
    global Database.QueryLocator start(Database.BatchableContext bc){
        
        // Query Knowledge__kav records using collected IDs
        return Database.getQueryLocator([
            SELECT Id, B2C_Knowledge_Article_Id__c FROM B2C_Knowledge_Article_Import__c 
        ]);

    }
    
    global void execute(Database.BatchableContext bc, List<B2C_Knowledge_Article_Import__c> scope){
        
        //Adding KA ids
        Map<Id,Id> kaIds = new Map<Id,Id>();
        for(B2C_Knowledge_Article_Import__c imp: scope){
            kaIds.put(imp.Id,imp.B2C_Knowledge_Article_Id__c);
        }
        
        //fetching label for laguage codes
        String masterLanguage = Label.B2C_KM_Article_Import_Country;
        List<String> countryCodeList = new List<String>();
        for(String str :masterLanguage.split(',') ){
            countryCodeList.add(str.trim());
        }
        
        //fetching KAV records
        List<Knowledge_Article__kav> kaList = [SELECT Id,Title, PublishStatus, KnowledgeArticleId FROM Knowledge_Article__kav 
                                               WHERE Id IN : kaIds.values() AND Language IN :countryCodeList];
            
        Set<Id> kmId = new Set<id>();
        if(!kaList.isEmpty()){
            for (Knowledge_Article__kav article : kaList) {
                kmId.add(article.KnowledgeArticleId);
                if(article.PublishStatus == 'Draft'){
                    try {
                        KbManagement.PublishingService.publishArticle(article.KnowledgeArticleId, false);
                        System.debug('Published article: ' + article.Title);
                        
                        
                    } catch (Exception e) {
                        System.debug('Failed to publish article: ' + article.Id + ' - ' + e.getMessage());
                    }
                }
            } 
        }
        
        //Generate XML
        if(!kmId.isEmpty()){
            B2C_KM_ArticleImportXMLGeneration xmlGeneration = new B2C_KM_ArticleImportXMLGeneration();
            xmlGeneration.kmArticleXMLGeneration(kmId);
            System.debug('Deleted Articles ID records @@@- '+scope);
            DELETE scope;
        }
    } 
    global void finish(Database.BatchableContext bc) {
        System.debug('Batch publishing completed.');
    }

}