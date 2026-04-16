public without sharing class B2c_updateCTNCallingMethod {

    public void callBatch()
    {
        //get All articleNumber Affected
         List<Temp_Object_Article_Number__c> articleno = [select Article_Number__c from Temp_Object_Article_Number__c LIMIT 50000];
         Set<String> articleNumber = new Set<String>();
         for(Temp_Object_Article_Number__c artno : articleno)
         {
             articleNumber.add(artno.Article_Number__c);
         }
        System.debug('******'+articleNumber);
         List<Knowledge_Article__kav> knart =  [SELECT KnowledgeArticleId,All_CTN_Information__c,ArticleNumber,
                                                isMasterLanguage FROM Knowledge_Article__kav
                                                where ArticleNumber IN: articleNumber AND PublishStatus = 'Online' 
                                                AND isMasterLanguage =true
                                                ];
        
       Map<Id,String> knwid = new Map<Id,String>();
       for(Knowledge_Article__kav kn : knart)
       {
           knwid.put(kn.KnowledgeArticleId,kn.All_CTN_Information__c);
       }
       System.debug('&&&&&&'+knwid);
       Set<Id> knwids =  new Set<Id>();
       knwids = knwid.keySet();
       
        B2C_updateCTNonTranslation call = new B2C_updateCTNonTranslation(knwid);
        database.executeBatch(call,1);
    }
    
    
}