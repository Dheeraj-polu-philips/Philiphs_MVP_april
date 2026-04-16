/**
@Classname :       B2C_KM_TranslationsBatchClassTest 
@Description :     This test class is written to cover B2C_KM_TranslationsBatchClass. 
@Author:           Sayali Jogee
@Last Modified:    May-2023
**/

@isTest(SeeAllData=false)
public class B2C_KM_TranslationsBatchClassTest {
    
    @isTest
    static void testKmTranslationBatch(){      
        User runAsUser = B2C_KM_TestdataUtility.getUser();     
        Map<Id,String>  mapofIdAndLanguage = new Map<Id,String>();
        
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();
        list <Knowledge_Article__kav> kaRecordList1 = new list<Knowledge_Article__kav>();
        kaRecordList1 = B2C_KM_TestDataUtility.KARecordList();
        kaRecordList.add(kaRecordList1[0]);
        insert kaRecordList;
        
        
        List<Knowledge_Article__kav> insertedTestkav = [Select id, ArticleNumber, Owner_Name__c,All_CTN_Information__c, Article_category__c, Title,ismasterLanguage,KnowledgeArticleId,publishstatus,Language from Knowledge_Article__kav where Language = 'en_US' and Publishstatus='Draft'];
        KbManagement.PublishingService.publishArticle(insertedTestkav[0].KnowledgeArticleId , true);
        system.debug('insertedTestkav-->'+insertedTestkav);
        
        String articleId1 = insertedTestkav[0].KnowledgeArticleId;
        String language1 = 'nl_NL';
        String assigneeId = runAsUser.id;
        Datetime dueDate = Datetime.newInstanceGmt(2012, 12,1);
        String id1 = KbManagement.PublishingService.submitForTranslation(articleId1 , language1, assigneeId, dueDate);
        KbManagement.PublishingService.completeTranslation(id1);
        Knowledge_Article__kav insertedTestkavcheck3 = [Select id,All_CTN_Information__c,language,ismasterLanguage,KnowledgeArticleId,publishstatus from Knowledge_Article__kav where ID = :id1];
        
        
        mapofIdAndLanguage.put(insertedTestkav[0].id,insertedTestkavcheck3.language);
         system.debug('All ctn Info-->'+insertedTestkav[0].All_CTN_Information__c);
        test.startTest();
        B2C_KM_TranslationsBatchClass  con = new B2C_KM_TranslationsBatchClass(mapofIdAndLanguage,insertedTestkav[0].All_CTN_Information__c,2);
        Database.executeBatch(con,1);
        test.stopTest();
    }
}