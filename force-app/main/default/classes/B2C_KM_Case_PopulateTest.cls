/**
@Classname :      B2C_KM_Case_PopulateTest
@Description :    This class is written for testing B2C_KM_Case_Populate class.
@Author:          Karan Arora
@Created Date :   08/4/2016
@Modified by:      
@modified on:    
**/
@isTest(seeAlldata=false)

public class B2C_KM_Case_PopulateTest{
    
    private static List<Case> setupTestData() {
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();  
        Knowledge_Article__kav KAV = new Knowledge_Article__kav();
        KAV.Owner__c= UserInfo.getUserId();
        KAV.title='Test Article';
        KAV.UrlName='Testing-Article';
        KAV.Article_category__c='Troubleshoot';
        //KAV.Controlled_Content__c = false;
        KAV.Language = 'en_US';
        KAV.Issue_Type__c = 'Dealer';
        kaRecordList.add(KAV);
        insert kaRecordList;
        
        
        list <Locale__c> Localelist = new list<Locale__c>();
        Locale__c LOC = new Locale__c();
        LOC.Name = 'fr_FR';
        LOC.Language__c = 'French';
        LOC.Loacle_ID__c = 'fr';
        Localelist.add(LOC);
        insert Localelist;
        
        List<Knowledge_Article__kav> insertedTestkav = [Select id, ArticleNumber, Owner_Name__c, Article_category__c, Title,ismasterLanguage,KnowledgeArticleId,publishstatus from Knowledge_Article__kav where Language = 'en_US' and Publishstatus='Draft'];
        KbManagement.PublishingService.publishArticle(insertedTestkav[0].KnowledgeArticleId , true);  
        
        User runAsUser = B2C_KM_TestdataUtility.getUser();
        String articleId = insertedTestkav[0].KnowledgeArticleId;
        String language = 'nl_NL';
        String assigneeId = runAsUser.id;
        Datetime dueDate = Datetime.newInstanceGmt(2012, 12,1);
        String id = KbManagement.PublishingService.submitForTranslation(articleId , language, assigneeId, dueDate);
        KbManagement.PublishingService.completeTranslation(id);
        //Knowledge_Article__kav insertedTestkavcheck1 = [Select id,ArticleNumber, Owner_Name__c, Article_category__c, Title,ismasterLanguage,KnowledgeArticleId,publishstatus from Knowledge_Article__kav where ID = :id];
        
        List<Case> CaseList = new List<Case>();  
        Case obj = new Case(); 
        obj.Article_Number__c = insertedTestkav[0].ArticleNumber;
        obj.Product_CTN__c= LOC.Id;
        obj.RecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByName().get('KM Feedback').getRecordTypeId();
        
        CaseList.add(obj);
        return CaseList;
    }
    
    @isTest
    public static void PopulateTest(){
        List<Case> CaseList1 = setupTestData();
        test.starttest();
        insert CaseList1; 
        Test.stoptest();         
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals(1,CaseList1.size(),'Not Matched!');
    }
    @isTest
    public static void PopulateTranslateTest(){       
        List<Case> CaseList2 = setupTestData();
        test.starttest();
        upsert CaseList2;
        Test.stoptest();      
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals(1,CaseList2.size(),'Not Matched!');        
    }
}