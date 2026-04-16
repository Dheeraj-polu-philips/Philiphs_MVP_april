/*=========================================================================================================================================================================
*Class        :  B2C_DA_KM_ArticleMigration_Test
*Author           :  Abhinaba Poddar/Prashant Chordia
*Version      :   1.0
*Description      :  US869859 - This class is written to validate the classes: B2C_DA_KM_ArticleMigration & B2C_DA_KM_Translated_ArticleMigration
*Created Date     :  30-Sep-2020
*Iteration      :   1.1
* Date Modified             Modified By             Description of the update
21-Oct-2020             Abhinaba Poddar         Added logic to test errors in Error Log object as per US958852
===========================================================================================================================================================================*/

@isTest
private class B2C_DA_KM_ArticleMigration_Test {
    @testSetup 
    static void setup() {
        List<Knowledge_Article__kav> articlesToBeUpdated_Draft = new List<Knowledge_Article__kav>();
    List<Knowledge_Article__kav> articlesToBeUpdated_Published = new List<Knowledge_Article__kav>();
        List<Knowledge_Article__kav> articlesToBeTranslated_Published = new List<Knowledge_Article__kav>();
        List<String> Translated_ArticlesLst = new List<String>();
        String PublishedTranslated_articleId = '';
        List<Knowledge_Article__kav> articles_Locked = new List<Knowledge_Article__kav>();
    
    // create 10 published articles
        articlesToBeUpdated_Published = B2C_DA_Utility.createPublishedArticles();
        insert articlesToBeUpdated_Published;
    
        articlesToBeUpdated_Published = [SELECT KnowledgeArticleId,AssignedToId from Knowledge_Article__kav Where Title LIKE 'PUBLISHED%'];
    for(Knowledge_Article__kav k: articlesToBeUpdated_Published){
      KbManagement.PublishingService.publishArticle(k.KnowledgeArticleId, true);
    }
    
    
        //insert 10 translated articles
        for(Knowledge_Article__kav k: articlesToBeUpdated_Published){
          PublishedTranslated_articleId = KbManagement.PublishingService.submitForTranslation(k.KnowledgeArticleId, 'nl_NL', k.AssignedToId, DateTime.now());
      Translated_ArticlesLst.add(PublishedTranslated_articleId);
        }
        articlesToBeTranslated_Published = [SELECT Id,Title,KnowledgeArticleId,Grant_Group__c,Business_Group_Code__c,Article_category__c,Issue_Type__c,Owner__c from Knowledge_Article__kav Where Language = 'nl_NL'];
        articlesToBeTranslated_Published = B2C_DA_Utility.createTranslatedArticles(articlesToBeTranslated_Published);
        
        update articlesToBeTranslated_Published;
        
        //publish the 10 newly created translated articles
        for(String s: Translated_ArticlesLst){
            KbManagement.PublishingService.completeTranslation(s);
        }
    }
  
    static testmethod void test() {        
        Test.startTest();
        B2C_DA_KM_ArticleMigration ArticleMigration = new B2C_DA_KM_ArticleMigration();
        Id batchId = Database.executeBatch(ArticleMigration);
        Test.stopTest();
    }
    
}