/**
@Classname      :   B2C_KM_SyncMAGCodeTest
@Description    :   This class is written to cover code coverage of class B2C_KM_SyncMAGCode.
@Author         :   Piyush Sharma - August 27, 2021.
**/
@isTest
public class B2C_KM_SyncMAGCodeTest {
	@testSetup static void setupTestData() {
        // Create en_US Language Master Article.
        Knowledge_Article__kav testArticle = new Knowledge_Article__kav();
        testArticle.title = 'Test Article';
        testArticle.Owner__c = userinfo.getUserid();
        testArticle.Article_category__c = 'Frequently Asked Question';
        testArticle.UrlName = 'Testing-Article';
        testArticle.Issue_Type__c = 'Most Popular Questions';
        testArticle.All_CTN_Information__c = 'HD4462/28,HD4463/00';
        testArticle.Main_Article_Group_Code__c = 'E11';
        insert testArticle;  
        
        // Query en_US Language Master Article and Publish.
        Knowledge_Article__kav kavNew = [SELECT Grant_Group__c, Id, IsMasterLanguage, KnowledgeArticleId, Language, MasterVersionId, PublishStatus FROM Knowledge_Article__kav WHERE UrlName = :'Testing-Article' LIMIT 1];
        KbManagement.PublishingService.publishArticle(kavNew.KnowledgeArticleId, true);
        
        // Query en_US Language Master Article and Submit for Translation of en_GB Language.
        Knowledge_Article__kav kavNew1 = [SELECT Grant_Group__c, Id, IsMasterLanguage, KnowledgeArticleId, Language, MasterVersionId, PublishStatus FROM Knowledge_Article__kav WHERE UrlName = :'Testing-Article' LIMIT 1];
        User runAsUser = B2C_KM_TestDataUtility.getUser();
        String tranId = KbManagement.PublishingService.submitForTranslation(kavNew1.KnowledgeArticleId, 'en_GB', runAsUser.Id, DateTime.now().addDays(7)); 
        
        // Query en_GB Language Translation Article and update All_CTN_Information__c make difference from master version.
        Knowledge_Article__kav kavTrans = [SELECT Grant_Group__c, Id, IsMasterLanguage, KnowledgeArticleId, Language, MasterVersionId, PublishStatus FROM Knowledge_Article__kav WHERE Id = :tranId LIMIT 1];
        kavTrans.title = 'Test Article';
        kavTrans.Owner__c = userinfo.getUserid();
        kavTrans.Article_category__c = 'Frequently Asked Question';
        kavTrans.UrlName = 'Testing-Article';
        kavTrans.Issue_Type__c = 'Most Popular Questions';
        testArticle.Main_Article_Group_Code__c = 'E11';
        kavTrans.All_CTN_Information__c = 'HD4462/28';
        update kavTrans;
        
        // Query en_GB Language Translation Article and Submit to Complete Translation.
        Knowledge_Article__kav kavTrans2 = [SELECT Grant_Group__c, Id, IsMasterLanguage, KnowledgeArticleId, Language, MasterVersionId, PublishStatus FROM Knowledge_Article__kav WHERE IsMasterLanguage = False LIMIT 1];
        KbManagement.PublishingService.completeTranslation(kavTrans2.Id);
    }
    
    public static testMethod void testPublishArticle() {
        Test.startTest();
        Knowledge_Article__kav kavTrans = [SELECT Id, KnowledgeArticleId, PublishStatus, ArticleNumber
                                           FROM Knowledge_Article__kav LIMIT 1];
        B2C_KM_SyncMAGCode.UpdateMAGCode(kavTrans.ArticleNumber, 'E12');
        Test.stopTest(); 
    }
}