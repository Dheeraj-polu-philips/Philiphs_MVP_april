@isTest 
public class B2c_updateCTNCallingMethodTest {

    static testMethod void testMethodbatch() 
    {
          	Knowledge_Article__kav kaRecord = new Knowledge_Article__kav();
            kaRecord.Title = 'Test';
            kaRecord.body1__c = 'test/r/n test';
            kaRecord.UrlName = 'Test896986';
            kaRecord.All_CTN_Information__c = 'SC1981/0, HD7810/12';
            kaRecord.Article_category__c = 'Instructions';        
            kaRecord.Issue_Type__c = 'Repair';     
            kaRecord.Article_Ranking__c = '50'; 
            kaRecord.Language = 'en_US';
            kaRecord.Grant_Group__c = 'Woox';
            kaRecord.Owner__c= Userinfo.getUserid();
            kaRecord.Video1__c = 'https://example.com/video.mp4';          
            kaRecord.Image1__c = 'https://example.com/Image.jpeg';  
            insert kaRecord;
            System.debug(kaRecord.id+'******');
            Knowledge_Article__kav kn = [select KnowledgeArticleId,ArticleNumber from Knowledge_Article__kav where id =: kaRecord.id ];
            System.debug('*&*&^*&'+kn.KnowledgeArticleId+'^^^^^^^^'+kn.ArticleNumber);
            Temp_Object_Article_Number__c tem = new Temp_Object_Article_Number__c();
            tem.Name  = kn.ArticleNumber;
            tem.Article_Number__c = kn.ArticleNumber;
            insert tem;
            KbManagement.PublishingService.publishArticle(kn.KnowledgeArticleId, true);
        //translation
           String articleId =kn.KnowledgeArticleId;
            String language = 'fr';
            String assigneeId = UserInfo.getUserId();
            Datetime dueDate = Datetime.newInstanceGmt(2012, 12,1);
            String id = KbManagement.PublishingService.submitForTranslation(articleId, language, assigneeId,dueDate );
            KbManagement.PublishingService.completeTranslation(id);
        
        
        test.startTest();
        	B2c_updateCTNCallingMethod callbatchtest = new B2c_updateCTNCallingMethod();
            callbatchtest.callBatch();
        test.stopTest();
        
           }
    
}