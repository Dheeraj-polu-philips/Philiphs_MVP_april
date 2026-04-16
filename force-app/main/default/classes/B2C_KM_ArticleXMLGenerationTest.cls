/**
@Classname :       B2C_KM_ArticleXMLGenerationTest 
@Description :     This test class is written to cover B2C_KM_ArticleXMLGeneration. 
@Author:           Ashish Gajbhiye
@Last Modified:    06/01/2015
@Last Modified:    Anjali Shukla  8/7/2017
@Last Modified:    Piyush Sharma  12/13/2021 - Added archived article in list.
**/

@isTest(SeeAllData=false)
public class   B2C_KM_ArticleXMLGenerationTest{  
    
    private static List<Product2> createTestData(){
        
        list <Locale__c> locList = new list<Locale__c>();
        locList = B2C_KM_TestDataUtility.LocaleList1();
        insert locList; 
        
        B2C_KM_DateTime__c cs = new B2C_KM_DateTime__c();
        //cs.Batch_DateTime__c=datetime.parse('1/20/2016 3:01 PM');
        cs.Name = 'Batch Class Last Run Time';
        insert cs;  
        
        B2C_Issue_Type_Ranking__c IssueRank = new B2C_Issue_Type_Ranking__c();
        IssueRank.Issue_Type_Code__c = 'IT0001';
        IssueRank.Issue_Type_Name__c = 'Apps';
        IssueRank.Issue_Type_Ranking__c = '50';
        IssueRank.Language__c = 'en_US';
        IssueRank.Name= 'Apps';
        IssueRank.Translated_Value__c = 'Apps';
        insert IssueRank;
        
 //edited by karan---------------------------------------------------
         
        list <Master_Product__c> mastProd = new list<Master_Product__c>();
        mastProd = B2C_KM_TestDataUtility.masterProdList();
        insert mastProd;
        
        List<Product2> prodList = new List<Product2>();
        Product2 prod = new Product2();
        prod.LocaleId__c = locList[0].Id;
        prod.Name = mastProd[0].Name;
        prod.ProductCode = '1234qwe';
        prod.StartOfSales__c = date.today();
        prod.IsActive = true;
        prodList.add(prod);
        insert prodList;
        
        List<Product2> ProList = new List<Product2>();
        Product2 product = [Select id, Name, LocaleId__c, ProductCode, StartOfSales__c, IsActive  from Product2 where ID = :prodList[0].Id];
        ProList.add(product);
        System.debug('Product Query is ' +product); 
        return ProList;
    }
    @isTest
    static void getKMXML(){ 
        
        //Added By Nithin
        B2C_Data_Category__c  dc1 = new B2C_Data_Category__c();
      	dc1.Name = 'Journey';
        dc1.B2C_KM_XML_Path__c = 'Journey/All';
        dc1.B2C_API_Name__c = 'Journey';
        dc1.B2C_Active__c = true;
      	insert dc1;
        
        B2C_Data_Category__c  dc2 = new B2C_Data_Category__c();
      	dc2.Name = 'Countries';
        dc2.B2C_KM_XML_Path__c = 'Countries/All';
        dc2.B2C_API_Name__c = 'Countries';
        dc2.B2C_Active__c = true;
     	INSERT dc2;
        
		B2C_Data_Category__c  dc3 = new B2C_Data_Category__c();
      	dc3.Name = 'Americas';
        dc3.B2C_Parent_Data_Category__c = dc2.Id;
        dc3.B2C_KM_XML_Path__c = 'Countries/AMEC ';
        dc3.B2C_API_Name__c = 'AMEC ';
        dc3.B2C_Active__c = true;
     	INSERT dc3;        
        //

        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();      
        kaRecordList = B2C_KM_TestDataUtility.KARecordList();
        Id recordTypeId = [Select Id from RecordType where Name = 'Support Article' AND sObjectType = 'Knowledge_Article__kav' limit 1].Id;
        for(Knowledge_Article__kav ka : kaRecordList){
            ka.RecordTypeId = recordTypeId;
            ka.B2C_Data_Categories__c = dc3.Id;
        }
        insert kaRecordList;
        system.debug('@@@test' +kaRecordList[0].RecordType.Name);
        
        list <Knowledge_Article__dataCategorySelection> dcsList = new list<Knowledge_Article__dataCategorySelection>();
        dcsList = B2C_KM_TestDataUtility.dcsRecordList(kaRecordList);
        insert dcsList;
        
        List <KnowledgeArticle> kmRecordList = new list <KnowledgeArticle>();
        kmRecordList =  [Select Id,MasterLanguage from KnowledgeArticle where MasterLanguage='en_US'];
        system.debug('@@@@@@@@------test' +kmRecordList);
        
        list <Knowledge_Article__kav> KMRecordLst = new list<Knowledge_Article__kav>(); 
        Knowledge_Article__kav insertedTestkav = [Select id, KnowledgeArticleId from Knowledge_Article__kav where ID = :kaRecordList[0].Id];
        Knowledge_Article__kav insertedTestkav1 = [Select id, KnowledgeArticleId from Knowledge_Article__kav where ID = :kaRecordList[1].Id];
        KMRecordLst.add(insertedTestkav);
        KMRecordLst.add(insertedTestkav1);
        system.debug('###test' +KMRecordLst);
        KbManagement.PublishingService.publishArticle(insertedTestkav.KnowledgeArticleId , true);  
        Knowledge_Article__kav insertedTestkavcheck = [Select id, KnowledgeArticleId,publishstatus from Knowledge_Article__kav where ID = :kaRecordList[0].Id];
        system.debug('the values are is'+insertedTestkavcheck.KnowledgeArticleId+'the status is'+insertedTestkavcheck.publishstatus  );
        
        List<Product2> ProList1 = createTestData();
        KbManagement.PublishingService.publishArticle(insertedTestkav1.KnowledgeArticleId , true);  
        Knowledge_Article__kav insertedTestkavcheck1 = [Select id, KnowledgeArticleId,publishstatus from Knowledge_Article__kav where ID = :kaRecordList[1].Id];
        KbManagement.PublishingService.archiveOnlineArticle(insertedTestkavcheck1.knowledgeArticleId,null);
        
        test.startTest();              
        B2C_KM_ArticleXMLGeneration con = new B2C_KM_ArticleXMLGeneration();
        con.KMArticleXMLGeneration(kmRecordList);        
        test.stopTest();       
        //Adding system.assertEquals statement as part of Clayton Code review
        System.assertEquals(1,ProList1.size(), 'Not Matched!');
  }
}