/**
@Classname :       B2C_KM_TranslationsBatchClass
@Description :     This batch class will run only when there are more than 15 translations in a single article and update ctn info on the translations.
@Author:           Sayali Jogee
@Last Modified:    May-2023
**/

global class B2C_KM_TranslationsBatchClass implements Database.Batchable<SObject>, Database.Stateful{
    
    List<Id> KaList = new List<Id>();
    Map<Id,String>  mapofIdAndLanguage = new Map<Id,String>();
    String ChosenArticleCTNInfo;
    Decimal chosenArtAssignPrdCount;
    
    List<Knowledge_Article__kav> ctnUpdatedOnlineTranslationList = new List< Knowledge_Article__kav>();
    
    global B2C_KM_TranslationsBatchClass(Map<Id,String> mapIdAndlang, String chosenArtCTNInfo, Decimal ChosenassignPrdCnt){
        KaList.addAll(mapIdAndlang.keySet());
        mapofIdAndLanguage = mapIdAndlang;
        ChosenArticleCTNInfo = chosenArtCTNInfo;
        chosenArtAssignPrdCount = ChosenassignPrdCnt;
    }
    
    global List<Knowledge_Article__kav> start(Database.BatchableContext BC) { 
        List<Knowledge_Article__kav> listKM = [Select Id,knowledgearticleID,Owner__r.email,Title From Knowledge_Article__kav where ID IN : KaList];
        return listKM;
    }
    
    global void execute(Database.BatchableContext BC, List<Knowledge_Article__kav> scope) {
        System.debug('knowList-inside execute-->'+scope);
        
        try {            
            for(Knowledge_Article__kav knVal: scope){
                Knowledge_Article__kav newversion = new Knowledge_Article__kav() ; 
                B2C_CheckRecursive.StopTrigger = FALSE;
                newversion.id = KbManagement.PublishingService.editPublishedTranslation(knVal.knowledgearticleID,mapofIdAndLanguage.get(knVal.id),false);
                newversion.All_CTN_Information__c= ChosenArticleCTNInfo;
                newversion.Assigned_Products_Count__c = chosenArtAssignPrdCount;
                ctnUpdatedOnlineTranslationList.add(newversion);
            }
            
            
        } 
        catch(Exception e) 
        {
            System.debug(e);
        }        
    }   
     
    global void finish(Database.BatchableContext BC) {
        
        if(ctnUpdatedOnlineTranslationList!=null && !ctnUpdatedOnlineTranslationList.isEmpty()) {
            try {
                List<Database.SaveResult> ctnUpdatedTranslationListResult= Database.update(ctnUpdatedOnlineTranslationList,false);  
            }catch(DmlException updatedFailedException) {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Please check your translations'));
            }               
            for(Knowledge_Article__kav publishTranlatedArticleLoopVar: ctnUpdatedOnlineTranslationList) {
                KbManagement.PublishingService.completeTranslation(publishTranlatedArticleLoopVar.id); 
            }
        } 
     
    }
    
    
}