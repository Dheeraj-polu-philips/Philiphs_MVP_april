/**
@Classname :      B2C_KM_MassOperationTranslationSchedule
@Description :    This class is written for adding new CTN's to an existing translated article.
@Author:          Subhrajyoti
@Created Date :   26/2/2016
@Modified by:      
@modified on:    
**/


public With Sharing class B2C_KM_MassOperationTranslationSchedule implements Queueable 
{
    public List<Knowledge_Article__kav> translationKA;
    public string selectedproduct;
    public Set<Id> publishedTranslationKA = new Set<Id>();
    public Map<Id,Decimal> masterVerCountMap; //BUG FIX: 2881303
    Map<String,Knowledge_Article__kav> mapofdrafttranslation = new Map<String,Knowledge_Article__kav>();
    List<Knowledge_Article__kav> updatedraft = new List<Knowledge_Article__kav>();
    List<Knowledge_Article__kav> updatepublished = new List<Knowledge_Article__kav>();
    Set<String> ArticleId = new Set<String>();
    List<Knowledge_Article__KAV> LstArticle = new List<Knowledge_Article__KAV>();

    public B2C_KM_MassOperationTranslationSchedule(List<Knowledge_Article__kav> translationKA,String selectedproduct, Map<Id,Decimal> masterVerCntMap) 
    {
        this.translationKA = translationKA;
        this.selectedproduct = selectedproduct;
        this.masterVerCountMap = masterVerCntMap;
    }
    public void execute(QueueableContext context) 
    {
        B2C_KM_MassOperationController.bypassTriggerValidation = True;
        if(translationKA != null && !translationKA.isEmpty())
        {    
            for(Knowledge_Article__kav translationalias:translationKA)
            {
                if(translationalias.PublishStatus == 'Draft')
                {
                    translationalias.All_CTN_Information__c = (translationalias.All_CTN_Information__c == null?selectedproduct : translationalias.All_CTN_Information__c + ', ' + selectedproduct);
                    translationalias.Assigned_Products_Count__c = masterVerCountMap.get(translationalias.KnowledgeArticleId); // BUG FIX: 2881303
                    updatedraft.add(translationalias);
                }
                else if(translationalias.PublishStatus == 'Online')
                {
                    Knowledge_Article__kav newversion = new Knowledge_Article__kav() ; 
                    newversion.id = KbManagement.PublishingService.editPublishedTranslation(translationalias.knowledgearticleID,translationalias.language,true);
                    newversion.All_CTN_Information__c = (translationalias.All_CTN_Information__c == null?selectedproduct : translationalias.All_CTN_Information__c + ', '+ selectedproduct);
                    newversion.Assigned_Products_Count__c = masterVerCountMap.get(translationalias.KnowledgeArticleId); // BUG FIX: 2881303
                    updatepublished.add(newversion);
                }
            }
            if(updatedraft != null && !updatedraft.isEmpty())
            {
                try{
                    update updatedraft;
                }
                catch(Exception ex){
                    System.debug(ex.getMessage());
                }
            }
            if(updatepublished != null && !updatepublished.isEmpty())
            {
                try{
                    update updatepublished;
                }
                catch(Exception ex){
                    System.debug(ex.getMessage());
                }
                for(Knowledge_Article__KAV articlelalias :updatepublished)
                {                     
                        KbManagement.PublishingService.completeTranslation(articlelalias.id);                            
                }
            }
        }
    }
    
}