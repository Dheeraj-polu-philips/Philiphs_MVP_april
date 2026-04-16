/**
@name        :   B2B2C_TestDataUtility
@Description :   This class is being used to create test data for test classes of PHM_B2B Community
@Author      :   Shwetha Suvarna
@Last Modified:  06/23/2017
**/

@isTest

public with sharing class B2B2C_TestDataUtility {

    Public static id getProfileId(string profileName){
        id profileID = [Select id from Profile where Name=:profileName].id;      
        return profileId;   
    }
    public static user getUser(){
        Account ac = new Account(name ='test');
        insert ac; 
        
        Contact con = new Contact(LastName ='testCon', FirstName='TestName', AccountId = ac.Id);
        insert con;  
        id profileId = getProfileId('HC Partner Agent');
        User testUserRecord = new User(alias = 'test123', email='test123@noemail.com',
                emailencodingkey='UTF-8', lastname='Testing', languagelocalekey='en_US',
                 profileid = profileID, country='United States',IsActive =true,
                ContactId = con.Id,Locale__c='Europe',LocaleSidKey='nl_NL',
                timezonesidkey='America/Los_Angeles', username='tester@noemail.com'+System.now().millisecond());
        
        insert testUserRecord;
        return testUserRecord;
    }
     public static user getAdminUser(){
        Account ac = new Account(name ='test');
        insert ac; 
        
        Contact con = new Contact(LastName ='testCon', FirstName='TestName', AccountId = ac.Id,Role__c ='HC Partner Admin');
        insert con;  
        id profileId = getProfileId('HC Partner Admin');
        User testUserRecord = new User(alias = 'test123', email='test1233@noemail.com',
                emailencodingkey='UTF-8', lastname='Testing', languagelocalekey='en_US',
                 profileid = profileID, country='United States',IsActive =true,
                ContactId = con.Id,Locale__c='Europe',LocaleSidKey='nl_NL',
                timezonesidkey='America/Los_Angeles', username='testAdmin@noemail.com'+System.now().millisecond());
        
        insert testUserRecord;
        return testUserRecord;
    }
    Public static void CaseFeedData(){
         user u = getUser();
         system.runAs(u){
             Case testCase = new Case(Program__c = u.Contact.AccountId,AccountId = u.Contact.AccountId ,Origin ='XC Portal',Status = 'New');
             insert testCase ;
         }
     }
     /**
    @Description : This method creates Locale for Translated Knowledge Article record.
    @param       : 
    @return      : Locale records.
    **/  
    
    public static List<Locale__c> LocTranslationList(){
        list <Locale__c> locTransList = new list<Locale__c>();
             Locale__c locTrans = new Locale__c();
             locTrans.CCR_Language_Code__c = 'ESP';
             locTrans.Name = 'nl_NL';
             locTrans.Country_Code__c = 'ES';
             locTrans.Currency_Name__c = 'euro';
             locTrans.Currency_Symbol__c = '€';            
             locTrans.DC_Level_1__c = 'ALL';
             locTrans.DC_Level_2__c = 'EUR';
             locTrans.DC_Level_3__c = 'SEU';
             locTrans.DC_Level_4__c = 'ES'; 
             locTrans.DC_Level_5__c = '';
             locTrans.Language__c = 'es';
             locTrans.Language_Family__c = 'es_ES';
             locTrans.Language_Name__c = 'Spanish'; 
             locTrans.Loacle_ID__c = 'nl_NL';
             locTrans.SFDC_Language_ID__c = 'nl_NL';              
             locTransList.add(locTrans );            
        
        return locTransList ;
    }
    
    public static ServiceContract getServiceContract(){
        account acc = getPersonAccount();
        upsert acc;
        ServiceContract sc = new ServiceContract(Name = 'TestSC',AccountId = acc.id,Service_Status__c='New',Auxillary_Status__c ='Pending Unit Assignment');
        return sc;
    }
    public static account getPersonAccount(){
       Account testAccount = new Account(firstname= 'TestFisName',lastname= 'TestLstName' ,PersonHomePhone ='(098) 765-4321',Legacy_Id_2__c='3456teskt', Phone_Type__pc ='Work',
                                 CheckContact__c = true, PersonEmail='abcdjj@test.com', PersonBirthdate = system.today() ,
                                 RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId());
        return testAccount;
    }
    public static Service_Role__c getServiceRole(){       
        ServiceContract sc = getServiceContract();
        insert sc;
        Service_Role__c sr = new Service_Role__c(Service_Agreement__c = sc.id,Person_Account__c=sc.AccountId,Phone_1__c='Home',
                                RecordTypeId = Schema.SObjectType.Service_Role__c.getRecordTypeInfosByDeveloperName().get('Payer').getRecordTypeId());
      
        return sr;
    }
    public static list<B2B2C_News_Announcement__c> getNews(){
        list<B2B2C_News_Announcement__c> testNewsList = new list<B2B2C_News_Announcement__c>();
        testNewsList.add(new B2B2C_News_Announcement__c(name = 'TestNews1', Body__c='https://www.google.com'));
        testNewsList.add(new B2B2C_News_Announcement__c(name = 'Test', Body__c='test news'));
        insert testNewsList;
        return testNewsList;
    }
    public static Locale__c getLocale(){
        Locale__c localeRecord = new Locale__c(name='en_US',Cookie_Enabled__c=false, Google_Link__c='https://www.google.com');
        insert localeRecord;
        return localeRecord;
    }
    Public static string getInvalidUsername(){
        string username = 'testuser@test.com';
        return username;
    }
    Public static string getPassword(){
        string pwd = 'NewPwd!1';
        return pwd;
    }
    Public static string getUrl(){
        string url = './CheckPasswordResetEmail';
        return url;
    }
    //method to return the Business Account record
    public static account getBusinessAccount(){
       Account testBusAccount = new Account(Name= 'TestBusiName',Program_Channel__c='Base',Type='Program',Program_Code__c= 'cz5107test',
                                 CheckContact__c = true, RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Business Account').getRecordTypeId());
        return testBusAccount;
    }
    //method to return the Contact record
    public static Contact getContact(){
       Contact testCon = new Contact(LastName ='testCon', FirstName='TestName');
       return testCon;
    }
    //TestData Utility Method to create internal Admin User
    Public Static User createAdminUser(){
        UserRole portalRole = [Select Id From UserRole Where PortalType = 'None' Limit 1];
        system.debug('portalRole is ' + portalRole);

        Profile profileSysAdmin = [Select Id from Profile where name = 'System Administrator'];
        User adminUser = new User(
        UserRoleId = portalRole.Id,
        ProfileId = profileSysAdmin .Id,
        Username = System.now().millisecond() + 'test2@test.com',
        Alias = 'test',
        Email='test@abctest.com',
        EmailEncodingKey='UTF-8',
        Firstname='Test',
        Lastname='CheckTest',
        LanguageLocaleKey='en_US',
        LocaleSidKey='en_US',
        TimeZoneSidKey='America/Chicago'
        );
        return adminUser;
    }
    //TestData Utility method to create Community Portal User
    public Static User createPortalUser(){
        string HcProfiles= Label.B2B2C_PartnerAdminProfile ;
        list<string> HcProfileList = new list<string>();
        HcProfileList = HcProfiles.split(','); 
        Profile portalProfile = [SELECT Id FROM Profile where name=:HcProfileList[1] Limit 1];
        User portalUser = new User(
        Username = System.now().millisecond() + 'test12345@test.com',
        //ContactId = contact1.Id,
        ProfileId = portalProfile.Id,
        Alias = 'test123',
        Email = 'test12345@test.com',
        EmailEncodingKey = 'UTF-8',
        LastName = 'McTesty',
        CommunityNickname = 'test12345',
        TimeZoneSidKey = 'America/Los_Angeles',
        LocaleSidKey = 'en_US',
        LanguageLocaleKey = 'en_US'
        );
        
        return portalUser;
    }
    public Static User createPortalUser1(){
            Account testBusAccount = B2B2C_TestDataUtility.getBusinessAccount();
            insert testBusAccount;
          
            Contact con = B2B2C_TestDataUtility.getContact();
            con.AccountId = testBusAccount.Id;
            
            insert con;
            //create Portal user         
        
        Profile portalProfile = [SELECT Id FROM Profile where name='HC Partner Admin' Limit 1];
       
        User portalUser = new User(
        Username = System.now().millisecond() + 'test123456@test.com',
        //ContactId = contact1.Id,
        ProfileId = portalProfile.Id,
        Alias = 'test123',
        Email = 'test12345@test.com',
        EmailEncodingKey = 'UTF-8',
        LastName = 'McTesty',
        CommunityNickname = 'test12345',
        TimeZoneSidKey = 'America/Los_Angeles',
        LocaleSidKey = 'en_US',
        LanguageLocaleKey = 'en_US',
        ContactId = con.Id
        );
        
        return portalUser;
    }
    public static B2C_Config_Table__c getConfigTable(){
        B2C_Config_Table__c config = new B2C_Config_Table__c(Shipping_Method__c='FFF_GROUND',Case_Reason__c='Unit - Hardware Failure',Program_Channel__c = 'Base',Input_Message__c='CP001');
        return config;
    }
    Public Static ServiceContract createServiceContract(){
        B2C_Config_Table__c config = getConfigTable();
        insert config;
        account acc = getPersonAccount();
        acc.FirstName ='first name';
        insert acc;  
        account BAcc = B2B2C_TestDataUtility.getBusinessAccount();
        insert BAcc;     
        system.debug('@@'+BAcc);
        serviceContract serCon = new serviceContract(Program__c=BAcc.id,AccountId=acc.id,name='test Contract',Service_Status__c='new',Auxillary_Status__c ='Pending Unit Assignment',Notes__c = 'Testing Notes',Event_Type__c = 'CP001');
        return serCon;
    }
       Public static void createCase(serviceContract con){
                      
        //RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'Case' and DeveloperName = 'Managed_Services'];
        List<case> caseList = new List<Case>();
        Case testCase = new Case(Program__c = con.Program__c,Case_Reason__c='Auto pay',AccountId = con.AccountID,Origin ='Program',Status = 'New',Service_Contract__c=con.id);
        caseList.add(testCase);
        testCase = new Case(Program__c = con.Program__c,AccountId = con.AccountID,Origin ='Program',Status = 'New',Service_Contract__c=con.id);
        caseList.add(testCase);
        insert caseList;
        
        
    }
     public static Service_Role__c createServiceRole(){       
        account perAccount = getPersonAccount();
        insert perAccount;
        Service_Role__c sr = new Service_Role__c(Person_Account__c=perAccount.id,Phone_1__c='Home',RecordTypeId = Schema.SObjectType.Service_Role__c.getRecordTypeInfosByName().get('Payer').getRecordTypeId());
      
        return sr;
    }
    
    public static asset getAsset(id accountId){
        
        asset assetObj = new asset(name='test',AccountId=accountId);
        return assetObj;
    }
     /**Method to create Integration Agent User**/
    Public static User integrationUser(){
     Profile Prof =[Select Id from Profile where Name = 'Integration Agent'];
     
        User usr = new User();
        
        usr.Firstname = 'firstnametest';
        usr.Lastname = 'lastnametest';
        usr.ProfileId = prof.id;
        usr.Email = 'partneruser1@testemail.com';
        usr.Alias = 'standt';
        usr.UserName = System.now().millisecond() + 'partneruser1@test.com';
        usr.EmailEncodingKey = 'UTF-8';
        usr.LanguageLocaleKey = 'en_US'; 
        usr.LocaleSidKey = 'en_US';
        usr.TimeZoneSidKey = 'America/Los_Angeles';
        
        return usr;
   }
    /**Method ends here**/ 
    
    /**Method to create case of Managed Services record type**/
    Public static Case getManagedServicesCase(Account accRec){
      RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'Case' and DeveloperName = 'Managed_Services'];
   
        Case testCase = new Case();
        
        testcase.Program__c = accRec.id; 
        testCase.AccountId = accRec.id; 
        //testCase.Attachments__c = 'TestAttachments';
        testCase.Origin ='Program';
        testCase.Status = 'New';
        testCase.RecordTypeId = mSRecTypID.id;
        
        return testCase;
   }
   
   /**Method ends here**/
    /***JanRainSetting custom setting Data***/
    public static final String test_JanRainSettingName = 'JanRainSetting';
    public static final String test_JanRainSettingPatchIntegrationUserName = 'intergation.agent@philips.com.b2csit';
    public static final String test_JanRainSettingPatchIntegrationUserPwd = 'integration!123O2VrrRykbTz2Jh5Tt46HMnx4Z';
    public static final String test_JanRainSettingPatchEndpoint = 'https://philipsb2c--b2cdev.cs20.my.salesforce.com/services/data/v20.0/sobjects/User/005m0000002SO0oAAG?_HttpMethod=PATCH';  
    
    /****B2C Error Assessment custom setting data***/
     public static final String test_Name= 'Test Error Rule';
     public static final String test_Error_Qualification ='Manual Reprocess';
     public static final String test_Interface ='B2B2C_Portal';
     public static final String test_Possible_Error_String ='LICENSE_LIMIT_EXCEEDED';
     public static final String test_Type_of_Error ='Data';
     
     Public Static Knowledge_Article__kav createKnowledgeArticle(String urlName){
          Knowledge_Article__kav articles = new Knowledge_Article__kav(SDL_Status__c  = 'SDL In Translation', Internal_Comments__c='test',Video1__c = 'https://example.com/video.mp4',
                                              Image1__c = 'https://example.com/Image.jpeg',Title = 'TestB2b2c',body1__c = 'test',IsVisibleInPkb = True,
                                              Language = 'nl_NL' , Attachment1__c = 'https://example.com/Attachment.pdf',Main_Image__c ='https://www.youtube.com',Issue_Type__c = 'Repair',
                                              UrlName = urlName);
          insert articles;
            List<Knowledge_Article__dataCategorySelection> dataCategoryList = new List<Knowledge_Article__dataCategorySelection>();
            dataCategoryList.add(new Knowledge_Article__dataCategorySelection(DataCategoryGroupName = 'Grant_Group',DataCategoryName = 'Philips_PH',parentID=articles.id));
            dataCategoryList.add(new Knowledge_Article__dataCategorySelection(DataCategoryGroupName = 'Grant_Group',DataCategoryName = 'Philips_HM',parentID=articles.id));            
            dataCategoryList.add(new Knowledge_Article__dataCategorySelection(DataCategoryGroupName = 'Countries',DataCategoryName = 'MEA',parentID=articles.id));            
            dataCategoryList.add(new Knowledge_Article__dataCategorySelection(DataCategoryGroupName = 'Countries',DataCategoryName = 'EUR',parentID=articles.id));            
            insert dataCategoryList;
            
          return articles;                                              
     }
    Public Static Knowledge_Article__kav createKnowledgeArticle1(){
          Integer randomNumber = Integer.valueof((Math.random() * 100));
          String str = String.valueOf(randomNumber);
          Knowledge_Article__kav articles = new Knowledge_Article__kav(SDL_Status__c  = 'SDL In Translation', Internal_Comments__c='test',Video1__c = 'https://example.com/video.mp4',
                                            Image1__c = 'https://example.com/Image.jpeg',Title = 'TestB2b2c',body1__c = 'test',
                                             Language = 'en_US' , Attachment1__c = 'https://example.com/Attachment.pdf',Main_Image__c ='https://www.youtube.com',
                                             IsVisibleInPkb = True,Issue_Type__c = 'Repair',UrlName = 'TestB2B2CUrl'+str);
          insert articles;
            
          return articles;                                              
     }
    public static user getPortalUser(){
    user adminUser = createAdminUser();
    User testUserRecord = new User();
        insert adminUser;
        System.runAs(adminUser){
       Account testBusAccount = new Account(Name= 'TestBusiName',Program_Channel__c='Base',Type='Program',Program_Code__c= 'cz5107test',
                                 Account_Manager__c=adminUser.id,CheckContact__c = true, RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Business Account').getRecordTypeId());
        insert testBusAccount;
    
        Contact con = new Contact(LastName ='testCon', FirstName='TestName', AccountId = testBusAccount.id);
        insert con;  
        id profileId = getProfileId('HC Partner Admin');
        testUserRecord = new User(alias = 'test123', email='test1d23@noemail.com',
                emailencodingkey='UTF-8', lastname='Testing', languagelocalekey='en_US',
                 profileid = profileID, country='United States',IsActive =true,
                ContactId = con.Id,Locale__c='Europe',LocaleSidKey='nl_NL',
                timezonesidkey='America/Los_Angeles', username=System.now().millisecond() + 'tedsster@noemail.com');
        
        insert testUserRecord;
        }
        return testUserRecord;
    }
    public static order getOrder(order orderObj){
        orderObj.PoNumber = '889';
        return orderObj;
    }
    public static list<orderItem> orderItemList(){
    PricebookEntry pbEntry = new PricebookEntry();
         List<Pricebook2> pbList = [Select id from Pricebook2 where isStandard = false and isActive = true and name='Home Monitoring'];
            System.debug('.....pbList::'+pbList);
            //create Product
            Product2 prod1= new Product2(ProductCode='TEST_PROD_5675',Group__c='Accessory',Family = 'Accessory',Name='TEST_PROD_5675');
            insert prod1;
               
            Id pricebookId = Test.getStandardPricebookId();
            Pricebook2 pb = new Pricebook2(Name = 'Home Monitoring', Description = 'Price Book 2009 Products', IsActive = true);
            insert pb;
            PricebookEntry standardPBE = new PricebookEntry(Pricebook2Id = pricebookId, Product2Id = prod1.Id, UnitPrice = 1000, IsActive = true);
            insert standardPBE;
            // Insert a price book entry with a custom price.
            if(pbList!=null && pbList.size()>0){
               pbEntry = new PricebookEntry(Pricebook2Id = pbList[0].Id, Product2Id = prod1.Id, UnitPrice = 12000, IsActive = true);
               insert pbEntry; 
               system.debug('@@@ PBEntry'+pbEntry);
            }
            else{
                pbEntry = new PricebookEntry(Pricebook2Id = pb.Id, Product2Id = prod1.Id, UnitPrice = 12000, IsActive = true);
               insert pbEntry; 
            }
       
        orderItem orderItemObj = new orderItem(PricebookEntryId=pbEntry.id, Product2Id=prod1.id,Quantity=3,UnitPrice=900);
        list<orderItem> oiList = new list<orderItem>();
        oiList.add(orderItemObj);
        orderItemObj = new orderItem(PricebookEntryId=pbEntry.id, Product2Id=prod1.id,Quantity=9,UnitPrice=100);
        oiList.add(orderItemObj);
        return oiList;
    }
    
     public static user getPortalUser1(){
    user adminUser = createAdminUser1();
    User testUserRecord = new User();
        insert adminUser;
        System.runAs(adminUser){
       Account testBusAccount = new Account(Name= 'TestBusiName',Program_Channel__c='Base',Type='Program',Program_Code__c= 'cz5107test',
                                 Account_Manager__c=adminUser.id,CheckContact__c = true, RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Business Account').getRecordTypeId());
        insert testBusAccount;
    
        Contact con = new Contact(LastName ='testCon', FirstName='TestName', AccountId = testBusAccount.id);
        insert con;  
        id profileId = getProfileId('HC Partner Admin');
        testUserRecord = new User(alias = 'test123', email='test1d23@noemail.com',
                emailencodingkey='UTF-8', lastname='Testing', languagelocalekey='en_US',
                 profileid = profileID, country='United States',IsActive =true,
                ContactId = con.Id,Locale__c='Europe',LocaleSidKey='nl_NL',
                timezonesidkey='America/Los_Angeles', username=System.now().millisecond() + 'tedsPU1@noemail.com');
        
        insert testUserRecord;
        }
        return testUserRecord;
    }
    
      Public Static User createAdminUser1(){
        UserRole portalRole = [Select Id From UserRole Where PortalType = 'None' Limit 1];
        system.debug('portalRole is ' + portalRole);

        Profile profileSysAdmin = [Select Id from Profile where name = 'System Administrator'];
        User adminUser = new User(
        UserRoleId = portalRole.Id,
        ProfileId = profileSysAdmin .Id,
        Username = System.now().millisecond() + 'testP1@t.com',
        Alias = 'testProd',
        Email='test@abctest.com',
        EmailEncodingKey='UTF-8',
        Firstname='Test',
        Lastname='CheckTest',
        LanguageLocaleKey='en_US',
        LocaleSidKey='en_US',
        TimeZoneSidKey='America/Chicago'
        );
        return adminUser;
    }
    
     Public Static User createAdminUser2(){
        UserRole portalRole = [Select Id From UserRole Where PortalType = 'None' Limit 1];
        system.debug('portalRole is ' + portalRole);

        Profile profileSysAdmin = [Select Id from Profile where name = 'System Administrator'];
        User adminUser = new User(
        UserRoleId = portalRole.Id,
        ProfileId = profileSysAdmin .Id,
        Username = System.now().millisecond() + 'testP2@t.com',
        Alias = 'testProd',
        Email='test@abctest.com',
        EmailEncodingKey='UTF-8',
        Firstname='Test',
        Lastname='CheckTest',
        LanguageLocaleKey='en_US',
        LocaleSidKey='en_US',
        TimeZoneSidKey='America/Chicago'
        );
        return adminUser;
    }
    Public Static User createAdminUser3(){
        UserRole portalRole = [Select Id From UserRole Where PortalType = 'None' Limit 1];
        system.debug('portalRole is ' + portalRole);

        Profile profileSysAdmin = [Select Id from Profile where name = 'System Administrator'];
        User adminUser = new User(
        UserRoleId = portalRole.Id,
        ProfileId = profileSysAdmin .Id,
        Username = System.now().millisecond() + 'testP3@t.com',
        Alias = 'testProd',
        Email='test@abctest.com',
        EmailEncodingKey='UTF-8',
        Firstname='Test',
        Lastname='CheckTest',
        LanguageLocaleKey='en_US',
        LocaleSidKey='en_US',
        TimeZoneSidKey='America/Chicago'
        );
        return adminUser;
    }
    
     public static user getPortalUser2(){
    user adminUser = createAdminUser2();
    User testUserRecord = new User();
        insert adminUser;
        System.runAs(adminUser){
       Account testBusAccount = new Account(Name= 'TestBusiName',Program_Channel__c='Base',Type='Program',Program_Code__c= 'cz5107test',
                                 Account_Manager__c=adminUser.id,CheckContact__c = true, RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Business Account').getRecordTypeId());
        insert testBusAccount;
    
        Contact con = new Contact(LastName ='testCon', FirstName='TestName', AccountId = testBusAccount.id);
        insert con;  
        id profileId = getProfileId('HC Partner Admin');
        testUserRecord = new User(alias = 'test123', email='test1d23@noemail.com',
                emailencodingkey='UTF-8', lastname='Testing', languagelocalekey='en_US',
                 profileid = profileID, country='United States',IsActive =true,
                ContactId = con.Id,Locale__c='Europe',LocaleSidKey='nl_NL',
                timezonesidkey='America/Los_Angeles', username=System.now().millisecond() + 'tedsPU2@noemail.com');
        
        insert testUserRecord;
        }
        return testUserRecord;
    }
    public static user getPortalUser3(){
    user adminUser = createAdminUser3();
    User testUserRecord = new User();
        insert adminUser;
        System.runAs(adminUser){
       Account testBusAccount = new Account(Name= 'TestBusiName',Program_Channel__c='Base',Type='Program',Program_Code__c= 'cz5107test',
                                 Account_Manager__c=adminUser.id,CheckContact__c = true, RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Business Account').getRecordTypeId());
        insert testBusAccount;
    
        Contact con = new Contact(LastName ='testCon', FirstName='TestName', AccountId = testBusAccount.id);
        insert con;  
        id profileId = getProfileId('HC Partner Admin');
        testUserRecord = new User(alias = 'test123', email='test1d23@noemail.com',
                emailencodingkey='UTF-8', lastname='Testing', languagelocalekey='en_US',
                 profileid = profileID, country='United States',IsActive =true,
                ContactId = con.Id,Locale__c='Europe',LocaleSidKey='nl_NL',
                timezonesidkey='America/Los_Angeles', username=System.now().millisecond() + 'tedsPU3@noemail.com');
        
        insert testUserRecord;
        }
        return testUserRecord;
    }
        
}