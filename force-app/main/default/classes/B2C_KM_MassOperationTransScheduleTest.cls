/**
@Classname :       B2C_KM_MassOperationTransScheduleTest
@Description :     This test class is written to cover B2C_KM_MassOperationTranslationSchedule. 
@Author:           Karan Arora
@Last Modified:    07/03/2016
**/

@isTest(SeeAllData=false)

public class B2C_KM_MassOperationTransScheduleTest{
    static TestMethod void scheduleTest(){
        
        User runAsUser = B2C_KM_TestdataUtility.getUser();               
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();      
        kaRecordList = B2C_KM_TestDataUtility.KARecordList();
        insert kaRecordList;     
        system.debug('Article ID'+kaRecordList[0].id);
        
        List<Knowledge_Article__kav> insertedTestkav = [Select id,ismasterLanguage,KnowledgeArticleId,publishstatus,All_CTN_Information__c,Assigned_Products_Count__c from Knowledge_Article__kav where ID = :kaRecordList[0].Id];
        KbManagement.PublishingService.publishArticle(insertedTestkav[0].KnowledgeArticleId , true); 
        
        list <Master_Product__c> masterProdList = new list<Master_Product__c>();
        masterProdList = B2C_KM_TestDataUtility.masterProdList();      
        string SelectedProduct = masterProdList[0].id;
        insert masterProdList;                  
        
        Id [] fixedSearchResults= new Id[1];
        fixedSearchResults[0] = kaRecordList[0].Id;
        Test.setFixedSearchResults(fixedSearchResults);
        
        String articleId1 = insertedTestkav[0].KnowledgeArticleId;
        String language1 = 'es';
        String assigneeId = runAsUser.id;
        Datetime dueDate = Datetime.newInstanceGmt(2012, 12,1);
        String id1 = KbManagement.PublishingService.submitForTranslation(articleId1 , language1 , assigneeId, dueDate);
                /*Knowledge_Article__kav testTran1 =  new Knowledge_Article__kav();
        testTran1.id=id1;
        testTran1.Article_category__c = 'Call Center Tip';
        testTran1.Issue_Type__c = 'Repair';              
        testTran1.Owner__c= userinfo.getUserId();
        update testTran1;*/
        Knowledge_Article__kav testTran1 =  [Select id,Article_category__c,Issue_Type__c,Owner__c,knowledgearticleID,All_CTN_Information__c,Assigned_Products_Count__c from Knowledge_Article__kav where ID = :id1];
        testTran1.Owner__c = userinfo.getUserId();
        testTran1.Article_category__c = 'Call Center Tip';
        testTran1.Issue_Type__c = 'Repair';
        testTran1.id = id1;    
        update testTran1;
        
        Knowledge_Article__kav insertedTestkavcheck1 = [Select id,All_CTN_Information__c,language,ismasterLanguage,KnowledgeArticleId,publishstatus,Assigned_Products_Count__c from Knowledge_Article__kav where ID = :id1];
        
        String articleId2 = insertedTestkav[0].KnowledgeArticleId;
        String language2 = 'fr';
        String id2 = KbManagement.PublishingService.submitForTranslation(articleId2 , language2, assigneeId, dueDate);
                /* Knowledge_Article__kav testTran2 =  new Knowledge_Article__kav();
        testTran2.id=id2;
        testTran2.Article_category__c = 'Call Center Tip';
        testTran2.Issue_Type__c = 'Repair';              
        testTran2.Owner__c= userinfo.getUserId();
        update testTran2;*/
        
        Knowledge_Article__kav testTran2 =  [Select id,Article_category__c,Issue_Type__c,Owner__c from Knowledge_Article__kav where ID = :id2];
        testTran2.Owner__c = userinfo.getUserId();
        testTran2.Article_category__c = 'Call Center Tip';
        testTran2.Issue_Type__c = 'Repair';
        testTran2.id = id2;    
        update testTran2;
        
        Knowledge_Article__kav insertedTestkavcheck2 = [Select id,All_CTN_Information__c,language,ismasterLanguage,KnowledgeArticleId,publishstatus,Assigned_Products_Count__c from Knowledge_Article__kav where ID = :id2];
        
        String articleId3 = insertedTestkav[0].KnowledgeArticleId;
        String language3 = 'nl_NL';
        String id3 = KbManagement.PublishingService.submitForTranslation(articleId3 , language3, assigneeId, dueDate);
                /*  Knowledge_Article__kav testTran =  new Knowledge_Article__kav();
        testTran.id=id3;
        testTran.Article_category__c = 'Call Center Tip';
        testTran.Issue_Type__c = 'Repair';              
        testTran.Owner__c= userinfo.getUserId();
        update testTran; */
        
        Knowledge_Article__kav testTran =  [Select id,Article_category__c,Issue_Type__c,Owner__c from Knowledge_Article__kav where ID = :id3];
        testTran.Owner__c = userinfo.getUserId();
        testTran.Article_category__c = 'Call Center Tip';
        testTran.Issue_Type__c = 'Repair';
        testTran.id = id3;    
        update testTran;   
        
        KbManagement.PublishingService.completeTranslation(id3);
        Knowledge_Article__kav insertedTestkavcheck3 = [Select id,All_CTN_Information__c,language,ismasterLanguage,KnowledgeArticleId,publishstatus,Assigned_Products_Count__c from Knowledge_Article__kav where ID = :id3];
        
        Set<Knowledge_Article__kav> TransId = new Set<Knowledge_Article__kav>();
        TransId.add(insertedTestkavcheck1);
        TransId.add(insertedTestkavcheck2);
        TransId.add(insertedTestkavcheck3);
        
        List<Knowledge_Article__kav> TransList = new List<Knowledge_Article__kav>();
        TransList.addAll(TransId);
        
        Map<Id,Decimal> masterVerCountMap = new Map<Id,Decimal>();
        for(Knowledge_Article__kav kavRec : TransList){
            masterVerCountMap.put(kavRec.KnowledgeArticleId,kavRec.Assigned_Products_Count__c);
        }        
        
        test.startTest();
        B2C_KM_MassOperationTranslationSchedule  bc = New B2C_KM_MassOperationTranslationSchedule(TransList , SelectedProduct, masterVerCountMap);
        System.enqueueJob(bc);
        test.stopTest();
    }
}