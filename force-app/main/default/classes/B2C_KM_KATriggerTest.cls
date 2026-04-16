@isTest(seeAlldata=false)
public class B2C_KM_KATriggerTest{  
    static String tempId;
    private static void createTestData()
    {
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();
        list <Knowledge_Article__kav> kaRecordList1 = new list<Knowledge_Article__kav>();
        kaRecordList1 = B2C_KM_TestDataUtility.KARecordBatchList();
        kaRecordList.add(kaRecordList1[0]);
        insert kaRecordList;
        Knowledge_Article__kav kaNew = [Select Id, KnowledgeArticleId,Article_category__c ,Owner__c From Knowledge_Article__kav Where Id=:kaRecordList[0].Id];
        KbManagement.PublishingService.publishArticle(kaNew.KnowledgeArticleId , true);
        Profile profileRec = [Select id, Name from Profile where Name='System Administrator'];
        User usr = [Select Id From User WHERE ProfileId  =:profileRec.Id and isActive = true Limit 1];
        System.debug('USER----'+usr);
        tempId = KbManagement.PublishingService.submitForTranslation(kaNew.KnowledgeArticleId, 'nl_NL', usr.Id, System.Today());
        Knowledge_Article__kav ka = [Select Id From Knowledge_Article__kav where Id=:tempId and PublishStatus = 'Draft'];
        ka.Article_category__c  = kaNew.Article_category__c ;
        ka.Owner__c  = kaNew.Owner__c ;
        update ka;
    }
    private static list <Knowledge_Article__kav> createTestData2()
    {
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();
        list <Knowledge_Article__kav> kaRecordList1 = new list<Knowledge_Article__kav>();
        kaRecordList1 = B2C_KM_TestDataUtility.KARecordBatchList();
        kaRecordList.add(kaRecordList1[0]);
        insert kaRecordList;
        return kaRecordList;
    }
    
    @isTest
    private static void postiveTest(){
        User usr = B2C_KM_TestDataUtility.createUser('fName','lName', 'alias', 'email@xcf.com', 'BL Content Specialist');
        list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();
        Group queName =[SELECT ID,Name FROM GROUP WHERE TYPE='Queue' AND DEVELOPERNAME='B2C_BL_English_Fallback' LIMIT 1];
        List <Knowledge_Article__kav> kaRecordList1 = new List<Knowledge_Article__kav>();
        kaRecordList1 = B2C_KM_TestDataUtility.KARecordBatchList();
        //kaRecordList1[0].AssignedTo=queName.id;
        insert kaRecordList1;
        Knowledge_Article__kav kaNew = [Select Id, KnowledgeArticleId,Article_category__c ,Owner__c From Knowledge_Article__kav Where Id=:kaRecordList1[0].Id];
        
        KbManagement.PublishingService.publishArticle(kaNew.KnowledgeArticleId , true);
        
        tempId = KbManagement.PublishingService.submitForTranslation(kaNew.KnowledgeArticleId, 'bg', queName.Id, System.Today());
        
        For(Knowledge_Article__kav kRec:kaRecordList1){
            kaRecordList.add(kRec);    
        }
        System.RunAs(usr){
            Test.startTest();
            B2C_KM_KATrigger_Handler.updateTranslate(kaRecordList);
            Test.stopTest();
        }            
    }
    @isTest
    private static void draftTranslationTest()
    {
        list <Knowledge_Article__kav> kaRecordList =createTestData2();
        Test.startTest();
        Knowledge_Article__kav kaNew = [Select Id, KnowledgeArticleId,Article_category__c ,Owner__c From Knowledge_Article__kav Where Id=:kaRecordList[0].Id];
        //KbManagement.PublishingService.publishArticle(kaNew.KnowledgeArticleId , true);
        Profile profileRec = [Select id, Name from Profile where Name='System Administrator'];
        User usr = [Select Id From User WHERE ProfileId  =:profileRec.Id and isActive = true Limit 1];
        System.debug('USER----'+usr);
        try{ tempId = KbManagement.PublishingService.submitForTranslation(kaNew.KnowledgeArticleId, 'nl_NL', null, System.Today());
           }catch(Exception e){}
        Test.stopTest();
    }
    @isTest
    private static void publicationTest()
    {
        list <Knowledge_Article__kav> kaRecordList =createTestData2();
        Test.startTest();
        Knowledge_Article__kav kaNew = [Select Id, KnowledgeArticleId,Article_category__c ,Owner__c From Knowledge_Article__kav Where Id=:kaRecordList[0].Id];
        KbManagement.PublishingService.publishArticle(kaNew.KnowledgeArticleId , true);
        Profile profileRec = [Select id, Name from Profile where Name='System Administrator'];
        User usr = [Select Id From User WHERE ProfileId  =:profileRec.Id and isActive = true Limit 1];
        System.debug('USER----'+usr);
        tempId = KbManagement.PublishingService.submitForTranslation(kaNew.KnowledgeArticleId, 'nl_NL', null, System.Today());
        Knowledge_Article__kav ka = [Select Id From Knowledge_Article__kav where Id=:tempId and PublishStatus = 'Draft'];
        ka.Article_category__c  = kaNew.Article_category__c ;
        ka.Owner__c  = kaNew.Owner__c ;
        ka.SDL_Status__c = 'SDL Translation Completed';
        update ka;
        Test.stopTest();
    }
    @isTest
    private static void BLTest()
    {
        list <Knowledge_Article__kav> kaRecordList =createTestData2();
        Test.startTest();
        Knowledge_Article__kav kaNew = [Select Id, KnowledgeArticleId,Article_category__c ,Owner__c From Knowledge_Article__kav Where Id=:kaRecordList[0].Id];
        KbManagement.PublishingService.publishArticle(kaNew.KnowledgeArticleId , true);
        Profile profileRec = [Select id, Name from Profile where Name='System Administrator'];
        String bgl ='B2C_BL_English_Fallback';
        String que = 'Queue';
        Group queBL =[SELECT ID,Name FROM GROUP WHERE TYPE =:que AND DEVELOPERNAME =:bgl LIMIT 1];
        User usr1 = B2C_KM_TestDataUtility.createUser('fName','lName', 'alias', 'email@xcf.com', 'BL Content Specialist');
        usr1.UserPermissionsKnowledgeUser = true;
        System.RunAs(usr1){
            tempId = KbManagement.PublishingService.submitForTranslation(kaNew.KnowledgeArticleId, 'nl_NL', queBL.Id, System.Today());
            Knowledge_Article__kav ka = [Select Id,PublishStatus From Knowledge_Article__kav where Id=:tempId ];
            System.debug(ka);
        }
        Test.stopTest();
    }
    
    @isTest
    private static void validationRulesTest() {
        
        List<User> lstUser = new List<User>();
        
        Profile pf1 = [SELECT Id From Profile Where Name = 'BL Content Specialist' LIMIT 1];
        system.debug('Profiles--->'+ pf1);
        User usr1 = B2C_KM_TestDataUtility.createUser('fName','lName', 'aliasBL', 'email@xcf.com', 'BL Content Specialist');
        usr1.UserPermissionsKnowledgeUser = true;
        usr1.ProfileId = pf1.Id;
        lstUser.add(usr1);
        
        Profile pf2 = [SELECT Id From Profile Where Name = 'ACG Content Specialist' LIMIT 1];
        system.debug('Profiles--->'+ pf2);
        User usr2 = B2C_KM_TestDataUtility.createUser('fName','lName', 'aliasACG', 'email@acg.com', 'ACG Content Specialist');
        usr2.UserPermissionsKnowledgeUser = true;
        usr2.ProfileId = pf2.Id;
        lstUser.add(usr2);
        
        Profile pf3 = [SELECT Id From Profile Where Name = 'PH Content Specialist' LIMIT 1];
        system.debug('Profiles--->'+ pf3);
        User usr3 = B2C_KM_TestDataUtility.createUser('fName','lName', 'aliasPH', 'email@ph.com', 'PH Content Specialist');
        usr3.UserPermissionsKnowledgeUser = true;
        usr3.ProfileId = pf3.Id;
        lstUser.add(usr3);
        
        UserRole usRole = [SELECT Id, DeveloperName From UserRole Where DeveloperName = 'Domestic_Appliances'];
        User usr4 = B2C_KM_TestDataUtility.createUser('fName','lName', 'aliasDA', 'email@ph1.com', 'PH Content Specialist');
        usr4.UserPermissionsKnowledgeUser = true;
        usr4.UserRoleId = usRole.Id;
        usr4.ProfileId = pf3.Id;
        lstUser.add(usr4);
        
        insert lstUser;
        
        
        User userDetails =[SELECT Id, Name, Email, Profile.Name, UserRoleId, UserRole.DeveloperName FROM User where Id=:usr4.Id ];
        system.debug('usr4- details--->'+ userDetails);
        system.debug('usRole- details--->'+ usRole);
        Test.startTest();
        
        System.RunAs(usr1){
            Knowledge_Article__kav kav1 = new Knowledge_Article__kav();
            kav1.Title = 'Test BL article';
            kav1.UrlName = 'TestBLarticle';
            kav1.Article_category__c = 'Frequently Asked Questions';
            
            Knowledge_Article__kav kavBL = new Knowledge_Article__kav();
            kavBL.Title = 'Test BL article1';
            kavBL.UrlName = 'TestBLarticle1';
            kavBL.Grant_Group__c = 'Philips';
            kavBL.Article_category__c = 'Frequently Asked Questions';
            try {
                insert kavBL;
                insert kav1;
            } catch (DmlException e) {
                system.debug(e.getMessage());
                system.assert(e.getMessage().contains('Grant group should be filled.'));
            }
        }
        
        System.RunAs(usr2){
            
            Knowledge_Article__kav kav2 = new Knowledge_Article__kav();
            kav2.Title = 'Test ACG article';
            kav2.UrlName = 'TestACGarticle'+ Datetime.now().getTime();
            kav2.Article_category__c = 'Frequently Asked Questions';
            kav2.Grant_Group__c = 'Philips ACG';
            insert kav2;
            
            Knowledge_Article__kav getKav2 = [Select Id, Grant_Group__c From Knowledge_Article__kav Where Id =: kav2.Id];
            system.assertEquals('Philips ACG', getKav2.Grant_Group__c);
        }
        
        System.RunAs(usr3){
            Knowledge_Article__kav kav3 = new Knowledge_Article__kav();
            kav3.Title = 'Test PH article';
            kav3.UrlName = 'TestPHarticle'+ Datetime.now().getTime();
            kav3.Article_category__c = 'Frequently Asked Questions';
            kav3.Grant_Group__c = 'Philips';
            insert kav3;
            
            Knowledge_Article__kav getKav3 = [Select Id, Grant_Group__c From Knowledge_Article__kav Where Id =: kav3.Id];
            system.assertEquals('Philips', getKav3.Grant_Group__c);
        }
        
        System.RunAs(usr4){
            Knowledge_Article__kav kav4 = new Knowledge_Article__kav();
            kav4.Title = 'Test DA article';
            kav4.UrlName = 'TestDAarticle';
            kav4.Article_category__c = 'Frequently Asked Questions';
            insert kav4;
        }
        Test.stopTest();
    }
    
}