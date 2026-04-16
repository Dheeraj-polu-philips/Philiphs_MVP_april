/**
@Classname      :   B2C_KM_BLMigrationGenericTest
@Description    :   This class is written to cover B2C_KM_BLMigrationGeneric class code.
@Author         :   Piyush Sharma - May 17, 2021
**/
@isTest
public class B2C_KM_BLMigrationGenericTest {
    public static testMethod void testPublishArticle() {
        // Get Master Product form Static Resource.
        List<Master_Product__c> masterProductList = Test.loadData(Master_Product__c.sObjectType, 'MasterProductData');
        
        // Create en_US Language Master Article With available Grant Group in Salesforce.
        Knowledge_Article__kav testArticle = new Knowledge_Article__kav();
        testArticle.title = 'Test Article';
        testArticle.Owner__c = userinfo.getUserid();
        testArticle.Article_category__c = 'Frequently Asked Question';
        testArticle.UrlName = 'Testing-Article';
        testArticle.Issue_Type__c = 'Most Popular Questions';
        testArticle.All_CTN_Information__c = 'HD4462/28,HD4463/00';
        testArticle.Grant_Group__c = 'Sagem';
        insert testArticle;  
        
        // Create Knowledge_Article__DataCategorySelection that having ParentId of created Article.
        Knowledge_Article__DataCategorySelection newDC = new Knowledge_Article__DataCategorySelection();
        newDC.DataCategoryGroupName = 'Grant_Group';
        newDC.DataCategoryName = 'Sagem';
        newDC.ParentId = testArticle.Id;
        insert newDC;
        
        // Query en_US Language Master Article and Publish.
        Knowledge_Article__kav kavNew = [SELECT Id, KnowledgeArticleId FROM Knowledge_Article__kav WHERE UrlName = :'Testing-Article' LIMIT 1];
        KbManagement.PublishingService.publishArticle(kavNew.KnowledgeArticleId, true);
        
        // Query nl_NL Language Translation Article and Submit to Complete Translation.
        User runAsUser = B2C_KM_TestDataUtility.getUser();
        String tranId = KbManagement.PublishingService.submitForTranslation(kavNew.KnowledgeArticleId, 'nl_NL', runAsUser.Id, DateTime.now().addDays(7));
        Knowledge_Article__kav kavTrans2 = [SELECT Grant_Group__c, Id, IsMasterLanguage, KnowledgeArticleId, Language, MasterVersionId, PublishStatus FROM Knowledge_Article__kav WHERE IsMasterLanguage = False LIMIT 1];
        kavTrans2.Grant_Group__c = 'Sagem';
        kavTrans2.Article_category__c = 'Frequently Asked Question';
        kavTrans2.Owner__c = userinfo.getUserid();
        update kavTrans2;
        KbManagement.PublishingService.completeTranslation(kavTrans2.Id);
        
        // Query Articles and execute B2C_KM_BLMigrationGeneric batch.
        List<Knowledge_Article__kav>  kArticles = [SELECT
                                                   Grant_Group__c, Id, IsMasterLanguage, KnowledgeArticleId,
                                                   Language, MasterVersionId, PublishStatus
                                                   FROM Knowledge_Article__kav
                                                  ];
        
        Test.startTest();
        B2C_KM_BLMigrationGeneric articleMigration = new B2C_KM_BLMigrationGeneric();
        Id batchId = Database.executeBatch(articleMigration);
        Test.stopTest();  
    }
    
    public static testMethod void testDraftTransArticle() {
        // Get Master Product form Static Resource.
        List<Master_Product__c> masterProductList = Test.loadData(Master_Product__c.sObjectType, 'MasterProductData');
        
        // Create en_US Language Master Article With available Grant Group in Salesforce.
        Knowledge_Article__kav testArticle = new Knowledge_Article__kav();
        testArticle.title = 'Test Article';
        testArticle.Owner__c = userinfo.getUserid();
        testArticle.Article_category__c = 'Frequently Asked Question';
        testArticle.UrlName = 'Testing-Article';
        testArticle.Issue_Type__c = 'Most Popular Questions';
        testArticle.All_CTN_Information__c = 'HD4462/28,HD4463/00';
        testArticle.Grant_Group__c = 'Sagem';
        insert testArticle;  
        
        // Create Knowledge_Article__DataCategorySelection that having ParentId of created Article.
        Knowledge_Article__DataCategorySelection newDC = new Knowledge_Article__DataCategorySelection();
        newDC.DataCategoryGroupName = 'Grant_Group';
        newDC.DataCategoryName = 'Sagem';
        newDC.ParentId = testArticle.Id;
        insert newDC;
        
        // Query en_US Language Master Article and Publish.
        Knowledge_Article__kav kavNew = [SELECT Id, KnowledgeArticleId FROM Knowledge_Article__kav WHERE UrlName = :'Testing-Article' LIMIT 1];
        KbManagement.PublishingService.publishArticle(kavNew.KnowledgeArticleId, true);
        
        // Query nl_NL Language Translation Article and Submit to Complete Translation.
        User runAsUser = B2C_KM_TestDataUtility.getUser();
        String tranId = KbManagement.PublishingService.submitForTranslation(kavNew.KnowledgeArticleId, 'nl_NL', runAsUser.Id, DateTime.now().addDays(7));
        Knowledge_Article__kav kavTrans2 = [SELECT Grant_Group__c, Id, IsMasterLanguage, KnowledgeArticleId, Language, MasterVersionId, PublishStatus FROM Knowledge_Article__kav WHERE IsMasterLanguage = False LIMIT 1];
        kavTrans2.Grant_Group__c = 'Sagem';
        kavTrans2.Article_category__c = 'Frequently Asked Question';
        kavTrans2.Owner__c = userinfo.getUserid();
        update kavTrans2;
        
        // Query Articles and execute B2C_KM_BLMigrationGeneric batch.
        List<Knowledge_Article__kav>  kArticles = [SELECT
                                                   Grant_Group__c, Id, IsMasterLanguage, KnowledgeArticleId,
                                                   Language, MasterVersionId, PublishStatus
                                                   FROM Knowledge_Article__kav
                                                  ];
        
        Test.startTest();
        B2C_KM_BLMigrationGeneric articleMigration = new B2C_KM_BLMigrationGeneric();
        Id batchId = Database.executeBatch(articleMigration);
        Test.stopTest();  
    }
    
    public static testMethod void testDraftArticle() {
        // Get Master Product form Static Resource.
        List<Master_Product__c> masterProductList = Test.loadData(Master_Product__c.sObjectType, 'MasterProductData');
        
        // Create en_US Language Master Article With available Grant Group in Salesforce.
        Knowledge_Article__kav testArticle = new Knowledge_Article__kav();
        testArticle.title = 'Test Article';
        testArticle.Owner__c = userinfo.getUserid();
        testArticle.Article_category__c = 'Frequently Asked Question';
        testArticle.UrlName = 'Testing-Article';
        testArticle.Issue_Type__c = 'Most Popular Questions';
        testArticle.All_CTN_Information__c = 'HD4462/28,HD4463/00';
        testArticle.Grant_Group__c = 'Sagem';
        insert testArticle;  
        
        // Create Knowledge_Article__DataCategorySelection that having ParentId of created Article.
        Knowledge_Article__DataCategorySelection newDC = new Knowledge_Article__DataCategorySelection();
        newDC.DataCategoryGroupName = 'Grant_Group';
        newDC.DataCategoryName = 'Sagem';
        newDC.ParentId = testArticle.Id;
        insert newDC;
        
        
        // Query Articles and execute B2C_KM_BLMigrationGeneric batch.
        List<Knowledge_Article__kav>  kArticles = [SELECT
                                                   Grant_Group__c, Id, IsMasterLanguage, KnowledgeArticleId,
                                                   Language, MasterVersionId, PublishStatus
                                                   FROM Knowledge_Article__kav
                                                  ];
        
        Test.startTest();
        B2C_KM_BLMigrationGeneric articleMigration = new B2C_KM_BLMigrationGeneric();
        Id batchId = Database.executeBatch(articleMigration);
        Test.stopTest();  
    }
    
    
}