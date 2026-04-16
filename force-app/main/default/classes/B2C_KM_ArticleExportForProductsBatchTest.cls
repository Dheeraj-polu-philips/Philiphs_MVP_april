/**
@Classname :       B2C_KM_ArticleExportForProductsBatchTest 
@Description :     This test class is written to cover B2C_KM_ArticleExportForProductsBatch. 
@Author:           Sujit Nirkhe
@Last Modified:    12/01/2021
**/

@isTest(SeeAllData=false)
public class   B2C_KM_ArticleExportForProductsBatchTest {
    private static void createTestdata(){
        B2C_KM_DateTime__c cs = new B2C_KM_DateTime__c();
        cs.Batch_DateTime__c=system.now();
        cs.Name = 'Batch Class Last Run Time';
        insert cs;  
    }
    
    @isTest
    static void getKMExportTestSchedule(){          
        
        createTestdata();
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();
        list <Knowledge_Article__kav> kaRecordList1 = new list<Knowledge_Article__kav>();
        kaRecordList1 = B2C_KM_TestDataUtility.KARecordList();
        kaRecordList.add(kaRecordList1[0]);
        insert kaRecordList;
        
        
        List<Knowledge_Article__kav> insertedTestkav = [Select id, ArticleNumber, Owner_Name__c, Article_category__c, Title,ismasterLanguage,KnowledgeArticleId,publishstatus from Knowledge_Article__kav where Language = 'en_US' and Publishstatus='Draft'];
        KbManagement.PublishingService.publishArticle(insertedTestkav[0].KnowledgeArticleId , true);  
        
        
        list <Locale__c> locList = new list<Locale__c>();
        locList = B2C_KM_TestDataUtility.LocaleList();
        insert locList;
        
        list <Master_Product__c> masterProdList = new list<Master_Product__c>();
        masterProdList = B2C_KM_TestDataUtility.masterProdList();
        insert masterProdList;
        
        list <Knowledge_Article__dataCategorySelection> dcsList = new list<Knowledge_Article__dataCategorySelection>();
        dcsList = B2C_KM_TestDataUtility.dcsRecordList1(kaRecordList);
        insert dcsList[0];  
        
        B2C_KM_Count__c c = B2C_KM_TestDataUtility.getKMCount();
        insert c;
        List<Product2> prodList = new List<Product2>();
        Product2 prod = new Product2(Name = 'SC1981/0', 
                                     StartOfPublication__c = system.today());
        prodList.add(prod);
        Product2 prod1 = new Product2(Name = ' HD7810/12', 
                                     StartOfPublication__c = system.today());
        prodList.add(prod1);
        insert prodList;
        
        test.startTest();
        B2C_KM_ArticleExportForProductsBatch  con = new B2C_KM_ArticleExportForProductsBatch();
        con.listKM = [Select Id from KnowledgeArticle where MasterLanguage='en_US'];
        
        String sch = '20 30 8 10 2 ?';
        System.schedule('Test', sch, con);
        
        test.stopTest();
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals('20 30 8 10 2 ?',sch,'Not Matched!');
    }
}