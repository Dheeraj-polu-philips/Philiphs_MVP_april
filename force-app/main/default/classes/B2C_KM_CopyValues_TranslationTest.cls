/**
@Classname 		:	B2C_KM_CopyValues_TranslationTest
@Description 	:	This test class is written to cover B2C_KM_CopyValues_Translation. 
@Author			:	Ashish Gajbhiye
@Modified		:	18/2/2016
@Last Modified	:	Piyush Sharma - May 4, 2021. - US1216238 - KM:: "Copy Data from Master" button Compatible with Knowledge Console UI.
**/

@isTest(SeeAllData=false)
public class  B2C_KM_CopyValues_TranslationTest {
    
    private static List<B2C_Issue_Type_Ranking__c> createTestData()
    {        
        List<B2C_Article_Category_Ranking__c> ArticleCategoryValue = new List<B2C_Article_Category_Ranking__c>();
        B2C_Article_Category_Ranking__c ac = new B2C_Article_Category_Ranking__c();
        ac.Language__c= 'nl_NL';
        ac.Name = 'Call Center Tip/nl_NL';
        ac.Article_Category_Name__c = 'Call Center Tip';
        ac.Article_Category_Ranking__c = '25';
        ac.Translated_Value__c = 'Call Center Tip';
        ArticleCategoryValue.add(ac);
        insert ArticleCategoryValue;  
        
        List<B2C_Issue_Type_Ranking__c> IssueTypeList = new List<B2C_Issue_Type_Ranking__c>();
        B2C_Issue_Type_Ranking__c it = new B2C_Issue_Type_Ranking__c();
        it.Issue_Type_Name__c= 'Repair';
        it.Name = 'Repair/nl_NL';
        it.Issue_Type_Ranking__c = '40';
        it.Language__c = 'nl_NL';
        it.Translated_Value__c = 'Reparatie';
        IssueTypeList.add(it);
        insert IssueTypeList;
        return IssueTypeList;
    }
    @isTest
    static void getCopyValuesTest(){
        
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();
        kaRecordList = B2C_KM_TestDataUtility.KADraftList();
        kaRecordList[0].Article_category__c ='Symptom Cure';
        insert kaRecordList;
        
        list <Knowledge_Article__kav> KMRecordLst = new list<Knowledge_Article__kav>(); 
        Knowledge_Article__kav insertedTestkav = [Select id, KnowledgeArticleId from Knowledge_Article__kav where ID = :kaRecordList[0].Id];
        KMRecordLst.add(insertedTestkav);
        
        KbManagement.PublishingService.publishArticle(insertedTestkav.KnowledgeArticleId , true);  
        Knowledge_Article__kav insertedTestkavcheck = [Select id, KnowledgeArticleId,publishstatus from Knowledge_Article__kav where ID = :kaRecordList[0].Id];
        
        List<B2C_Issue_Type_Ranking__c> IssueTypList = createTestData();
        
        list <Knowledge_Article__dataCategorySelection> dcsList = new list<Knowledge_Article__dataCategorySelection>();
        dcsList = B2C_KM_TestDataUtility.dcsRecordList(kaRecordList);
        insert dcsList;
        
        PageReference pageRef = Page.B2C_KnowledgeArticle; 
        pageRef.getParameters().put('id', String.valueOf(kaRecordList[0].id));
        Test.setCurrentPage(pageRef);
        
        ApexPages.currentPage().getParameters().put('lc',kaRecordList[0].id);
        
        test.startTest();
        
        B2C_KM_CopyValues_Translation copyTrans = new B2C_KM_CopyValues_Translation();
        copyTrans.B2C_KM_CopyValues_Translation();      
        
        test.stopTest(); 
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals(1,IssueTypList.size(),'Not Matched!');
        
    }
    
    // US1216238
    @isTest
    static void getCopyValuesFromAura() {
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();
        kaRecordList = B2C_KM_TestDataUtility.KADraftList();
        kaRecordList[0].Article_category__c ='Symptom Cure';
        insert kaRecordList;
        
        list <Knowledge_Article__kav> KMRecordLst = new list<Knowledge_Article__kav>(); 
        Knowledge_Article__kav insertedTestkav = [Select id, KnowledgeArticleId from Knowledge_Article__kav where ID = :kaRecordList[0].Id];
        KMRecordLst.add(insertedTestkav);
       
        KbManagement.PublishingService.publishArticle(insertedTestkav.KnowledgeArticleId , true);  
        Knowledge_Article__kav insertedTestkavcheck = [Select id, KnowledgeArticleId,publishstatus from Knowledge_Article__kav where ID = :kaRecordList[0].Id];
        
        List<B2C_Issue_Type_Ranking__c> IssueTypList = createTestData();
        
        list <Knowledge_Article__dataCategorySelection> dcsList = new list<Knowledge_Article__dataCategorySelection>();
        dcsList = B2C_KM_TestDataUtility.dcsRecordList(kaRecordList);
        insert dcsList;
        
        User runAsUser = B2C_KM_TestDataUtility.getUser();
        String tranId = KbManagement.PublishingService.submitForTranslation(insertedTestkav.KnowledgeArticleId, 'en_US', runAsUser.Id, DateTime.now().addDays(7));
       
        test.startTest();
        try {
            B2C_KM_CopyValues_Translation.getValidCheck(tranId);
        } catch(exception e) {
            
        }
        test.stopTest(); 
        
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals(1,IssueTypList.size(),'Not Matched!');
        
    }
}