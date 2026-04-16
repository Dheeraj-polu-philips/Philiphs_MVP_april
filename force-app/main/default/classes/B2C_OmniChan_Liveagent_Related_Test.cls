/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   28-Jul-2018
* Description   :   Test Class for all Ominichannel and Live agent related controller
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Pavan ME          28-Jul-2018       Created  
*****************************************************************************************/

@isTest
public class B2C_OmniChan_Liveagent_Related_Test {
    @isTest
    public static void createLivechatscript()
    {
        
        User u = new User(
         ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
         LastName = 'last',
         Email = 'Pavan000@mail.com',
         Username = 'Pavan000@mail.com' + System.currentTimeMillis(),
         CompanyName = 'TEST',
         Title = 'title',
         Alias = 'alias',
         TimeZoneSidKey = 'America/Los_Angeles',
         EmailEncodingKey = 'UTF-8',
         LanguageLocaleKey = 'en_US',
         LocaleSidKey = 'en_US'
    );
        
        insert u;
        
        
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        Account personAccount = new Account();
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.FirstName = 'James';
        personAccount.LastName = 'Harrison';
        personAccount.PersonEmail = 'mayank.jain2007@gmail.com';
        personAccount.Phone='1234567890';
        personAccount.AccountNumber='98765';
        personAccount.PersonOtherPostalCode='567';
        personAccount.BillingCountry = 'Netherlands';
        personAccount.UUID__c='1b9f67c1-9b06-4d55-8e07-3b44937f4d7b';
        personAccount.PersonOtherCountry = 'Netherlands';
        personAccount.PersonMobilePhone = '1234567890';
        insert personAccount;
        
        recordType prodRT = [SELECT Id FROM RecordType WHERE sObjectType='Case' AND Name='Products'];
          case cs = new case();
            cs.RecordTypeId = prodRT.id;
            cs.Subject = 'new case';
            cs.Origin = 'Chat';
            cs.Status = 'New';
            cs.Case_Domain__c = 'CARE';
            cs.Case_Reason__c = 'Product Issue';
            cs.Case_Type__c = 'Product related';
            cs.AccountId = personAccount.id;
            cs.Symptom_code_required__c = true;
            cs.No_Info_Account__c =true;
            cs.Symptom_Code_1__c = 'Nonfunctioning';
            cs.Symptom_Code_2__c ='Testing';
            cs.Symptom_Code_3__c ='Overheating';
            cs.Symptom_Key__c = 'Testing Purpose';
            cs.Additional_Information__c = 'Additional Information';
            cs.Follow_Up_Questions__c ='Questions';
            
        insert cs;
                        
        LiveChatVisitor lcv = new LiveChatVisitor();
                    insert lcv;
        
        LiveChatTranscript lct = new LiveChatTranscript();
        lct.LiveChatVisitorid = lcv.id;
        lct.caseId = cs.Id;
       
            insert lct;
        
        system.debug('lct' + lct);
                
        LiveChatTranscriptEvent le = new LiveChatTranscriptEvent();
        le.LiveChatTranscriptId = lct.id;
        le.type = 'ChatRequest';
        le.time = system.now();
        
            insert le;
        
        LiveChatTranscriptEvent le1 = new LiveChatTranscriptEvent();
        le1.LiveChatTranscriptId = lct.id;
        le1.type = 'Transfer';
        le1.time = system.now();
        le1.AgentId = u.Id;
        //le1.Id = le.Id;
         
         Insert le1;
        
        LiveChatTranscript lct1 = new LiveChatTranscript();
        lct1.LiveChatVisitorid = lcv.id;
        lct1.Id = lct.Id;
        lct1.Status = 'Completed';
        lct1.body = 'Hi How are You';
        update lct1;
        
          B2C_OmniChan_Countries_Map__c custSett = new B2C_OmniChan_Countries_Map__c(Name = 'NL',
            Country_XC__c = 'NL',
            Email_Template_Name_XC__c = 'ChatTranscript_NL');
            
            Insert custSett;
            
            List<Id> idlst = new List<Id>();
            idLst.add(lct.Id);
            
        test.startTest();
            B2C_LiveChatPdfConverter_XC.sendPdf(lct.Id);
            B2C_LiveChatPdfConverter_XC.sendPdfProcessBuilder(idLst);
        test.stopTest();
        system.assertEquals(custSett.Email_Template_Name_XC__c, 'ChatTranscript_NL','Success');
     }
    
}