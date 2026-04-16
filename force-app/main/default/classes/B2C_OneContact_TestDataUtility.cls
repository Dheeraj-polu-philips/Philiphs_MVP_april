/**
@Classname :       B2C_OneContact_TestDataUtility
@Description :     This class that contains all test data for test classes
@Author:           Anurag Singh
@Last Modified:    02/04/2015
**/

public class B2C_OneContact_TestDataUtility {

 /**
    @Description: Creates a list of Cases.
    @Param :      void
    @Return:      List of Cases.
    **/
    
    public static List<Case> getCaseList() {
        List<Case> caseList = new List<case>();
        user u= [select id,username from user where username like '%abc%' limit 1];
        //insert u;
        case newcase;
        for(integer i =0;i<=1;i++) {
        newcase= new case();
        newcase.origin='email';
        newcase.status='new';
            newcase.Ambassador__c=u.id;
        caselist.add(newcase);
        }
    
        return caseList;
    }
    /**
    @Description: Creates a list of Accounts.
    @Param :      void
    @Return:      List of Accounts.
    **/
    public static List<Account> getAccountList() {
        List<Account> newAccountList = new List<Account>();
        Account newAccount;
        for(integer i =0;i<=1;i++) {
        newAccount= new account();
        newAccount.LastName='TestAccount';
        newAccount.FirstName='Ambassador';
        newAccount.Phone_Type__pc='Alternate';
        if(i==0) {
        newAccount.PersonOtherPhone='+917387766641';
        newAccount.PersonEmail='Test@gmail.com';
        }Else If(i==1) {
        newAccount.PersonHomePhone='+917387766642';
        newAccount.Other_Email__c='Test1@gmail.com';
        }Else If(i==2) {
        newAccount.PersonMobilePhone='917387766643';
        newAccount.PersonEmail='Test1@gmail.com';
        }
        newAccountlist.add(newAccount);
        }
    
        return newAccountList;
    }
    
     /**
    @Description: Creates a list of products.
    @Param :      void
    @Return:      List of products.
    **/
    public static List<product2> getProductList() {
        List<Product2> newproductList = new List<Product2>();
        product2 newproduct;
        for(integer i =0;i<=5;i++) {
        newproduct= new product2();
        newproduct.Name='Testproduct'+i;
        newproduct.ProductCode='test'+i;
        newproduct.Category__c=newproduct.Name;
        newproductlist.add(newproduct);
        }
    
        return newproductList;
    }
     /**
    @Description: Creates a list of products.
    @Param :      void
    @Return:      List of products.
    **/
    public static List<B2C_OC_I3Skills__c> getCustomSettingList() {
        List<B2C_OC_I3Skills__c> newCustomSettingList = new List<B2C_OC_I3Skills__c>();
        B2C_OC_I3Skills__c newCustomSetting;
        for(integer i =0;i<=5;i++) {
        newCustomSetting = new B2C_OC_I3Skills__c();
        newCustomSetting .Name='Testproduct'+i;
        newCustomSetting .I3Skills__c='test'+i;
        newCustomSettingList.add(newCustomSetting);
        }
    
        return newCustomSettingList;
    }
    
    /**
    @Description: Creates a list of Cases.
    @Param :      void
    @Return:      List of Cases.
    **/
    public static List<Case> getAmbassadorCaseList(List<Account> insertedAccountList,List<Product2> insertedProductList) {
        List<Case> caseList = new List<case>();
        case newcase;
        user u= [select id,username from user where username like '%abc%' limit 1];
        //insert u;
        for(integer i =0;i<=2;i++) {
        newcase= new case();
        newcase.origin='email';
        If(i>0 && i<25) { 
        newcase.status='new';
        newcase.AccountId=insertedAccountList[0].Id;
        newcase.Product__c=insertedProductList[0].Id;
            newcase.Ambassador__c=u.id;
        }
        caselist.add(newcase);
        }
    
        return caseList;
    }
    /**
    @Description: Creates a User.
    @Param :      Void.
    @Return:      User.
    **/
    public static User getUser() {
        Callcenter callcen = [Select Id, Name from CallCenter Where Name = 'Genesys Cloud for Salesforce Lightning'];
        System.debug('callcen id'+callcen.id);
        Profile profileRec = [Select id, Name from Profile where Name='Support Agent'];
        User testUserRecord = new User(LastName = 'User',Username = 'abc123@philips.com', Email = 'test.user@philips.com',
                            Alias = 'tu1', CommunityNickname= 'tu11234561', TimeZoneSidKey = 'America/Los_Angeles', 
                            LocaleSidKey='en_US', callcenterId = callcen.Id, EmailEncodingKey= 'ISO-8859-1', ProfileId = profileRec.id, LanguageLocaleKey = 'en_US');
        System.debug('User call centerid->'+testUserRecord.callcenterId);
        System.debug('User created'+testUserRecord.id);
        Insert testUserRecord;
        return testUserRecord ;
    }
    
    /**
    @Description: Creates a User with Integration Agent Profile.
    @Param :      Void.
    @Return:      User.
    **/
    public static User getintegrationUser() {
        Callcenter callcen = [Select Id, Name from CallCenter Where Name = 'Genesys Cloud for Salesforce Lightning'];
        Profile profileRec = [Select id, Name from Profile where Name='Integration Agent'];
        User integrationUser= new User(LastName = 'OCIntegration User',Username = 'integration.user1.philips@philips.com', Email = 'Integration.user@philips.com',
                            Alias = 'teu1', CommunityNickname= 'tou11234561', TimeZoneSidKey = 'America/Los_Angeles', 
                            LocaleSidKey='en_US', callcenterId = callcen.Id, EmailEncodingKey= 'ISO-8859-1', ProfileId = profileRec.id, LanguageLocaleKey = 'en_US');
        return integrationUser;
    }
    
    /**
    @Description: Creates a list of Cases.
    @Param :      void
    @Return:      List of Cases.
    **/
    public static List<task> getTaskList() {
        List<task> newTaskList = new List<task>();
        task newTask;
        for(integer i =0;i<=1;i++) {
        newTask= new Task();
        newTask.CallObject='InteractionId'+i;
        newTask.CallDurationInSeconds=40;
        newTask.IsOptIn__c=true;
        newTaskList.add(newTask);
        }
    
        return newTaskList;
    }
     /**
    @Description: Creates a list of Cases.
    @Param :      list of tasks and cases.
    @Return:      List of Tasks.
    **/
    public static List<task> getUpdatedTaskList(List<Task> newTaskList,List<case> newCaseList) {
        integer loopCounter=0;
        for(task newTask:newTaskList) {
        newTask.IschatTranscript__c=true;
        newTask.WhatId=newCaseList[loopCounter].Id;
        loopCounter++;
        }
    
        return newTaskList;
    }
     /**
    @Description: Creates a list of Cases.
    @Param :      list of Accounts.
    @Return:      List of cases.
    **/
    public static List<case> getAttachmentCaseList(List<Account> attachmentAccountList) {
        contact newContact=[select id from contact where accountId=:attachmentAccountList[0].Id limit 1];
        list<case> attachmentCaseList= new List<case>();
        for(integer loopVar=0;loopVar<2;loopVar++) {
            case newCase= new case();
            newCase.origin='Online Chat';
            newCase.status='New';
            if(loopVar==0) {
            newCase.accountId=attachmentAccountList[0].Id;
            newCase.ContactId=newContact.Id;
            }
            attachmentCaseList.add(newCase);
        }

    
        return attachmentCaseList;
    }
      /**
    @Description: Creates a list of tasks.
    @Param :      list of cases.
    @Return:      List of tasks.
    **/
    public static List<task> getAttachmentTaskList(List<case> attachmentCaseList) {
        
        list<task> attachmentTaskList= new List<Task>();
        for(integer loopVar=0;loopVar<2;loopVar++) {
            task newTask= new task();
            newTask.IsChatTranscript__c=true;
            if(loopVar==0) {
             newTask.WhatId=attachmentCaseList[0].Id;
             newTask.Chat_Email__c='test@onlinechat.com'; 
             newTask.CallObject='1';         
            }else{
            newTask.WhatId=attachmentCaseList[1].Id;
             newTask.Chat_Email__c='test@onlinechat.com';  
             newTask.CallObject='2'; 
            }
            attachmentTaskList.add(newTask);
        }

    
        return attachmentTaskList;
    }
      /**
    @Description: Creates a list of attachments.
    @Param :      list of tasks.
    @Return:      List of attachments.
    **/
    public static List<attachment> getAttachmentList(List<task> attachmentTaskList) {
        
        list<attachment> attachmentList= new List<attachment>();
        string bodyStr='Chat Summary';
        for(integer loopVar=0;loopVar<2;loopVar++) {
        Attachment att=new Attachment();
        att.Body=Blob.valueOf(bodyStr);
        att.contenttype='text/html';
        att.Name='chat transcript.htm';
        If(loopVar==0) {
        att.parentId=attachmentTaskList[0].id;
        }Else{
        att.parentId=attachmentTaskList[1].id;
        }
        attachmentList.add(att);
        }    
        return attachmentList;
    }
}