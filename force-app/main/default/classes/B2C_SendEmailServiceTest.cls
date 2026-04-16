@istest(SeeAllData=false)
public class B2C_SendEmailServiceTest {
    static TestMethod void test_sendVerificationEmail(){
        //Test.startTest();
        //return langSetting;
        User thisUser = [select Id from User where Id = :UserInfo.getUserId()]; 
        System.runAs(thisUser) 
        { 
            EmailTemplate et = new EmailTemplate(); 
            et.isActive = true; 
            et.Name = 'B2C Auto-respose for Case - German'; 
            //et.Name = 'langSettingobj.Email_Template__c';
            et.DeveloperName = 'Test_Template'; 
            et.TemplateType = 'text';
            et.Subject = 'Test Subject';
            et.FolderId = UserInfo.getUserId(); 
            et.Body = 'Test Body'; 
            insert et; 
        }
        Language__c langSettingobj = new Language__c();
        langSettingobj.Name='German';
        langSettingobj.Email_Template__c= 'B2C Auto-respose for Case - German';
        langSettingobj.ISO_Code__c='DEU';
        insert langSettingobj;
        
        Language__c langSettingobj1 = new Language__c();
        langSettingobj1.Name='German(Hybris)';
        langSettingobj1.Email_Template__c= 'Hybris_Email_header_DE';
        insert langSettingobj1;
        
        List<case> InsertedCases = new List<case>();
        List<Account> personAccountList = new List<Account>();
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account personAccount = new Account(FirstName ='Testq',LastName = 'testq',Language__c = 'German',PersonOtherCountry = 'Germany',PersonEmail = 'test.test@gmail.com');
        personAccount.Language__c = 'German';
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.PersonEmail = 'test.test@gmail.com';
        //acc.PersonOtherCountry = 'Germany';
        personAccountList.add(personAccount);
        insert personAccountList;
        //B2C_SendEmailService.sendVerificationEmail(personAccountger.Id);
        Contact con=new Contact();
        con.lastname='Testing';
        con.Email = 'test@test.com';
        insert con;
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
        Case caslang = new Case();
        caslang.recordtypeId = caseProdRecordTypeId;
        caslang.ContactId = con.Id;
        caslang.Email_Address__c = 'test@test.com';
        caslang.Case_Domain__c  = 'B2B Online Shop';
        caslang.AccountId=personAccount.Id;              
        InsertedCases.add(caslang);
        insert InsertedCases;
        Test.startTest();
        B2C_SendEmailService.sendVerificationEmail(InsertedCases, personAccountList);
        
        Test.stopTest();
        
    }
    
    static TestMethod void test_sendVerificationEmail2(){
        
        //return langSetting;
        User thisUser = [select Id from User where Id = :UserInfo.getUserId()]; 
        System.runAs(thisUser) 
        { 
            EmailTemplate et = new EmailTemplate(); 
            et.isActive = true; 
            et.Name = 'B2C Auto-respose for Case - German'; 
            //et.Name = 'langSettingobj.Email_Template__c';
            et.DeveloperName = 'Test_Template'; 
            et.TemplateType = 'text';
            et.Subject = 'Test Subject';
            et.FolderId = UserInfo.getUserId(); 
            et.Body = 'Test Body'; 
            insert et; 
        }
        Language__c langSettingobj = new Language__c();
        langSettingobj.Name='German';
        langSettingobj.Email_Template__c= 'B2C Auto-respose for Case - German';
        langSettingobj.ISO_Code__c='DEU';
        insert langSettingobj;
        
        Language__c langSettingobj1 = new Language__c();
        langSettingobj1.Name='Spanish(Hybris)';
        langSettingobj1.Email_Template__c= 'Hybris_Email_header_ES';
        insert langSettingobj1;
        
        List<case> InsertedCases = new List<case>();
        List<Account> personAccountList = new List<Account>();
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account personAccount = new Account(FirstName ='Testq',LastName = 'testq',Language__c = 'Spanish',PersonOtherCountry = 'Spain',PersonEmail = 'test.test@gmail.com');
        personAccount.Language__c = 'Spanish';
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.PersonEmail = 'test.test@gmail.com';
        //acc.PersonOtherCountry = 'Germany';
        personAccountList.add(personAccount);
        insert personAccountList;
        //B2C_SendEmailService.sendVerificationEmail(personAccountger.Id);
        Contact con=new Contact();
        con.lastname='Testing';
        con.Email = 'test@test.com';
        insert con;
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
        Case caslang = new Case();
        caslang.recordtypeId = caseProdRecordTypeId;
        caslang.ContactId = con.Id;
        caslang.Email_Address__c = 'test@test.com';
        caslang.Case_Domain__c  = 'B2B Online Shop';
        caslang.AccountId=personAccount.Id;              
        InsertedCases.add(caslang);
        insert InsertedCases;
        Test.startTest();
        B2C_SendEmailService.sendVerificationEmail(InsertedCases, personAccountList);
        
        Test.stopTest();
        
    }
    
    static TestMethod void test_sendVerificationEmail3(){
        
        //return langSetting;
        User thisUser = [select Id from User where Id = :UserInfo.getUserId()]; 
        System.runAs(thisUser) 
        { 
            EmailTemplate et = new EmailTemplate(); 
            et.isActive = true; 
            et.Name = 'B2C Auto-respose for Case - German'; 
            //et.Name = 'langSettingobj.Email_Template__c';
            et.DeveloperName = 'Test_Template'; 
            et.TemplateType = 'text';
            et.Subject = 'Test Subject';
            et.FolderId = UserInfo.getUserId(); 
            et.Body = 'Test Body'; 
            insert et; 
        }
        Language__c langSettingobj = new Language__c();
        langSettingobj.Name='German';
        langSettingobj.Email_Template__c= 'B2C Auto-respose for Case - German';
        langSettingobj.ISO_Code__c='DEU';
        insert langSettingobj;
        
        Language__c langSettingobj1 = new Language__c();
        langSettingobj1.Name='French(Hybris)';
        langSettingobj1.Email_Template__c= 'Hybris_Email_header_FR';
        insert langSettingobj1;
        
        List<case> InsertedCases = new List<case>();
        List<Account> personAccountList = new List<Account>();
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account personAccount = new Account(FirstName ='Testq',LastName = 'testq',Language__c = 'French',PersonOtherCountry = 'France',PersonEmail = 'test.test@gmail.com');
        personAccount.Language__c = 'French';
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.PersonEmail = 'test.test@gmail.com';
        //acc.PersonOtherCountry = 'Germany';
        personAccountList.add(personAccount);
        insert personAccountList;
        //B2C_SendEmailService.sendVerificationEmail(personAccountger.Id);
        Contact con=new Contact();
        con.lastname='Testing';
        con.Email = 'test@test.com';
        insert con;
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
        Case caslang = new Case();
        caslang.recordtypeId = caseProdRecordTypeId;
        caslang.ContactId = con.Id;
        caslang.Email_Address__c = 'test@test.com';
        caslang.Case_Domain__c  = 'B2B Online Shop';
        caslang.AccountId=personAccount.Id;              
        InsertedCases.add(caslang);
        insert InsertedCases;
        Test.startTest();
        B2C_SendEmailService.sendVerificationEmail(InsertedCases, personAccountList);
        
        Test.stopTest();
        
    }  
    
    static TestMethod void test_sendVerificationEmail4(){
        
        //return langSetting;
        User thisUser = [select Id from User where Id = :UserInfo.getUserId()]; 
        System.runAs(thisUser) 
        { 
            EmailTemplate et = new EmailTemplate(); 
            et.isActive = true; 
            et.Name = 'IFU Auto Response Template'; 
            //et.Name = 'langSettingobj.Email_Template__c';
            et.DeveloperName = 'Test_Template'; 
            et.TemplateType = 'text';
            et.Subject = 'Test Subject';
            et.FolderId = UserInfo.getUserId(); 
            et.Body = 'Test Body'; 
            insert et; 
        }
        Language__c langSettingobj = new Language__c();
        langSettingobj.Name='English';
        langSettingobj.Email_Template__c= 'IFU Auto Response Template';
        langSettingobj.ISO_Code__c='ENG	';
        insert langSettingobj;
        
        Language__c langSettingobj1 = new Language__c();
        langSettingobj1.Name='English(IFU)';
        langSettingobj1.Email_Template__c= 'IFU_Auto_Response_Template';
        insert langSettingobj1;
        
        List<case> InsertedCases = new List<case>();
        List<Account> personAccountList = new List<Account>();
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account personAccount = new Account();
        personAccount.FirstName = 'Testq';
        personAccount.LastName = String.valueOf(System.now());
        personAccount.PersonOtherCountry = 'India';
        personAccount.Language__c = 'English';
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.PersonEmail = 'test.test@gmail.com';
        
        personAccountList.add(personAccount);
        insert personAccountList;
        //B2C_SendEmailService.sendVerificationEmail(personAccountger.Id);
        Contact con=new Contact();
        con.lastname='Testing';
        con.Email = 'test@test.com';
        insert con;
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
        Case caslang = new Case();
        caslang.recordtypeId = caseProdRecordTypeId;
        caslang.ContactId = con.Id;
        caslang.Email_Address__c = 'test@test.com';
        caslang.Request_Type__c  = 'Paper';
        caslang.AccountId=personAccount.Id;              
        InsertedCases.add(caslang);
        insert InsertedCases;
        Test.startTest();
        B2C_SendEmailService.sendVerificationEmail(InsertedCases, personAccountList);
        
        Test.stopTest();
        
    }   
     static TestMethod void test_sendVerificationEmail5(){
        
        //return langSetting;
        User thisUser = [select Id from User where Id = :UserInfo.getUserId()]; 
        System.runAs(thisUser) 
        { 
            EmailTemplate et = new EmailTemplate(); 
            et.isActive = true; 
            et.Name = 'B2C Auto-response for Case - SG'; 
            //et.Name = 'langSettingobj.Email_Template__c';
            et.DeveloperName = 'Test_Template'; 
            et.TemplateType = 'text';
            et.Subject = 'Test Subject';
            et.FolderId = UserInfo.getUserId(); 
            et.Body = 'Test Body'; 
            insert et; 
        }
        
  
         
         Language__c langSettingobj = new Language__c();
        langSettingobj.Name='English (Singapore)';
        langSettingobj.Email_Template__c= 'B2C Auto-response for Case - SG';
        langSettingobj.ISO_Code__c='ENG';
        insert langSettingobj;
         
        List<case> InsertedCases = new List<case>();
        List<Account> personAccountList = new List<Account>();
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account personAccount = new Account(FirstName ='TestR',LastName = 'testS',Language__c = 'English (Singapore)',PersonOtherCountry = 'Singapore',PersonEmail = 'test.test@gmail.com');
        personAccount.Language__c = 'English (Singapore)';
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.PersonEmail = 'test.test@gmail.com';
        //acc.PersonOtherCountry = 'Germany';
        personAccountList.add(personAccount);
        insert personAccountList;
        //B2C_SendEmailService.sendVerificationEmail(personAccountger.Id);
        Contact con=new Contact();
        con.lastname='Testing';
        con.Email = 'test@test.com';
        insert con;
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
        Case caslang = new Case();
        caslang.recordtypeId = caseProdRecordTypeId;
        caslang.ContactId = con.Id;
        caslang.Email_Address__c = 'test@test.com';
        
        caslang.AccountId=personAccount.Id;              
        InsertedCases.add(caslang);
        insert InsertedCases;
        Test.startTest();
        B2C_SendEmailService.sendVerificationEmail(InsertedCases, personAccountList);
        
        Test.stopTest();
        
    }
     static TestMethod void test_sendVerificationEmail6(){
        
        //return langSetting;
        User thisUser = [select Id from User where Id = :UserInfo.getUserId()]; 
        System.runAs(thisUser) 
        { 
            EmailTemplate et = new EmailTemplate(); 
            et.isActive = true; 
            et.Name = 'B2C Auto-respose for Case - German'; 
            //et.Name = 'langSettingobj.Email_Template__c';
            et.DeveloperName = 'Test_Template'; 
            et.TemplateType = 'text';
            et.Subject = 'Test Subject';
            et.FolderId = UserInfo.getUserId(); 
            et.Body = 'Test Body'; 
            insert et; 
        }
        
    
         
         Language__c langSettingobj = new Language__c();
        langSettingobj.Name='English (India)';
        langSettingobj.Email_Template__c= 'B2C Auto-response for Case - IN';
        langSettingobj.ISO_Code__c='ENG';
        insert langSettingobj;
         
        List<case> InsertedCases = new List<case>();
        List<Account> personAccountList = new List<Account>();
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account personAccount = new Account(FirstName ='TestR',LastName = 'testS',Language__c = 'English (India)',PersonOtherCountry = 'India',PersonEmail = 'test.test@gmail.com');
        personAccount.Language__c = 'English (India)';
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.PersonEmail = 'test.test@gmail.com';
        //acc.PersonOtherCountry = 'Germany';
        personAccountList.add(personAccount);
        insert personAccountList;
        //B2C_SendEmailService.sendVerificationEmail(personAccountger.Id);
        Contact con=new Contact();
        con.lastname='Testing';
        con.Email = 'test@test.com';
        insert con;
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
        Case caslang = new Case();
        caslang.recordtypeId = caseProdRecordTypeId;
        caslang.ContactId = con.Id;
        caslang.Email_Address__c = 'test@test.com';
        
        caslang.AccountId=personAccount.Id;              
        InsertedCases.add(caslang);
        insert InsertedCases;
        Test.startTest();
        B2C_SendEmailService.sendVerificationEmail(InsertedCases, personAccountList);
        
        Test.stopTest();
        
    }
     static TestMethod void test_sendVerificationEmail7(){
        
        //return langSetting;
        User thisUser = [select Id from User where Id = :UserInfo.getUserId()]; 
        System.runAs(thisUser) 
        { 
            EmailTemplate et = new EmailTemplate(); 
            et.isActive = true; 
            et.Name = 'B2C Auto-respose for Case - German'; 
            //et.Name = 'langSettingobj.Email_Template__c';
            et.DeveloperName = 'Test_Template'; 
            et.TemplateType = 'text';
            et.Subject = 'Test Subject';
            et.FolderId = UserInfo.getUserId(); 
            et.Body = 'Test Body'; 
            insert et; 
        }
        
    
         
         Language__c langSettingobj = new Language__c();
        langSettingobj.Name='English (Australia)';
        langSettingobj.Email_Template__c= 'B2C Auto-response for Case - AU';
        langSettingobj.ISO_Code__c='ENG';
        insert langSettingobj;
         
        List<case> InsertedCases = new List<case>();
        List<Account> personAccountList = new List<Account>();
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account personAccount = new Account(FirstName ='TestR',LastName = 'testS',Language__c = 'English (Australia)',PersonOtherCountry = 'Australia',PersonEmail = 'test.test@gmail.com');
        personAccount.Language__c = 'English (Australia)';
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.PersonEmail = 'test.test@gmail.com';
        //acc.PersonOtherCountry = 'Germany';
        personAccountList.add(personAccount);
        insert personAccountList;
        //B2C_SendEmailService.sendVerificationEmail(personAccountger.Id);
        Contact con=new Contact();
        con.lastname='Testing';
        con.Email = 'test@test.com';
        insert con;
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
        Case caslang = new Case();
        caslang.recordtypeId = caseProdRecordTypeId;
        caslang.ContactId = con.Id;
        caslang.Email_Address__c = 'test@test.com';
        
        caslang.AccountId=personAccount.Id;              
        InsertedCases.add(caslang);
        insert InsertedCases;
        Test.startTest();
        B2C_SendEmailService.sendVerificationEmail(InsertedCases, personAccountList);
        
        Test.stopTest();
        
    }
     static TestMethod void test_sendVerificationEmail8(){
        
        //return langSetting;
        User thisUser = [select Id from User where Id = :UserInfo.getUserId()]; 
        System.runAs(thisUser) 
        { 
            EmailTemplate et = new EmailTemplate(); 
            et.isActive = true; 
            et.Name = 'B2C Auto-respose for Case - English_SA'; 
            //et.Name = 'langSettingobj.Email_Template__c';
            et.DeveloperName = 'Test_Template'; 
            et.TemplateType = 'text';
            et.Subject = 'Test Subject';
            et.FolderId = UserInfo.getUserId(); 
            et.Body = 'Test Body'; 
            insert et; 
        }
        
    
         
         Language__c langSettingobj = new Language__c();
        langSettingobj.Name='English (South Africa)';
        langSettingobj.Email_Template__c= 'B2C Auto-respose for Case - English_SA';
        langSettingobj.ISO_Code__c='ENG';
        insert langSettingobj;
         
        List<case> InsertedCases = new List<case>();
        List<Account> personAccountList = new List<Account>();
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account personAccount = new Account(FirstName ='TestR',LastName = 'testS',Language__c = 'English (South Africa)',PersonOtherCountry = 'South Africa',PersonEmail = 'test.test@gmail.com');
        personAccount.Language__c = 'English (South Africa)';
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.PersonEmail = 'test.test@gmail.com';
        //acc.PersonOtherCountry = 'Germany';
        personAccountList.add(personAccount);
        insert personAccountList;
        //B2C_SendEmailService.sendVerificationEmail(personAccountger.Id);
        Contact con=new Contact();
        con.lastname='Testing';
        con.Email = 'test@test.com';
        insert con;
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
        Case caslang = new Case();
        caslang.recordtypeId = caseProdRecordTypeId;
        caslang.ContactId = con.Id;
        caslang.Email_Address__c = 'test@test.com';
        
        caslang.AccountId=personAccount.Id;              
        InsertedCases.add(caslang);
        insert InsertedCases;
        Test.startTest();
        B2C_SendEmailService.sendVerificationEmail(InsertedCases, personAccountList);
        
        Test.stopTest();
        
    }
    
    static TestMethod void test_sendVerificationEmail9(){
        //return langSetting;
        User thisUser = [select Id from User where Id = :UserInfo.getUserId()]; 
        System.runAs(thisUser) 
        { 
            EmailTemplate et = new EmailTemplate(); 
            et.isActive = true; 
            et.Name = 'Hybris_Email_header_IT'; 
            et.DeveloperName = 'Hybris_Email_header_IT'; 
            et.TemplateType = 'text';
            et.Subject = 'Test Subject';
            et.FolderId = UserInfo.getUserId(); 
            et.Body = 'Test Body'; 
            insert et; 
        }
        Language__c langSettingobj = new Language__c();
        langSettingobj.Name='Italian(Hybris)';
        langSettingobj.Email_Template__c= 'Hybris_Email_header_IT';
        langSettingobj.ISO_Code__c='ITA';
        insert langSettingobj;
        
        List<case> InsertedCases = new List<case>();
        List<Account> personAccountList = new List<Account>();
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account personAccount = new Account(FirstName ='Testq',LastName = 'testq',Language__c = 'Italian',PersonOtherCountry = 'Italy',PersonEmail = 'test.test@gmail.com');
        personAccount.RecordTypeId= accountRecordTypeId ;
       
        personAccountList.add(personAccount);
        insert personAccountList;
        
        Contact con=new Contact();
        con.lastname='Testing';
        con.Email = 'test@test.com';
        insert con;
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
        Case caslang = new Case();
        caslang.recordtypeId = caseProdRecordTypeId;
        caslang.ContactId = con.Id;
        caslang.Email_Address__c = 'test@test.com';
        caslang.Case_Domain__c  = 'B2B Online Shop';
        caslang.AccountId=personAccount.Id;              
        InsertedCases.add(caslang);
        insert InsertedCases;
        Test.startTest();
        B2C_SendEmailService.sendVerificationEmail(InsertedCases, personAccountList);
        
        Test.stopTest();
        
    }  
   
    //START :US 2296309:PIL : Web to Case - Automated Response for Arabic Countries
  static TestMethod void test_sendVerificationEmail10(){
        
        //return langSetting;
        User thisUser = [select Id from User where Id = :UserInfo.getUserId()]; 
        System.runAs(thisUser) 
        { 
            EmailTemplate et = new EmailTemplate(); 
            et.isActive = true; 
            et.Name = 'B2C Auto-response for Case - Arabic -Saudi Arabia'; 
            et.DeveloperName = 'Test_Template'; 
            et.TemplateType = 'text';
            et.Subject = 'Test Subject';
            et.FolderId = UserInfo.getUserId(); 
            et.Body = 'Test Body'; 
            insert et; 
        }
        Language__c langSettingobj = new Language__c();
        langSettingobj.Name='Arabic (Saudi Arabia)';
        langSettingobj.Email_Template__c= 'B2C Auto-response for Case - Arabic -Saudi Arabia';
        langSettingobj.ISO_Code__c='ARA';
        insert langSettingobj;

          Language__c langSettingobj1 = new Language__c();
          langSettingobj1.Name='Arabic';
          langSettingobj1.Email_Template__c= 'B2C Auto-response for Case - Arabic';
          langSettingobj1.ISO_Code__c='ARA';
          insert langSettingobj1;
        /*Language__c langSettingobj1 = new Language__c();
        langSettingobj1.Name='Spanish(Hybris)';
        langSettingobj1.Email_Template__c= 'Hybris_Email_header_ES';
        insert langSettingobj1;*/
        
        List<case> InsertedCases = new List<case>();
        List<Account> personAccountList = new List<Account>();
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account personAccount = new Account(FirstName ='Testq',LastName = 'testq',Language__c = 'Arabic',PersonOtherCountry = 'Saudi Arabia',PersonEmail = 'test.test@gmail.com');
        personAccount.Language__c = 'Arabic';
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.PersonEmail = 'test.test@gmail.com';
        personAccountList.add(personAccount);
        insert personAccountList;
        //B2C_SendEmailService.sendVerificationEmail(personAccountger.Id);
        Contact con=new Contact();
        con.lastname='Testing';
        con.Email = 'test@test.com';
        insert con;
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
        Case caslang = new Case();
        caslang.recordtypeId = caseProdRecordTypeId;
        caslang.ContactId = con.Id;
        caslang.Email_Address__c = 'test@test.com';
        caslang.Case_Domain__c  = 'Online Shop';
        caslang.AccountId=personAccount.Id;              
        InsertedCases.add(caslang);
        insert InsertedCases;
        Test.startTest();
        B2C_SendEmailService.sendVerificationEmail(InsertedCases, personAccountList);
        
        Test.stopTest();
      
      	
        
    }
  static TestMethod void test_sendVerificationEmail11(){
        
        //return langSetting;
        User thisUser = [select Id from User where Id = :UserInfo.getUserId()]; 
        System.runAs(thisUser) 
        { 
            EmailTemplate et = new EmailTemplate(); 
            et.isActive = true; 
            et.Name = 'B2C Auto-response for Case - English -Saudi Arabia'; 
            et.DeveloperName = 'Test_Template'; 
            et.TemplateType = 'text';
            et.Subject = 'Test Subject';
            et.FolderId = UserInfo.getUserId(); 
            et.Body = 'Test Body'; 
            insert et; 
        }
        Language__c langSettingobj = new Language__c();
        langSettingobj.Name='English (Saudi Arabia)';
        langSettingobj.Email_Template__c= 'B2C Auto-response for Case - English -Saudi Arabia';
        langSettingobj.ISO_Code__c='ENG';
        insert langSettingobj;

          Language__c langSettingobj1 = new Language__c();
          langSettingobj1.Name='English';
          langSettingobj1.Email_Template__c= 'B2C Auto-respose for Case - English_R3';
          langSettingobj1.ISO_Code__c='ENG';
          insert langSettingobj1;
        /*Language__c langSettingobj1 = new Language__c();
        langSettingobj1.Name='Spanish(Hybris)';
        langSettingobj1.Email_Template__c= 'Hybris_Email_header_ES';
        insert langSettingobj1;*/
        
        List<case> InsertedCases = new List<case>();
        List<Account> personAccountList = new List<Account>();
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account personAccount = new Account(FirstName ='Testq',LastName = 'testq',Language__c = 'Arabic',PersonOtherCountry = 'Saudi Arabia',PersonEmail = 'test.test@gmail.com');
        personAccount.Language__c = 'English';
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.PersonEmail = 'test.test@gmail.com';
        personAccountList.add(personAccount);
        insert personAccountList;
        //B2C_SendEmailService.sendVerificationEmail(personAccountger.Id);
        Contact con=new Contact();
        con.lastname='Testing';
        con.Email = 'test@test.com';
        insert con;
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
        Case caslang = new Case();
        caslang.recordtypeId = caseProdRecordTypeId;
        caslang.ContactId = con.Id;
        caslang.Email_Address__c = 'test@test.com';
        caslang.Case_Domain__c  = 'Online Shop';
        caslang.AccountId=personAccount.Id;              
        InsertedCases.add(caslang);
        insert InsertedCases;
        Test.startTest();
        B2C_SendEmailService.sendVerificationEmail(InsertedCases, personAccountList);
        
        Test.stopTest();
      
      	
        
    }
    static TestMethod void test_sendVerificationEmail12(){
        
        //return langSetting;
        User thisUser = [select Id from User where Id = :UserInfo.getUserId()]; 
        System.runAs(thisUser) 
        { 
            EmailTemplate et = new EmailTemplate(); 
            et.isActive = true; 
            et.Name = 'B2C Auto-response for Case - English -Lebanon'; 
            et.DeveloperName = 'Test_Template'; 
            et.TemplateType = 'text';
            et.Subject = 'Test Subject';
            et.FolderId = UserInfo.getUserId(); 
            et.Body = 'Test Body'; 
            insert et; 
        }
        Language__c langSettingobj = new Language__c();
        langSettingobj.Name='English (Lebanon)';
        langSettingobj.Email_Template__c= 'B2C Auto-response for Case - English -Lebanon';
        langSettingobj.ISO_Code__c='ENG';
        insert langSettingobj;

          Language__c langSettingobj1 = new Language__c();
          langSettingobj1.Name='English';
          langSettingobj1.Email_Template__c= 'B2C Auto-respose for Case - English_R3';
          langSettingobj1.ISO_Code__c='ENG';
          insert langSettingobj1;
        
        List<case> InsertedCases = new List<case>();
        List<Account> personAccountList = new List<Account>();
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account personAccount = new Account(FirstName ='Testq',LastName = 'testq',Language__c = 'English',PersonOtherCountry = 'Lebanon',PersonEmail = 'test.test@gmail.com');
        personAccount.Language__c = 'English';
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.PersonEmail = 'test.test@gmail.com';
        personAccountList.add(personAccount);
        insert personAccountList;
        //B2C_SendEmailService.sendVerificationEmail(personAccountger.Id);
        Contact con=new Contact();
        con.lastname='Testing';
        con.Email = 'test@test.com';
        insert con;
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByDeveloperName().get('Consumer_Lifestyle').getRecordTypeId();
        Case caslang = new Case();
        caslang.recordtypeId = caseProdRecordTypeId;
        caslang.ContactId = con.Id;
        caslang.Email_Address__c = 'test@test.com';
        caslang.Case_Domain__c  = 'Online Shop';
        caslang.AccountId=personAccount.Id;              
        InsertedCases.add(caslang);
        insert InsertedCases;
        Test.startTest();
        B2C_SendEmailService.sendVerificationEmail(InsertedCases, personAccountList);
        
        Test.stopTest();
      	
        
    }
    //END :US 2296309:PIL : Web to Case - Automated Response for Arabic Countries
   
}