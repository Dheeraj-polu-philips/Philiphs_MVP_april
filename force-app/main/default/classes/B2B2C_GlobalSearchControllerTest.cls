@isTest(seeAllData=false)
public class B2B2C_GlobalSearchControllerTest {
    @testSetup 
    static void setupTestData(){
        //create Administrator User  
      User portalUser;
      User adminUser = B2B2C_TestDataUtility.createAdminUser();
      adminUser.UserName= 'testUserAdminSearch@xcp.com';
        adminUser.UserPermissionsKnowledgeUser = true;
      insert adminUser;
      System.runAs ( adminUser ) {
                Account testBusAccount = B2B2C_TestDataUtility.getBusinessAccount();
        insert testBusAccount;
        system.debug('testBusAccount....'+testBusAccount);
          Contact con = B2B2C_TestDataUtility.getContact();
        con.AccountId = testBusAccount.Id;
        //con.Enrollment_Tab_Access__c = 'Assets;Contact;Contract;Subscriber;Role';
        insert con;
        //create Portal user         
        portalUser = B2B2C_TestDataUtility.createPortalUser();   
        portalUser.ContactId = con.Id;
        portalUser.CommunityNickname = 'testPortalSearchUser1';
        insert portalUser; 
                
                //Insert 30 Case records     
                List<Case> cases = new List<Case>();        
                for(Integer i=0;i<30;i++) {
                    Case c = new Case(Subject='Test My Case' + i);
                    cases.add(c);
                }
                insert cases;
                //Insert 30 Account records 
        List<Account> accounts = new List<Account>();        
                for(Integer i=0;i<30;i++) {
                    Account a = new Account(Name='test Admin Account' + i);
                    accounts.add(a);
                }
                insert accounts;
                
                // For each account just inserted, add contacts
                List<Contact> cons = new List<Contact>();
                for (Integer j=0;j<30;j++) {   
                    cons.add(new Contact(firstname='Test'+j,
                                             lastname='test'+j,
                                             AccountId=accounts[j].Id));                    
                }
                insert cons;

                //create the kav instance 
                List<Knowledge_Article__kav> articleList = new List<Knowledge_Article__kav>();
                for (Integer j=0;j<30;j++) {   
                    articleList.add(new Knowledge_Article__kav(
                    Title = 'test apex'+j,
                    Summary = 'test from apex'+j,
                    IsVisibleInPkb = True,
                    urlName = 'testapex'+j,
                    Article_category__c ='Instructions',
                    Owner__c = adminUser.Id));
                }
               insert articleList;
                List<Knowledge_Article__kav> articleList1 =  [SELECT Id,Title,UrlName,Summary,KnowledgeArticleId FROM Knowledge_Article__kav WHERE PublishStatus ='Draft'];
                system.debug('articleList....'+articleList1);
              // Publish Article
             for (Knowledge_Article__kav newArticle:articleList1) {   
                 system.debug('newArticle.KnowledgeArticleId....'+newArticle.KnowledgeArticleId);
                  String articleId = newArticle.KnowledgeArticleId;
                  
                  KbManagement.PublishingService.publishArticle(articleId, true);
              }
                
              //insert Product
              Product2 prod = new Product2(Name = 'TestProd',
                                     Family = 'Hardware');
            insert prod;
              
            }
          System.runAs ( portalUser ) {
                //Insert 30 Account records 
        List<Account> accts = new List<Account>();        
                for(Integer i=0;i<30;i++) {
                    Account a = new Account(Name='test Account' + i);//ParentId = testBusAccount.Id
                    accts.add(a);
                }
                insert accts;
                //insert Assets
               Product2 prod = [Select Id from Product2 where Name = 'TestProd'];
               List<Asset> assets = new List<Asset>();
               for(Integer k=0;k<30;k++){
                  Asset a= new Asset(AccountId = accts[k].Id,Product2Id = prod.Id,SerialNumber = 'test00'+k,Name = 'test'+k);
                  assets.add(a); 
               }
               insert assets;
            }
    }   
  /****Test method to cover searchResult method for Portal User****/
    public testMethod static void testSearchResultPortalUser() {
        try{
             List<Id> fixedSearchResults = new List<Id>();
            List<Account> accList = [Select Id from Account where Name like '%test%'];
            for(Integer i=0;i<accList.size();i++){
               fixedSearchResults.add( accList[i].Id);
            }
            List<Case> caseList = [Select Id from Case where Subject like '%Test%'];
            for(Integer i=0;i<caseList.size();i++){
               fixedSearchResults.add( caseList[i].Id);
            }
            List<Contact> conList = [Select Id from Contact where lastname like '%test%'];
            for(Integer i=0;i<conList.size();i++){
               fixedSearchResults.add( conList[i].Id);
            }
            List<Knowledge_Article__kav> artList = [Select Id from Knowledge_Article__kav where Title like '%test%'];
            for(Integer i=0;i<artList.size();i++){
               fixedSearchResults.add( artList[i].Id);
            }
            List<Asset> assetList = [Select Id from Asset where SerialNumber like '%test%'];
            system.debug('assetList in test class...'+assetList);
            for(Integer i=0;i<assetList.size();i++){
               fixedSearchResults.add( assetList[i].Id);
            }
            Test.startTest();
            User portalUser1 = [Select Id,Name,ContactId from User where CommunityNickname = 'testPortalSearchUser1'];
            System.runAs ( portalUser1) {
              String searchString = 'test';
                system.debug('fixedSearchResults..'+fixedSearchResults[2]);
               Test.setFixedSearchResults(fixedSearchResults);
                List<B2B2C_GlobalSearchController.SearchListWrapper> searchResults = B2B2C_GlobalSearchController.searchResult(searchString);       
                //System.assertEquals(searchResults[0].objectName, 'Account');
                //System.assertEquals(searchResults[32].objectName, 'Asset');
            }  
            Test.stopTest();
        }catch(exception e){
            system.debug('Exception occured in testSearchResultPortalUser...'+e);
        }
    }
    /****Test method to cover searchResult method for Admin User****/
    public testMethod static void testSearchResultAdminUser() {
        try{
             List<Id> fixedSearchResults = new List<Id>();
            List<Account> accList = [Select Id from Account where Name like '%test%'];
            for(Integer i=0;i<accList.size();i++){
               fixedSearchResults.add( accList[i].Id);
            }
            List<Case> caseList = [Select Id from Case where Subject like '%Test%'];
            for(Integer i=0;i<caseList.size();i++){
               fixedSearchResults.add( caseList[i].Id);
            }
            List<Contact> conList = [Select Id from Contact where lastname like '%test%'];
            for(Integer i=0;i<conList.size();i++){
               fixedSearchResults.add( conList[i].Id);
            }
            List<Knowledge_Article__kav> artList = [Select Id from Knowledge_Article__kav where Title like '%test%'];
            for(Integer i=0;i<artList.size();i++){
               fixedSearchResults.add( artList[i].Id);
            }
            List<Asset> assetList = [Select Id from Asset where SerialNumber like '%test%'];
            for(Integer i=0;i<assetList.size();i++){
               fixedSearchResults.add( assetList[i].Id);
            }
            Test.startTest();
            User adminUser = [Select Id,Name,ContactId from User where UserName = 'testUserAdminSearch@xcp.com'];
            System.runAs ( adminUser) {
              String searchString = 'test';
               Test.setFixedSearchResults(fixedSearchResults);
                List<B2B2C_GlobalSearchController.SearchListWrapper> searchResults = B2B2C_GlobalSearchController.searchResult(searchString);       
                System.assertEquals(searchResults[0].objectName, 'Account');
                System.assertEquals(searchResults[52].objectName, 'Case');
            }  
            Test.stopTest();
        }catch(exception e){
            system.debug('Exception occured in testSearchResultAdminUser...'+e);
        }
    }
   /****Test method to cover negative scenario searchResult method for Portal User****/
    public testMethod static void testNegativeSearchResultPortalUser() {
        //try{
             List<Id> fixedSearchResults = new List<Id>();
           /* List<Account> accList = [Select Id from Account where Name like '%test%'];
            for(Integer i=0;i<accList.size();i++){
               fixedSearchResults.add( accList[i].Id);
            }
            List<Case> caseList = [Select Id from Case where Subject like '%Test%'];
            for(Integer i=0;i<caseList.size();i++){
               fixedSearchResults.add( caseList[i].Id);
            }*/
            Test.startTest();
            User portalUser1 = [Select Id,Name,ContactId from User where CommunityNickname = 'testPortalSearchUser1'];
            System.runAs ( portalUser1){
              String searchString = '*';
                system.debug('Search string length...'+searchString.length());
               Test.setFixedSearchResults(fixedSearchResults);
                List<B2B2C_GlobalSearchController.SearchListWrapper> searchResults = B2B2C_GlobalSearchController.searchResult(searchString);       
                //System.assertNotEquals(searchResults[0].exceptionMsg, null);
            }  
            Test.stopTest();
       /* }catch(exception e){
            system.debug('Exception occured in testNegativeSearchResultPortalUser...'+e);
        }*/
    }
}