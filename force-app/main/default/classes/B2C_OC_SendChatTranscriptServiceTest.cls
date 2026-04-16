/**
@Classname :       B2C_OC_SendChatTranscriptServiceTest
@Description :     This test class is written to cover B2C_OneContact_SendChatTranscriptService. 
@Author:           Anurag Singh
@Last Modified:    03/17/2015
**/

@isTest(SeeAllData=false)
public class B2C_OC_SendChatTranscriptServiceTest 
{
static TestMethod void B2C_OC_SendChatTranscriptServiceTest()
{
     User integrationUser = B2C_OneContact_TestDataUtility.getintegrationUser();
     User SupportUser = B2C_OneContact_TestDataUtility.getUser();
     
    System.RunAs(SupportUser )
    {
        EmailTemplate validEmailTemplate = new EmailTemplate();
        validEmailTemplate.isActive = true;
        validEmailTemplate.Name = 'name';
        validEmailTemplate.DeveloperName = 'test';
        validEmailTemplate.TemplateType = 'text';
        Folder f = [SELECT DeveloperName,Id FROM Folder WHERE DeveloperName = :'B2C_ChatTrans'];
        validEmailTemplate.FolderId = f.Id;//'00lm0000000MAcQ';
        validEmailTemplate.Subject = 'Your Subject Here';
        insert validEmailTemplate;
      } 
     List<Task> tskList2 = new List<Task>();
     List<Account> accountInserList=B2C_OneContact_TestDataUtility.getAccountList();
     Insert accountInserList;
     list<case>attachmentCaseList=B2C_OneContact_TestDataUtility.getAttachmentCaseList(accountInserList);
     insert attachmentCaseList;
     List<Task> attachmentTaskList=B2C_OneContact_TestDataUtility.getAttachmentTaskList(attachmentCaseList);
     
            Task tsk1 = new Task();
            tsk1.WhatId=null;
            tsk1.IsChatTranscript__c=false;
            tsk1.Chat_Email__c='test@test.com';
            tskList2.add(tsk1);
            
            Account acc=new Account();
            acc.Name='Test Attachment';
            acc.RecordTypeId=[Select Name, Id From RecordType where sObjectType='Account' AND isActive=true AND Name='Business Account'].Id;
            acc.BillingCountry ='Netherlands';
            insert acc; //B2C_TestDatafactoryClass.createAccount3(true);
            
            Case cse1= new Case();
            cse1.AccountId=acc.id;
            insert cse1;//B2C_TestDatafactoryClass.createcase5(true,acc.id); 
            
            String cseId=cse1.Id;
            Map<Id,Id>contCaseMap1 = new Map<Id,Id>();
            contCaseMap1.put(cse1.Id,cse1.ContactId);
            List<Attachment> attachments=[select id,ParentId,body,name from Attachment where parent.id=:cse1.id];
     
       System.RunAs(integrationUser) { 
           
            insert attachmentTaskList;
            List<Attachment> attachmentList=B2C_OneContact_TestDataUtility.getAttachmentList(attachmentTaskList);
            
           //List<Task> attachmentList1=B2C_TestDatafactoryClass.getAttachmentTaskList(attachmentCaseList);
            test.startTest();
           //B2C_OneContact_SendChatTranscriptService.sendchatTranscript(contCaseMap1,tskList2,attachments);
            //insert attachmentList[0];
           //insert attachmentList1[0];
            insert tsk1;
           // insert attachmentList[1];
            test.stopTest();
        
        }
}
    
    
static TestMethod void B2C_OC_SendChatTranscriptServiceTestnew()
{
 User integrationUser = B2C_OneContact_TestDataUtility.getintegrationUser();
 User SupportUser = B2C_OneContact_TestDataUtility.getUser();
 
System.RunAs(SupportUser ){
    EmailTemplate validEmailTemplate = new EmailTemplate();
    validEmailTemplate.isActive = true;
    validEmailTemplate.Name = 'name';
    validEmailTemplate.DeveloperName = 'test';
    validEmailTemplate.TemplateType = 'text';
    Folder f = [SELECT DeveloperName,Id FROM Folder WHERE DeveloperName = :'B2C_ChatTrans'];
    validEmailTemplate.FolderId = f.Id;//'00lm0000000MAcQ';
    validEmailTemplate.Subject = 'Your Subject Here';
    insert validEmailTemplate;
  }  
 List<Task> tskList2 = new List<Task>();
        List<Task> tskList3 = new List<Task>();
 List<Account> accountInserList=B2C_OneContact_TestDataUtility.getAccountList();
 Insert accountInserList;
        system.debug('accountInserList  -->'+accountInserList);
 list<case>attachmentCaseList=B2C_OneContact_TestDataUtility.getAttachmentCaseList(accountInserList);
 insert attachmentCaseList;
        system.debug('attachmentCaseList  -->'+attachmentCaseList);
 List<Task> attachmentTaskList=B2C_OneContact_TestDataUtility.getAttachmentTaskList(attachmentCaseList);
    Task tsk1 = new Task();
       // tsk1.WhatId=tskList3[0].id;
        tsk1.IsChatTranscript__c=false;
        tsk1.Chat_Email__c='test@test.com';
        
        tskList2.add(tsk1);
        
        Task tsk2 = new Task();
        tsk2.WhatId=null;
        tsk1.IsChatTranscript__c=false;
        tsk1.Chat_Email__c='test@test.com';
        
        tskList3.add(tsk2);
    Account acc=new Account();
        acc.Name='Test Attachment';
        acc.RecordTypeId=[Select Name, Id From RecordType where sObjectType='Account' AND isActive=true AND Name='Business Account'].Id;
        acc.BillingCountry ='Netherlands';
        insert acc; //B2C_TestDatafactoryClass.createAccount3(true);
    Case cse1= new Case();
    cse1.AccountId=acc.id;
        insert cse1;//=B2C_TestDatafactoryClass.createcase5(true,acc.id); 
        
        String cseId=cse1.Id;
    Map<Id,Id>contCaseMap1 = new Map<Id,Id>();
        contCaseMap1.put(cse1.Id,cse1.ContactId);
     List<Attachment> attachments=[select id,ParentId,body,name from Attachment where parent.id=:cse1.id];
 
   System.RunAs(integrationUser) { 
       
        insert attachmentTaskList;
            List<Attachment> attachmentList=B2C_OneContact_TestDataUtility.getAttachmentList(attachmentTaskList);
      // List<Task> attachmentList1=B2C_TestDatafactoryClass.getAttachmentTaskList(attachmentCaseList);
       //system.debug('attachmentList1  -->'+attachmentList1);
        test.startTest();
       //B2C_OneContact_SendChatTranscriptService.sendchatTranscript(contCaseMap1,tskList2,attachments);
       // B2C_OneContact_SendChatTranscriptService.sendchatTranscript(contCaseMap1,tskList3,attachments);
        //insert attachmentList[0];
       //insert attachmentList1[0];
        insert tsk1;
        test.stopTest();
    
    }
    }
    
static TestMethod void test_getAttachmentList()
{
        
 
       // Account acc=B2C_TestDatafactoryClass.createAccount3(true);
       Account acc=new Account();
        acc.Name='Test Attachment';
        acc.RecordTypeId=[Select Name, Id From RecordType where sObjectType='Account' AND isActive=true AND Name='Business Account'].Id;
        acc.BillingCountry ='Netherlands';
        insert acc;  
        
        //Contact cont = B2C_TestDatafactoryClass.createcontact2(true,acc.id);
        Contact cont = new Contact();
        cont.AccountId =acc.Id;
        cont.LastName='Test ContactAttachment';
        cont.Email='snehal.raut1@wipro.com';
        insert cont;
        system.debug('Contact Id -->'+cont.Id);
    
        //Case cse=B2C_TestDatafactoryClass.createcase4(true,acc.id,cont.id);
        Case cse=new Case();
        cse.ContactId=cont.Id;
        cse.AccountId=acc.Id;
        insert cse; 
    
       
    
    String cseId =cse.Id;
    system.debug('cse ID -->'+cse.Id);
        
        //Attachment attach= B2C_TestDatafactoryClass.createattach(true,cse.id);    
        
        
        
        Attachment attach=new Attachment();     
        attach.Name='Unit Test Attachment';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.ParentId=cse.id;
        insert attach;
        
        List<Attachment> attachments=[select id,ParentId,body,name from Attachment where parent.id=:cse.id];
       
        
        List<Task> tskList = new List<Task>();
        List<Task> tskList1 = new List<Task>();
         
        system.debug('cse ID 1-->'+cse.Id); 
        Task tsk = new Task();
        
        tsk.WhatId=[select id from Case where id=:cseid].Id;
        tsk.IsChatTranscript__c=false;
        tsk.Chat_Email__c='test@test.com';
        insert tsk;//B2C_TestDatafactoryClass.createtsk(true,cse.id);
        
        
        Set<Id> taskSet = new Set<Id>();
        taskSet.add(tsk.Id);
        tskList.add(tsk);
        //tskList1.add(tsk1);
        
        Map<Id,Id>contCaseMap = new Map<Id,Id>();
        contCaseMap.put(cse.Id,cse.ContactId);
    
        Test.startTest();
        B2C_OneContact_SendChatTranscriptService.getAttachmentList(attachments);
        B2C_OneContact_SendChatTranscriptService.sendchatTranscript(contCaseMap,tskList,attachments);
        Test.StopTest();
        
        
}    
  /* static TestMethod void test_NoContactCase()
   {
        Account acc=new Account();
        acc.Name='Test Attachment';
        acc.RecordTypeId=[Select Name, Id From RecordType where sObjectType='Account' AND isActive=true AND Name='Business Account'].Id;
        acc.BillingCountry ='Netherlands';
        insert acc;
       
        Case cse1= new Case();//=B2C_TestDatafactoryClass.createcase5(true,acc.id); 
        
        String cseId=cse1.Id;
       
        Attachment attach=new Attachment();     
        attach.Name='Unit Test Attachment';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.ParentId=cse1.id;
        insert attach;
        
        List<Attachment> attachments=[select id,ParentId,body,name from Attachment where parent.id=:cse1.id];
       
        List<Task> tskList = new List<Task>();
         
        Task tsk = new Task();
        tsk.WhatId=[select id from Case where id=:cseId].Id;
        tsk.IsChatTranscript__c=false;
        tsk.Chat_Email__c='test@test.com';
        insert tsk;
        tskList.add(tsk);
       
      
       
        Map<Id,Id>contCaseMap1 = new Map<Id,Id>();
        contCaseMap1.put(cse1.Id,cse1.ContactId);
       
       
       
       Test.startTest();
      
        //OrgWideEmailAddress[] owea = [select Id,DisplayName from OrgWideEmailAddress where Address =: Label.B2C_OC_noReply];
       // B2C_OneContact_SendChatTranscriptService.getAttachmentList(attachments);
        //B2C_OneContact_SendChatTranscriptService.sendchatTranscript(contCaseMap1,tskList,attachments);
       Test.StopTest();
        
       
       
         
   } */
 
 

 
 
}