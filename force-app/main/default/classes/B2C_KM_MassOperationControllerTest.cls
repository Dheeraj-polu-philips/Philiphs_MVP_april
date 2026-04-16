/**
@Classname :       B2C_KM_MassOperationControllerTest
@Description :     This test class is written to cover B2C_KM_MassOperationController. 
@Author:           Meeta Pramanik
@Last Modified:    07/10/2016
**/

@isTest(SeeAllData=false)
    public class  B2C_KM_MassOperationControllerTest{
        static TestMethod void test_getknowledgeArticle(){
            test.startTest();
            
            list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();
            kaRecordList = B2C_KM_TestDataUtility.KARecordList();
            insert kaRecordList;
            list <Knowledge_Article__kav> chekcKAVlist=[select id,knowledgearticleId,ismasterlanguage from Knowledge_Article__kav where id=:kaRecordList[0].id];
            
            
            list <Master_Product__c> masterProductlist = new list<Master_Product__c>();
            masterProductlist = B2C_KM_TestDataUtility.masterProdList();
            insert masterProductlist ;
                      
            Knowledge_Article__kav insertedTestkav = [Select id, KnowledgeArticleId from Knowledge_Article__kav where ID = :kaRecordList[0].Id];
            KbManagement.PublishingService.publishArticle(insertedTestkav.KnowledgeArticleId , true);  
            masterProductlist[0].IsMedicalDevice__c = false;
            //kaRecordList[0].Controlled_Content__c = false;

            PageReference pageRef = Page.B2C_KM_Mass_Operation; 
            pageRef.getParameters().put('id', masterProductlist[0].id);
            Test.setCurrentPage(pageRef);
            
            Id [] fixedSearchResults= new Id[1];
           fixedSearchResults[0] = kaRecordList[0].Id;
           Test.setFixedSearchResults(fixedSearchResults);
                     
            Knowledge_Article__kav insertedTestkavcheck = [Select id, KnowledgeArticleId,publishstatus from Knowledge_Article__kav where ID = :kaRecordList[0].Id];
            
            B2C_KM_MassOperationController con = new B2C_KM_MassOperationController();
            B2C_KM_MassOperationController.B2C_KM_ArticleWrapper wrap = new B2C_KM_MassOperationController.B2C_KM_ArticleWrapper(true,true,kaRecordList[0], 'status');
            con.CTN = 'S9011/27';
            con.searchArticleSize = 9;
            con.showsearchprod = false;
            con.CreateMethod();
            con.searchArticles();
            con.ArticleWrapperList[0].checked=true;
            con.isFailure = 'xyz';
           // con.showRefNo = true;
            con.addproduct();
            test.stoptest();    
        }
        
        static TestMethod void test_getDraftknowledgeArticle(){
            test.startTest();
            list <Knowledge_Article__kav> kaDraftRecordList = new list<Knowledge_Article__kav>();
            kaDraftRecordList = B2C_KM_TestDataUtility.KADraftList();
            insert kaDraftRecordList;
            list <Knowledge_Article__kav> chekcDraftKAVlist=[select id,knowledgearticleId,ismasterlanguage from Knowledge_Article__kav where id=:kaDraftRecordList[0].id];
            
            
            list <Master_Product__c> masterKMProductlist = new list<Master_Product__c>();
            masterKMProductlist = B2C_KM_TestDataUtility.masterProdList();
            insert masterKMProductlist ;
                      
            Knowledge_Article__kav insertedDraftTestkav = [Select id, KnowledgeArticleId from Knowledge_Article__kav where ID = :chekcDraftKAVlist[0].Id];
           // KbManagement.PublishingService.publishArticle(insertedDraftTestkav.KnowledgeArticleId , true);  
            masterKMProductlist[0].IsMedicalDevice__c = false;
            //chekcDraftKAVlist[0].Controlled_Content__c = false;

            PageReference pageRef = Page.B2C_KM_Mass_Operation; 
            pageRef.getParameters().put('id', masterKMProductlist[0].id);
            Test.setCurrentPage(pageRef);
            
            Id [] fixedSearchResults= new Id[1];
           fixedSearchResults[0] = chekcDraftKAVlist[0].Id;
           Test.setFixedSearchResults(fixedSearchResults);
           B2C_KM_MassOperationController con = new B2C_KM_MassOperationController();
            B2C_KM_MassOperationController.B2C_KM_ArticleWrapper wrap = new B2C_KM_MassOperationController.B2C_KM_ArticleWrapper(true,true,chekcDraftKAVlist[0], 'status');
            con.CTN = 'S9011/27';
            con.searchArticleSize = 9;
            con.showsearchprod = false;
            con.CreateMethod();
            con.searchArticles();
            //con.ArticleWrapperList[0].checked=true;
           // con.isFailure = 'xyz';
            con.addproduct();
            test.stoptest();    
        }
         
         static TestMethod void test_getControlledknowledgeArticle(){
            test.startTest();
            list <Knowledge_Article__kav> kaControlledRecordList = new list<Knowledge_Article__kav>();
            kaControlledRecordList = B2C_KM_TestDataUtility.KAControlledRecordList();
            insert kaControlledRecordList;
            list <Knowledge_Article__kav> checkControlledKAVlist=[select id,knowledgearticleId,ismasterlanguage from Knowledge_Article__kav where id=:kaControlledRecordList[0].id];
            
            
            list <Master_Product__c> masterKMProductlist = new list<Master_Product__c>();
            masterKMProductlist = B2C_KM_TestDataUtility.masterProdList();
            insert masterKMProductlist ;
                      
            Knowledge_Article__kav insertedControlledTestkav = [Select id, KnowledgeArticleId from Knowledge_Article__kav where ID = :checkControlledKAVlist[0].Id];
            KbManagement.PublishingService.publishArticle(insertedControlledTestkav.KnowledgeArticleId , true);  
            masterKMProductlist[0].IsMedicalDevice__c = true;
           // checkControlledKAVlist[0].Controlled_Content__c = true;
            // update checkControlledKAVlist[0];
             update masterKMProductlist[0];

            PageReference pageRef = Page.B2C_KM_Mass_Operation; 
            pageRef.getParameters().put('id', masterKMProductlist[0].id);
            Test.setCurrentPage(pageRef);
            
            Id [] fixedSearchResults= new Id[1];
           fixedSearchResults[0] = checkControlledKAVlist[0].Id;
           Test.setFixedSearchResults(fixedSearchResults);
           B2C_KM_MassOperationController con = new B2C_KM_MassOperationController();
            B2C_KM_MassOperationController.B2C_KM_ArticleWrapper wrap = new B2C_KM_MassOperationController.B2C_KM_ArticleWrapper(true,true,checkControlledKAVlist[0], 'status');
            
            
            con.CTN = 'S9011/27';
            con.searchArticleSize = 9;
            con.showsearchprod = false;
            con.CreateMethod();
            con.searchArticles();
            con.ArticleWrapperList[0].checked=true;
            con.isFailure = 'xyz';
            con.addproduct();
            test.stoptest();    
        }
        
        static TestMethod void test_getvoidknowledgeArticle(){
           test.startTest();
            list <Knowledge_Article__kav> kaControlledRecordList = new list<Knowledge_Article__kav>();
            kaControlledRecordList = B2C_KM_TestDataUtility.KAControlledRecordList();
            insert kaControlledRecordList;
            list <Knowledge_Article__kav> checkControlledKAVlist=[select id,knowledgearticleId,ismasterlanguage from Knowledge_Article__kav where id=:kaControlledRecordList[0].id];
            
            
            list <Master_Product__c> masterKMProductlist = new list<Master_Product__c>();
            masterKMProductlist = B2C_KM_TestDataUtility.masterProdList1();
            insert masterKMProductlist ;
                      
            Knowledge_Article__kav insertedControlledTestkav = [Select id, KnowledgeArticleId from Knowledge_Article__kav where ID = :checkControlledKAVlist[0].Id];
            KbManagement.PublishingService.publishArticle(insertedControlledTestkav.KnowledgeArticleId , true);  
            masterKMProductlist[0].IsMedicalDevice__c = true;
            PageReference pageRef = Page.B2C_KM_Mass_Operation; 
            pageRef.getParameters().put('id', masterKMProductlist[0].id);
            Test.setCurrentPage(pageRef);
            
            Id [] fixedSearchResults= new Id[1];
           fixedSearchResults[0] = checkControlledKAVlist[0].Id;
           Test.setFixedSearchResults(fixedSearchResults);
           B2C_KM_MassOperationController con = new B2C_KM_MassOperationController();
            B2C_KM_MassOperationController.B2C_KM_ArticleWrapper wrap = new B2C_KM_MassOperationController.B2C_KM_ArticleWrapper(true,true,checkControlledKAVlist[0], 'status');
            con.CreateMethod();
            con.CTN = ' ';
            con.searchArticleSize = 9;
            con.showsearchprod = false;
            con.searchArticles();
            checkControlledKAVlist[0] = null;
            test.stoptest();     
        }
        
        static TestMethod void test_getvoidknowledgeArticle1(){
           test.startTest();
            list <Knowledge_Article__kav> kaControlledRecordList = new list<Knowledge_Article__kav>();
            kaControlledRecordList = B2C_KM_TestDataUtility.KAControlledRecordList();
            insert kaControlledRecordList;
            list <Knowledge_Article__kav> checkControlledKAVlist=[select id,knowledgearticleId,ismasterlanguage from Knowledge_Article__kav where id=:kaControlledRecordList[0].id];
            
            
            list <Master_Product__c> masterKMProductlist = new list<Master_Product__c>();
            masterKMProductlist = B2C_KM_TestDataUtility.masterProdList1();
            insert masterKMProductlist ;
                      
            Knowledge_Article__kav insertedControlledTestkav = [Select id, KnowledgeArticleId from Knowledge_Article__kav where ID = :checkControlledKAVlist[0].Id];
            KbManagement.PublishingService.publishArticle(insertedControlledTestkav.KnowledgeArticleId , true);  
            masterKMProductlist[0].IsMedicalDevice__c = true;
            PageReference pageRef = Page.B2C_KM_Mass_Operation; 
            pageRef.getParameters().put('id', masterKMProductlist[0].id);
            Test.setCurrentPage(pageRef);
            
            Id [] fixedSearchResults= new Id[1];
           fixedSearchResults[0] = checkControlledKAVlist[0].Id;
           Test.setFixedSearchResults(fixedSearchResults);
           B2C_KM_MassOperationController con = new B2C_KM_MassOperationController();
           con.CreateMethod();
            B2C_KM_MassOperationController.B2C_KM_ArticleWrapper wrap = new B2C_KM_MassOperationController.B2C_KM_ArticleWrapper(true,true,checkControlledKAVlist[0], 'status');
            con.CTN = null;
            con.searchArticleSize = 9;
            con.showsearchprod = false;
            con.searchArticles();
            checkControlledKAVlist[0] = null;
            test.stoptest();     
        }
        
    }