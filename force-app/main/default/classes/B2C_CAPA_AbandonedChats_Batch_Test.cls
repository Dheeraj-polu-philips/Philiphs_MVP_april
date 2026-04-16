/*===================================================================================
* Class :          	B2C_CAPA_AbandonedChats_Batch_Test 
* Author :          Rohit Saraogi
* Version :         1.0
* Description :     
* Created Date :    12-April-2022
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
@istest
public class B2C_CAPA_AbandonedChats_Batch_Test{
       
		static testmethod void caseTestMethod(){
        String ownerId = [Select Id From User Where Name = 'Automated Process'].Id;
        String RecTypeId= [select Id from RecordType where (Name='Person Account') and (SobjectType='Account')].Id;
            
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        Account personAccount = new Account();
        personAccount.RecordTypeId= accountRecordTypeId;
        personAccount.FirstName = 'James';
        personAccount.LastName = 'Harrison';
        personAccount.PersonEmail = 'mayank.jain2007@gmail.com';
        personAccount.Phone='1234567890';
        personAccount.AccountNumber='98765';
        personAccount.PersonOtherPostalCode='567';
        personAccount.BillingCountry = 'India';
        personAccount.BillingPostalCode='876';
        personAccount.ShippingPostalCode='345';
        personAccount.PersonOtherCity='Pune';
        personAccount.BillingCity='Mumbai';
        personAccount.ShippingCity ='Nagpur';
        personAccount.PersonOtherStreet='Bandra'; 
        personAccount.BillingStreet = 'Worli';
        personAccount.ShippingStreet='Dadar';
        personAccount.UUID__c='1b9f67c1-9b06-4d55-8e07-3b44937f4d7b';
        personAccount.PersonOtherCountry = 'India';
        personAccount.PersonOtherState = 'Karnataka';
        personAccount.PersonMobilePhone = '1234567890';
        insert personAccount;
            
        Case oppty = new Case();
        oppty.AccountId = personAccount.Id;
		oppty.status = 'New';
        oppty.OwnerId = ownerId;
        oppty.Origin = 'Chat';
        oppty.caseCustomEmail__c = 'testcapa@philips.com';
        oppty.Description = 'I got a burn';
		insert oppty;
            
        LiveChatVisitor lcv = new LiveChatVisitor();
        insert lcv; 
        String buttonId = [Select Id From LiveChatButton Where DeveloperName = 'Care_US_General'].Id;
        LiveChatTranscript liveChatId = new LiveChatTranscript(); 
        liveChatId.CaseId = oppty.Id;
        liveChatId.LiveChatVisitorId = lcv.Id;
        liveChatId.LiveChatButtonId = buttonId;
        insert liveChatId;
        LiveChatTranscriptEvent lcte = new LiveChatTranscriptEvent();
        lcte.Type = 'ChasitorIdleTimeout';  
        lcte.LiveChatTranscriptId = liveChatId.Id ;
        lcte.Time = system.now();
        insert lcte;
            
        Case oppty1 = new Case();
		oppty1.status = 'New';
        oppty1.AccountId = personAccount.Id;
        oppty1.OwnerId = ownerId;
        oppty1.Origin = 'Chat';
        oppty1.Description = 'I want to connect';
        oppty1.caseCustomEmail__c = 'testcapa@philips.com';
		insert oppty1; 
            
        LiveChatTranscript liveChatId1 = new LiveChatTranscript();
        liveChatId1.CaseId = oppty1.Id;
        liveChatId1.LiveChatVisitorId = lcv.Id;
        liveChatId1.LiveChatButtonId = buttonId;
        insert liveChatId1;
        LiveChatTranscriptEvent lcte1 = new LiveChatTranscriptEvent();
        lcte1.Type = 'ChasitorIdleTimeout';  
        lcte1.LiveChatTranscriptId = liveChatId1.Id ;
        lcte1.Time = system.now();
        insert lcte1;
            
        List<LiveChatTranscript> AliveChatId = new List<LiveChatTranscript>{};
        Set<Id> caseId = new Set<Id>();
        For(LiveChatTranscript lct : AliveChatId){
            caseId.add(liveChatId.CaseId);
            caseId.add(liveChatId1.CaseId);
        } 
            
        Safety_Word_Language_By_Country__c swlbc = new Safety_Word_Language_By_Country__c();
        swlbc.Name = 'Care_US_General';
        swlbc.Languages__c = 'EN';
        swlbc.Email_Template__c = 'CAPA Non-safety';
        insert swlbc;
        Safety_Word_By_Language__c swbl = new Safety_Word_By_Language__c();
        swbl.Name = 'EN';
        swbl.Word_Set_1__c = 'cut,burn';
        insert swbl;
         
        B2C_CAPA_AbandonedChats_Batch opptybatch = new B2C_CAPA_AbandonedChats_Batch();
		Database.executebatch(opptybatch);
		
	}
}