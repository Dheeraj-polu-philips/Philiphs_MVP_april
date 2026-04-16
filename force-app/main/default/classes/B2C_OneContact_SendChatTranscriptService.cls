/**
@Classname :       B2C_OneContact_SendChatTranscript 
@Description :     This class is written to send emails to consumers requesting their chat transcript
@Author:           Anurag Singh NS
@Last Modified:    04/08/2015
**/
public with sharing class B2C_OneContact_SendChatTranscriptService {

  
    
    /**
    @param:List of attachment(Trigger.new)
    @Description: pulls out only the chat transcripts for further processing
    @Return:Void.
    **/   
      public static void getAttachmentList (list<attachment> newTriggerList) {
        list<Task> taskAttachmentList;
        List<Case> caseAttachmentList;
        Set<Id> taskIdSet = new set<Id>();
        Set<Id> caseIdSet = new set<Id>();
        Map<Id,Id>caseContactIdMap= new Map<Id,Id>();
        Map<Id,task>taskCaseIdMap= new Map<Id,task>();
        Map<Id,Task>IdtaskMap= new Map<Id,Task>();
        Map<Id,attachment>attachmentTaskIdMap= new Map<Id,attachment>();
        Boolean IscallAttachment=false;
          
        List<case> attachmentCaseList = new List<case>();
          If(newTriggerList!=null && newTriggerList.size()==1) {
              for(attachment attachmentLoopVar:newTriggerList) {
                  if(attachmentLoopVar.ParentId!=null && string.valueof(attachmentLoopVar.ParentId).substring(0,3)==Task.sObjectType.getDescribe().getKeyPrefix()) {
                      taskIdSet.add(attachmentLoopVar.ParentId);
                  }          
              }
          }
          If(taskIdSet!=null && !taskIdSet.Isempty()) {
              taskAttachmentList=B2C_OneContact_ActivityDAO.getTaskAttachmentList(taskIdSet);
              if(taskAttachmentList!=null && !taskAttachmentList.Isempty()) {
                  IscallAttachment=true;
                  for(task taskLoopVar:taskAttachmentList) {
                      if(taskLoopVar.IsChatTranscript__C && taskLoopVar.whatId!=null && string.valueof(taskLoopVar.whatId).substring(0,3)==Case.sObjectType.getDescribe().getKeyPrefix()) {
                          caseIdSet.add(taskLoopVar.whatId);                        
                      }
                  }
                  if(caseIdSet!=null && !caseIdSet.Isempty()) {
                      caseAttachmentList=B2C_OneContact_CaseDAO.getCaseAccountInfo(caseIdSet);
                      if(caseAttachmentList!=null && !caseAttachmentList.isEmpty()) {
                          for(case caseLoopVar:caseAttachmentList) {
                              if(caseLoopVar.ContactID!=null && caseLoopVar.Account.PersonEmail!=null) {
                                  caseContactIdMap.put(caseLoopVar.Id,caseLoopVar.ContactID);
                              }
                          }
                      }
                                            
                  }
              }
          }
             If(IscallAttachment && taskAttachmentList[0].IsChatTranscript__C) {
                 sendchatTranscript(caseContactIdMap,taskAttachmentList,newTriggerList);
            }
      }
    
    /**
    @param:List of attachment(Trigger.new)
    @Description: pulls out only the chat transcripts for further processing
    @Return:Void.
    **/
    public static void sendchatTranscript (Map<Id,Id>caseContactIdMap,List<Task>taskAttachmentList,List<attachment>newTriggerList) {
        Messaging.SingleEmailMessage chatTranscriptMail;
        List<Messaging.SingleEmailMessage> EmailMessageList= new List<Messaging.SingleEmailMessage>();
        //New requirement - Start
        map<string, EmailTemplate> AllChatEmailTemplates = new map<string, EmailTemplate>();
        /*List<EmailTemplate> chatEmailTemplates = [SELECT id,Name FROM EmailTemplate WHERE Name in (:Label.B2C_OC_ChatTranscriptTemplate_BE,
                                                                                                 :Label.B2C_OC_ChatTranscriptTemplate_DE,
                                                                                                 :Label.B2C_OC_ChatTranscriptTemplate_AT,
                                                                                                 :Label.B2C_OC_ChatTranscriptTemplate_NL,
                                                                                             :Label.B2C_OC_ChatTranscriptTemplate_CH )];
                                                                                                */ 
        /*for(EmailTemplate ET : chatEmailTemplates){
            if(ET.Name.contains('BE'))
                AllChatEmailTemplates.put('BE', ET);
            if(ET.Name.contains('DE'))
                AllChatEmailTemplates.put('DE', ET);
            if(ET.Name.contains('AT'))
                AllChatEmailTemplates.put('AT', ET);
            if(ET.Name.contains('CH'))
                AllChatEmailTemplates.put('CH', ET);
            if(ET.Name.contains('NL'))
                AllChatEmailTemplates.put('NL', ET);
        }*/
          /**
    @Namrata:Code Added for US263974 to trigger country specific email template.
    **/
        String emailTempllateName;
        case cs = [select id, Country__c from case where id = :taskAttachmentList[0].WhatId];       
        B2C_CountrySettings__c countrySetting = B2C_CountrySettings__c.getInstance(cs.Country__c);
        if(countrySetting !=null){
            if(countrySetting .Chat_Transcript_Email_Template__c != null && countrySetting .Chat_Transcript_Email_Template__c !='')
            emailTempllateName = countrySetting .Chat_Transcript_Email_Template__c;
        else
            emailTempllateName = Label.B2C_OC_ChatTranscriptTemplate;
        }
        else
            emailTempllateName = Label.B2C_OC_ChatTranscriptTemplate; 
        EmailTemplate chatEmailTemplate = [SELECT id FROM EmailTemplate WHERE Name =:emailTempllateName];    
        //New requirement - End                                                               
        //EmailTemplate chatEmailTemplate = [SELECT id FROM EmailTemplate WHERE Name =:Label.B2C_OC_ChatTranscriptTemplate];    
        OrgWideEmailAddress[] owea = [select Id,DisplayName from OrgWideEmailAddress where Address =: Label.B2C_OC_noReply];
        chatTranscriptMail= new Messaging.SingleEmailMessage();
        chatTranscriptMail.setToAddresses(new List<string>{taskAttachmentList[0].Chat_Email__c});
        //New requirement - Start
        /*if(AllChatEmailTemplates.get(cs.country__c) != null){
            chatTranscriptMail.setTemplateId(AllChatEmailTemplates.get(cs.country__c).id);
        }else{
            chatTranscriptMail.setTemplateId(chatEmailTemplate .id);
        }*/
        
        chatTranscriptMail.setTemplateId(chatEmailTemplate .id);
        //New requirement - End   
        if ( owea!=null && !owea.IsEmpty() ) {
                chatTranscriptMail.setOrgWideEmailAddressId(owea.get(0).Id);
            } 
        transient Messaging.EmailFileAttachment [] efaList = new  List<Messaging.EmailFileAttachment> () ;
        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
        efa.setFileName(newTriggerList[0].Name);
        efa.setBody(newTriggerList[0].Body);
        efa.setContentType('text/html');
        efaList.add(efa) ;
        if(efaList != null) {
        chatTranscriptMail.setFileAttachments(efaList) ;
        }        
        If(caseContactIdMap.get(taskAttachmentList[0].WhatId)!=null) {
            chatTranscriptMail.setWhatId(taskAttachmentList[0].WhatId);
            chatTranscriptMail.setTargetObjectId(caseContactIdMap.get(taskAttachmentList[0].WhatId));
            EmailMessageList.add(chatTranscriptMail);
        }Else{
             list<id> contactidlist= new list<id>();
             contact dummycontact = new contact();
             dummycontact.LastName='DummyContact';
             dummycontact.email='DummyContact@gmail.com';
             try {
                    insert dummycontact;
                } catch(DmlException e) {
                    system.debug('Contact not created'+ e.getMessage());
                } 
             if(dummyContact!=null && dummyContact.Id!=null) {                
                 List<Messaging.SingleEmailMessage> dummyMessageList= new List<Messaging.SingleEmailMessage>();
                 chatTranscriptMail.setTargetObjectId(dummyContact.Id);
                 chatTranscriptMail.setwhatId(taskAttachmentList[0].WhatId);
                 dummyMessageList.add(chatTranscriptMail);
                 Savepoint sp = Database.setSavepoint();
                 Messaging.sendEmail(dummyMessageList);
                 Database.rollback(sp);
                 contactidlist.add(dummycontact.id);
                 delete dummycontact;
                 Database.emptyRecycleBin(contactidlist);
                 for (Messaging.SingleEmailMessage dummyemailLoopVar: dummyMessageList) {
                 Messaging.SingleEmailMessage emailMessageToSend = new Messaging.SingleEmailMessage();
                 emailMessageToSend.setToAddresses(dummyemailLoopVar.getToAddresses());
                 emailMessageToSend.setHTMLBody(dummyemailLoopVar.getHTMLBody());
                 emailMessageToSend.setSubject(dummyemailLoopVar.getSubject());
                 emailMessageToSend.setOrgWideEmailAddressId(owea.get(0).Id);
                 if(efaList != null) {
                    emailMessageToSend.setFileAttachments(efaList) ;
                 }
                 EmailMessageList.add(emailMessageToSend );
                }
            }
        }
        If(EmailMessageList!=null && !EmailMessageList.IsEmpty()) {
           try {
            Messaging.sendEmail(EmailMessageList);
           }
           catch (Exception e) {
            System.debug('The following exception has occurred: ' + e.getMessage());
           }
        }
        
    }
   
}