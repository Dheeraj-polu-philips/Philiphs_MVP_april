/**
@Class Name:       B2C_KM_ArticleTranslationPublisher 
@Description :     This class to support trigger which is written to Handle Knowledge updates.
@Author:           Sujit
@Last Modified:    1/30/2019   Last Modified By : Sujit -Publish translations based on Aux status
**/
public class B2C_KM_ArticleTranslationPublisher implements Queueable {
    public Static Boolean isExec = false; 
    //public final Id articleId;
    public final List<Knowledge_Article__KAV> kaList = new List<Knowledge_Article__KAV>();
    public B2C_KM_ArticleTranslationPublisher  (List<Knowledge_Article__KAV> kaNew)
    {
        //articleId= input;
        for(Knowledge_Article__KAV ka:kaNew)
        {
            kaList.add(ka);
        }
    }
    public void execute(QueueableContext context)
    {
        //Block 1 - Publish translation
        Set<Id> setofKnowledgeArticleId = new Set<Id>();
        Map<Id,Knowledge_Article__KAV> mapofDraftMaster = new Map<Id,Knowledge_Article__KAV>();
        for(Knowledge_Article__kav ka : kaList){
             setofKnowledgeArticleId.add(ka.KnowledgeArticleId);   
        }
        if(!Test.isRunningTest()){
            for(Knowledge_Article__KAV draftmaster : [Select id,KnowledgeArticleId from Knowledge_Article__KAV where KnowledgeArticleId in: setofKnowledgeArticleId and PublishStatus=:'Draft' and IsMasterLanguage = true]){
             mapofDraftMaster.put(draftmaster.KnowledgeArticleId,draftmaster);
            }
        }
        System.debug('Article'+kaList);
        for(Knowledge_Article__kav ka :kaList){
            if(ka.SDL_Status__c == 'SDL Translation Completed' && ka.IsMasterLanguage == False){
                if(! mapofDraftMaster.containsKey(ka.KnowledgeArticleId)){
                    KbManagement.PublishingService.completeTranslation(ka.Id);
                    }
                }
            }
    
        }
    //End Block 1

    
    
}