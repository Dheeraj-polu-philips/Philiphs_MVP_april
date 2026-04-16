/**
@Classname :       B2C_KM_ArticleXMLGenerationTest 
@Description :     This test class is written to cover B2C_KM_ImportedArticlesPublishBatch,
				   B2C_KM_ImportedXMLGenerationSimple, B2C_KM_ArticleImportXMLGeneration,B2C_KM_ImportedXMLGenerationQueueable 
@Author:           Nithin Vemula
**/
@isTest(SeeAllData=false)
public class B2C_KM_ImportedArticlesPublishBatchTest {
	private static List<Product2> createTestData(){
        
        list <Locale__c> locList = new list<Locale__c>();
        locList = B2C_KM_TestDataUtility.LocaleList1();
        insert locList; 
        
        Locale__c loc=new Locale__c();         
             loc.CCR_Language_Code__c = 'ENG';
             loc.Country_Code__c = 'IE';
             loc.Currency_Name__c = 'euro';
             loc.Currency_Symbol__c = '€';            
             loc.DC_Level_1__c = 'ALL';
             loc.DC_Level_2__c = 'EUR';
             loc.DC_Level_3__c = 'WEU';
             loc.DC_Level_4__c = 'IE'; 
             loc.DC_Level_5__c = '';
             loc.Language__c = 'en';
             loc.Language_Family__c = 'en_GB';
             loc.Language_Name__c = 'English'; 
             loc.Loacle_ID__c = 'en_IE';
             loc.SFDC_Language_ID__c = 'en_GB';              
         Insert loc;      
        
        B2C_Issue_Type_Ranking__c issueRank = new B2C_Issue_Type_Ranking__c();
        issueRank.Issue_Type_Code__c = 'IT0001';
        issueRank.Issue_Type_Name__c = 'Apps';
        issueRank.Issue_Type_Ranking__c = '50';
        issueRank.Language__c = 'en_GB';
        issueRank.Name= 'Apps';
        issueRank.Translated_Value__c = 'Apps';
        insert issueRank;
         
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
        
        List<Product2> proList = new List<Product2>();
        Product2 product = [Select id, Name, LocaleId__c, ProductCode, StartOfSales__c, IsActive  from Product2 where ID = :prodList[0].Id];
        proList.add(product);
        System.debug('Product Query is ' +product); 
        return proList;
    }
    @isTest
    static void getKMXML(){ 
        
        System.runAs(new User(Id = UserInfo.getUserId())) {
           B2C_Data_Category__c  dc1 = new B2C_Data_Category__c();
      	  dc1.Name = 'Journey';
          dc1.B2C_KM_XML_Path__c = 'Journey/All';
          dc1.B2C_API_Name__c = 'Journey';
          dc1.B2C_Active__c = true;
      	  insert dc1;
        }
        //Added By Nithin
        
        
        B2C_Data_Category__c  dc2 = new B2C_Data_Category__c();
      	dc2.Name = 'Countries';
        dc2.B2C_KM_XML_Path__c = 'Countries/All';
        dc2.B2C_API_Name__c = 'Countries';
        dc2.B2C_Active__c = true;
     	INSERT dc2;
        
		B2C_Data_Category__c  dc3 = new B2C_Data_Category__c();
      	dc3.Name = 'Europe';
        dc3.B2C_Parent_Data_Category__c = dc2.Id;
        dc3.B2C_KM_XML_Path__c = 'Countries/EUR';
        dc3.B2C_API_Name__c = 'EUR';
        dc3.B2C_Active__c = true;
     	INSERT dc3;

		B2C_Data_Category__c  dc4 = new B2C_Data_Category__c();
      	dc4.Name = 'Western Europe';
        dc4.B2C_Parent_Data_Category__c = dc3.Id;
        dc4.B2C_KM_XML_Path__c = 'Countries/EUR/WEU';
        dc4.B2C_API_Name__c = 'WEU';
        dc4.B2C_Active__c = true;
     	INSERT dc4; 
        
        B2C_Data_Category__c  dc5 = new B2C_Data_Category__c();
      	dc5.Name = 'Ireland';
        dc5.B2C_Parent_Data_Category__c = dc4.Id;
        dc5.B2C_KM_XML_Path__c = 'Countries/EUR/WEU/IE';
        dc5.B2C_API_Name__c = 'IE';
        dc5.B2C_Active__c = true;
     	INSERT dc5; 
        //

        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();      
        kaRecordList = B2C_KM_TestDataUtility.KARecordList();
        Id recordTypeId = [Select Id from RecordType where Name = 'Support Article' AND sObjectType = 'Knowledge_Article__kav' limit 1].Id;
        for(Knowledge_Article__kav ka : kaRecordList){
            ka.RecordTypeId = recordTypeId;
            ka.Language = 'en_GB';
            ka.B2C_Data_Categories__c = dc5.Id;
        }
        insert kaRecordList;
        
        List<String> idsList = new List<String>();
        for (Knowledge_Article__kav ka : kaRecordList) {
            idsList.add(ka.Id);
        }
        
        List<B2C_Knowledge_Article_Import__c>  kaSettings = new List<B2C_Knowledge_Article_Import__c>();
        for(String ids:idsList){
            B2C_Knowledge_Article_Import__c  kaSetting = new B2C_Knowledge_Article_Import__c();
            kaSetting.B2C_Knowledge_Article_Id__c  = ids;
            kaSettings.add(kaSetting);
        }
        INSERT kaSettings;
        
        
        list <Knowledge_Article__dataCategorySelection> dcsList = new list<Knowledge_Article__dataCategorySelection>();
        dcsList = B2C_KM_TestDataUtility.dcsRecordList(kaRecordList);
        insert dcsList;
        
        List <KnowledgeArticle> kmRecordList = new list <KnowledgeArticle>();
        kmRecordList =  [Select Id,MasterLanguage from KnowledgeArticle where MasterLanguage='en_GB'];
        system.debug('@@@@@@@@------test' +kmRecordList);
        
        list <Knowledge_Article__kav> kmRecordLst = new list<Knowledge_Article__kav>(); 
        Knowledge_Article__kav insertedTestkav = [Select id, KnowledgeArticleId, B2C_Data_Categories__c from Knowledge_Article__kav where ID = :kaRecordList[0].Id];
        Knowledge_Article__kav insertedTestkav1 = [Select id, KnowledgeArticleId, B2C_Data_Categories__c from Knowledge_Article__kav where ID = :kaRecordList[1].Id];
        kmRecordLst.add(insertedTestkav);
        kmRecordLst.add(insertedTestkav1);
        system.debug('###test' +kmRecordLst);
        KbManagement.PublishingService.publishArticle(insertedTestkav.KnowledgeArticleId , true);  
        Knowledge_Article__kav insertedTestkavcheck = [Select id, KnowledgeArticleId,publishstatus, B2C_Data_Categories__c from Knowledge_Article__kav where ID = :kaRecordList[0].Id];
        system.debug('the values are is'+insertedTestkavcheck.KnowledgeArticleId+'the status is'+insertedTestkavcheck.publishstatus  );
        
        List<Product2> proList1 = createTestData();
        system.debug('###proList1' +proList1);
        KbManagement.PublishingService.publishArticle(insertedTestkav1.KnowledgeArticleId , true);  
        Knowledge_Article__kav insertedTestkavcheck1 = [Select id, B2C_Data_Categories__c, KnowledgeArticleId,publishstatus from Knowledge_Article__kav where ID = :kaRecordList[1].Id];
        KbManagement.PublishingService.archiveOnlineArticle(insertedTestkavcheck1.knowledgeArticleId,null);
        
        test.startTest();              
        B2C_KM_ImportedArticlesPublishBatch ab = new B2C_KM_ImportedArticlesPublishBatch();
		    database.executebatch(ab,10);
        test.stopTest();       
      
    }
    
    @isTest
    static void kmArticleXMLGenerationTest(){ 
        
        //Added By Nithin
        System.runAs(new User(Id = UserInfo.getUserId())) {
           B2C_Data_Category__c  dc1 = new B2C_Data_Category__c();
      	  dc1.Name = 'Journey';
          dc1.B2C_KM_XML_Path__c = 'Journey/All';
          dc1.B2C_API_Name__c = 'Journey';
          dc1.B2C_Active__c = true;
      	  insert dc1;
        }
        
        B2C_Data_Category__c  dc2 = new B2C_Data_Category__c();
      	dc2.Name = 'Countries';
        dc2.B2C_KM_XML_Path__c = 'Countries/All';
        dc2.B2C_API_Name__c = 'Countries';
        dc2.B2C_Active__c = true;
     	INSERT dc2;
        
		B2C_Data_Category__c  dc3 = new B2C_Data_Category__c();
      	dc3.Name = 'Europe';
        dc3.B2C_Parent_Data_Category__c = dc2.Id;
        dc3.B2C_KM_XML_Path__c = 'Countries/EUR';
        dc3.B2C_API_Name__c = 'EUR';
        dc3.B2C_Active__c = true;
     	INSERT dc3;

		B2C_Data_Category__c  dc4 = new B2C_Data_Category__c();
      	dc4.Name = 'Western Europe';
        dc4.B2C_Parent_Data_Category__c = dc3.Id;
        dc4.B2C_KM_XML_Path__c = 'Countries/EUR/WEU';
        dc4.B2C_API_Name__c = 'WEU';
        dc4.B2C_Active__c = true;
     	INSERT dc4; 
        
        B2C_Data_Category__c  dc5 = new B2C_Data_Category__c();
      	dc5.Name = 'Ireland';
        dc5.B2C_Parent_Data_Category__c = dc4.Id;
        dc5.B2C_KM_XML_Path__c = 'Countries/EUR/WEU/IE';
        dc5.B2C_API_Name__c = 'IE';
        dc5.B2C_Active__c = true;
     	INSERT dc5; 
        //

        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();      
        kaRecordList = B2C_KM_TestDataUtility.KARecordList();
        Id recordTypeId = [Select Id from RecordType where Name = 'Support Article' AND sObjectType = 'Knowledge_Article__kav' limit 1].Id;
        for(Knowledge_Article__kav ka : kaRecordList){
            ka.RecordTypeId = recordTypeId;
            ka.Language = 'en_GB';
            ka.B2C_Data_Categories__c = dc5.Id;
        }
        insert kaRecordList;
        
        List<String> idsList = new List<String>();
        for (Knowledge_Article__kav ka : kaRecordList) {
            idsList.add(ka.Id);
        }
        
        List<B2C_Knowledge_Article_Import__c> kiList = new List<B2C_Knowledge_Article_Import__c>();
        
        for(String st:idsList){
            B2C_Knowledge_Article_Import__c kaSettings = new B2C_Knowledge_Article_Import__c();
            kaSettings.B2C_Knowledge_Article_Id__c = st;
            kiList.add(kaSettings);
        }
        
        INSERT kiList;
        
        list <Knowledge_Article__dataCategorySelection> dcsList = new list<Knowledge_Article__dataCategorySelection>();
        dcsList = B2C_KM_TestDataUtility.dcsRecordList(kaRecordList);
        insert dcsList;
        
        List <KnowledgeArticle> kmRecordList = new list <KnowledgeArticle>();
        kmRecordList =  [Select Id,MasterLanguage from KnowledgeArticle where MasterLanguage='en_GB'];
        system.debug('@@@@@@@@------test' +kmRecordList);
        
        list <Knowledge_Article__kav> kmRecordLst = new list<Knowledge_Article__kav>(); 
        Knowledge_Article__kav insertedTestkav = [Select id, KnowledgeArticleId, B2C_Data_Categories__c from Knowledge_Article__kav where ID = :kaRecordList[0].Id];
        Knowledge_Article__kav insertedTestkav1 = [Select id, KnowledgeArticleId, B2C_Data_Categories__c from Knowledge_Article__kav where ID = :kaRecordList[1].Id];
        kmRecordLst.add(insertedTestkav);
        kmRecordLst.add(insertedTestkav1);
        system.debug('###test' +kmRecordLst);
        Set<Id> kmId = new Set<id>();
        KbManagement.PublishingService.publishArticle(insertedTestkav.KnowledgeArticleId , true);  
        Knowledge_Article__kav insertedTestkavcheck = [Select id, KnowledgeArticleId,publishstatus, B2C_Data_Categories__c from Knowledge_Article__kav where ID = :kaRecordList[0].Id];
        system.debug('the values are is'+insertedTestkavcheck.KnowledgeArticleId+'the status is'+insertedTestkavcheck.publishstatus  );
        kmId.add(insertedTestkavcheck.KnowledgeArticleId);
        List<Product2> proList1 = createTestData();
        system.debug('###proList1' +proList1);
        KbManagement.PublishingService.publishArticle(insertedTestkav1.KnowledgeArticleId , true);  
        Knowledge_Article__kav insertedTestkavcheck1 = [Select id, B2C_Data_Categories__c, KnowledgeArticleId,publishstatus from Knowledge_Article__kav where ID = :kaRecordList[1].Id];
        KbManagement.PublishingService.archiveOnlineArticle(insertedTestkavcheck1.knowledgeArticleId,null);
        kmId.add(insertedTestkavcheck1.KnowledgeArticleId);
        test.startTest();           
        
        B2C_KM_ArticleImportXMLGeneration xmlgeneration = new B2C_KM_ArticleImportXMLGeneration();
        xmlgeneration.kmArticleXMLGeneration(kmId);
        test.stopTest();       
      
    }
}