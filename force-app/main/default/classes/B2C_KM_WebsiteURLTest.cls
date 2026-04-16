/**
@Classname:		B2C_KM_WebsiteURLTest
@Description:	Test class for Apex class - B2C_KM_WebsiteURL.
@Author:		Piyush Sharma / Shivam 
@Modified: 		04/10/2021 - Created
**/
@istest
public class B2C_KM_WebsiteURLTest {
	@testSetup static void setupTestData() {
        // Create en_US Language Master Article.
        Knowledge_Article__kav testArticle = new Knowledge_Article__kav();
        testArticle.title = 'Test Article';
        testArticle.Owner__c = userinfo.getUserid();
        testArticle.Article_category__c = 'Frequently Asked Question';
        testArticle.UrlName = 'Testing-Article-11';
        testArticle.Issue_Type__c = 'Most Popular Questions';
        testArticle.All_CTN_Information__c = 'HD4462/28,HD4463/00';
        insert testArticle;  
        
        // Query en_US Language Master Article and Publish.
        Knowledge_Article__kav kavNew = [SELECT ArticleNumber, Id, IsMasterLanguage, KnowledgeArticleId, Language, MasterVersionId, PublishStatus FROM Knowledge_Article__kav WHERE UrlName = :'Testing-Article-11' LIMIT 1];
        KbManagement.PublishingService.publishArticle(kavNew.KnowledgeArticleId, true);
        
        // Creating Knowledge based history Article
        AEM_Article_Publication_Check__c testPkbh = new AEM_Article_Publication_Check__c();
        testPkbh.Knowledge_Article__c = testArticle.id;
        testPkbh.Article_URL__c = '';
        testPkbh.Article_Number__c = kavNew.ArticleNumber;
        testPkbh.Locale__c = 'en_US';
        testPkbh.Publication_Date__c='2019-09-24T05:46:10.221+02:00';
        testPkbh.Status__c = 'New';
        insert testPkbh;
    }
    
    public static testMethod void testURLUpdateArticle() {
        Test.startTest();
        B2C_KM_WebsiteURL articleURLUpdate = new B2C_KM_WebsiteURL();
        Id batchId = Database.executeBatch(articleURLUpdate);
        Test.stopTest(); 
        Boolean isBatchId = batchId != null || batchId != '' ? true : false;
        System.assertEquals(true, isBatchId);
    }
}