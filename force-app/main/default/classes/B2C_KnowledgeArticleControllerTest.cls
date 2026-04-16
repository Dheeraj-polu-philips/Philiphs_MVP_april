/**
@Classname :       B2C_KnowledgeArticleControllerTest
@Description :     This test class is written to cover B2C_KnowledgeArticleController. 
@Author:           Meeta Pramanik
@Last Modified:    23/12/2015
**/

@isTest(SeeAllData=false)
    public class  B2C_KnowledgeArticleControllerTest {
        
        @isTest
        static void getknowledgeArticleTest(){
        
            test.startTest();
            list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();
            kaRecordList = B2C_KM_TestDataUtility.KARecordList();
            insert kaRecordList;
            system.debug('@@value for masterLanguage' +KARecordList[0].IsMasterLanguage);
            
            list <Knowledge_Article__dataCategorySelection> dcsList = new list<Knowledge_Article__dataCategorySelection>();
            dcsList = B2C_KM_TestDataUtility.dcsRecordList(kaRecordList);
            insert dcsList;

            PageReference pageRef = Page.B2C_KnowledgeArticle; 
            pageRef.getParameters().put('id', String.valueOf(kaRecordList[0].id));
            Test.setCurrentPage(pageRef);
            
            ApexPages.currentPage().getParameters().put('lc',kaRecordList[0].id);
            ApexPages.StandardController kaCon = new ApexPages.StandardController(kaRecordList[0]);
            B2C_KnowledgeArticleController con = new B2C_KnowledgeArticleController(kaCon);
            con.grantGrp = 'Funai';
            con.countries = 'India';
            con.htmlstring = 'test';
            con.callfunc = 'test';
            con.XMLOutput = 'test';
            con.KAVLanguage = 'English';
            system.AssertEquals('Test0',kaRecordList[0].Title);
            
            con.Feedback = 'Ashish';
            con.CreateFeedback();
            
            con.Feedback = '';
            con.CreateFeedback();
       
            test.stopTest(); 
                       
        }
        
        @isTest
        static void getTranslatedArticleTest(){
        test.startTest();
        
        list <Knowledge_Article__kav> kaDraftList = new list<Knowledge_Article__kav>();
        kaDraftList = B2C_KM_TestDataUtility.KADraftList();
        insert kaDraftList;
        system.debug('@@value for masterLanguage1' +kaDraftList[0]+'$%%^%^^^'+kaDraftList[0].IsMasterLanguage);
        
        list <Knowledge_Article__dataCategorySelection> dcsList = new list<Knowledge_Article__dataCategorySelection>();
        dcsList = B2C_KM_TestDataUtility.dcsRecordList(kaDraftList);
        insert dcsList;
        
        
        PageReference pageRef1 = Page.B2C_KnowledgeArticle; 
        pageRef1.getParameters().put('id', String.valueOf(kaDraftList[0].id));
        Test.setCurrentPage(pageRef1);
            
        ApexPages.currentPage().getParameters().put('lc',kaDraftList[0].id);
        ApexPages.StandardController kaCon1 = new ApexPages.StandardController(kaDraftList[0]);
        B2C_KnowledgeArticleController con1 = new B2C_KnowledgeArticleController(kaCon1);
            
        list <Locale__c> locTransList = new list<Locale__c>();
        locTransList = B2C_KM_TestDataUtility.LocTranslationList();
        insert locTransList; 
        con1.Feedback = 'Ashish'; 
        con1.CreateFeedback(); 
       /** Case cs = new Case();
        cs.Origin = 'Email';
        cs.Attachments__c = 'testattachment';
        insert cs;
        CaseArticle cArt = new CaseArticle();
        cArt.CaseId = cs.Id;
        cArt.KnowledgeArticleId = 'kA0m00000004DBF';
        insert cArt;**/
        
        con1.insertArticle();
     
        Case cs = new Case();
        cs.Origin = 'Email';
        insert cs;
        con1.caseID = cs.Id;
        con1.attachToCase();
        system.AssertEquals('Email',cs.origin);
        test.stopTest();
        
        }
    }