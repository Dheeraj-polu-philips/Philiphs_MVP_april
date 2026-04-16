/**
@Classname		:	B2C_KM_TranslationsStatusControllerTest
@Description	:	This class is written to cover B2C_KM_TranslationsStatusController class code.
@Author			:	Piyush Sharma - September 23, 2022
**/
@isTest
public class B2C_KM_TranslationsStatusControllerTest {
    @testSetup static void setupTestData() {
        
        Locale__c lc = new Locale__c();
        lc.Name = 'en_GB';
        lc.Language__c = 'en';
        lc.Language_Name__c = 'English';
        lc.Translated_Language__c = 'English';
        insert lc;
        
        Locale__c lc1 = new Locale__c();
        lc1.Name = 'pt-br';
        lc1.Language__c = 'pt-br';
        lc1.Language_Name__c = 'Portuguese';
        lc1.Translated_Language__c = 'Portuguese';
        insert lc1;
        
        // Create en_US Language Master Article.
        Knowledge_Article__kav testArticle = new Knowledge_Article__kav();
        testArticle.title = 'Test Article';
        testArticle.Owner__c = userinfo.getUserid();
        testArticle.Article_category__c = 'Frequently Asked Question';
        testArticle.UrlName = 'Testing-Article';
        testArticle.Issue_Type__c = 'Most Popular Questions';
        testArticle.All_CTN_Information__c = 'HD4462/28,HD4463/00';
        insert testArticle;  
        
        // Query en_US Language Master Article and Publish.
        Knowledge_Article__kav kavNew = [SELECT Grant_Group__c, Id, IsMasterLanguage, KnowledgeArticleId, Language, MasterVersionId, PublishStatus FROM Knowledge_Article__kav WHERE UrlName = :'Testing-Article' LIMIT 1];
        KbManagement.PublishingService.publishArticle(kavNew.KnowledgeArticleId, true);
        
        // Query en_US Language Master Article and Submit for Translation of en_GB Language.
        Knowledge_Article__kav kavNew1 = [SELECT Grant_Group__c, Id, IsMasterLanguage, KnowledgeArticleId, Language, MasterVersionId, PublishStatus FROM Knowledge_Article__kav WHERE UrlName = :'Testing-Article' LIMIT 1];
        User runAsUser = B2C_KM_TestDataUtility.getUser();
        String tranId = KbManagement.PublishingService.submitForTranslation(kavNew1.KnowledgeArticleId, 'en_GB', runAsUser.Id, DateTime.now().addDays(7)); 
        
        SDL_TMS__Project__c stp = new SDL_TMS__Project__c();
        stp.Name = 'Testing Project';
        stp.SDL_TMS__Status__c = 'Preparing';
        insert stp;
        
        Knowledge_Article__kav kavEnGB = [SELECT Id FROM Knowledge_Article__kav WHERE UrlName = :'Testing-Article' AND IsMasterLanguage = false LIMIT 1];
        System.debug('tranId >> ' + kavEnGB.Id);
        
        SDL_TMS__Translation_History__c stth = new SDL_TMS__Translation_History__c();
        stth.SDL_TMS__Record_Id__c = kavEnGB.Id;
        stth.SDL_TMS__Project__c = stp.Id;
        stth.SDL_TMS__Target_Language__c = 'en';
        stth.SDL_TMS__Status__c = 'Preparing';
        insert stth;
        
        SDL_TMS__Translation_History__c stth1 = new SDL_TMS__Translation_History__c();
        stth1.SDL_TMS__Record_Id__c = kavEnGB.Id;
        stth1.SDL_TMS__Project__c = stp.Id;
        stth1.SDL_TMS__Target_Language__c = 'pt-br';
        stth1.SDL_TMS__Status__c = 'Preparing';
        insert stth1;
        
    }
    
    public static testMethod void testPublishArticle() {
        // Query en_US (Master Article) and en_GB (Translation Article) and execute batch.
        Knowledge_Article__kav kavTrans = [SELECT Id FROM Knowledge_Article__kav WHERE IsMasterLanguage = true LIMIT 1];
        Test.startTest();
        B2C_KM_TranslationsStatusController.getTranslationStatus(kavTrans.Id);
        Test.stopTest(); 
    }
    
}