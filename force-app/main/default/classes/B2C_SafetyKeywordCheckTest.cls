/************************************************************************************************
Name: B2C_SafetyKeywordCheck
Copyright © Philips
=================================================================================================
Purpose: Validaiton Safety key in Messaging session and assign the case to Agent.
=================================================================================================

Test Class: B2C_SafetyKeywordCheck , Method: B2C_SafetyKeywordCheckTest
History 
VERSION     AUTHOR       DATE             USNO				DETAIL					
1.0         Vedha S     03/10/2023       					This class will validate Safety key on Messaging Session.

************************************************************************************************/
@IsTest
public class B2C_SafetyKeywordCheckTest {
    
     @isTest(SeeAllData=false)
    static void sendTestMethod()  {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        Group grp = new Group(Name='test group', Type='Queue');
        insert grp;
        QueuesObject testQueue = new QueueSObject(QueueID = grp.id, SObjectType = 'Case');
        insert testQueue;
        
         System.RunAs(usr)
            
        {
            MessagingChannel mc1 = new MessagingChannel();
            //mc1.BusinessHoursId ='Test';
            mc1.DeveloperName='WhatsappChannel';
            mc1.ConsentType='ImplicitOptIn';
            mc1.IsActive=true;
            mc1.RoutingType='OmniQueue';
            mc1.MasterLabel='WhatsappChannel';
            mc1.InitialResponse='Dear customer, thank you for reaching out to us. We will reply to your message within opening hours.';
            mc1.IsoCountryCode='IN';
            mc1.MessageType='WhatsApp';
            mc1.TargetQueueId=grp.id;
            mc1.MessagingPlatformKey='whatsapp:+919000001236';
            Insert mc1;    
            
            MessagingEndUser objMsgUser1 = new MessagingEndUser();
            objMsgUser1.MessagingChannelId = mc1.id;
            objMsgUser1.MessagingConsentStatus = 'ImplicitlyOptedIn';
            objMsgUser1.MessageType = 'WhatsApp';
            objMsgUser1.MessagingPlatformKey = 'whatsapp:+919000001236';
            objMsgUser1.Name = 'TestWhatsapp';
            insert objMsgUser1; 
            
            MessagingSession ms = new MessagingSession();
            ms.StartTime = Datetime.now() - 25 ;
            ms.EndTime = Datetime.now();
            ms.MessagingEndUserId = objMsgUser1.Id;
            ms.MessagingChannelId = mc1.Id;
            ms.Has_Message_Sent__c =false;
            ms.Status='Waiting';
            Insert ms;            
            
            Account acc = new account();
            acc.lastname='messaginguser';
            acc.Home_Phone_Ext__pc='23123123';
            insert acc;            
            
            case cs = new case();
            cs.status='New';
            cs.AccountId=acc.id;
            cs.Origin='WhatsApp';
            insert cs;
            
            wa_Channel_vs_Country__c wc = new wa_Channel_vs_Country__c();
            wc.Name = 'whatsapp:+33674539751';
            wc.Country__c = 'EN';
            insert wc;
            
            Safety_Word_By_Language__c safetyL = new Safety_Word_By_Language__c();
            safetyL.Name = 'EN';
            safetyL.Word_Set_1__c = 'cut,bleed';
            insert safetyL;
            
            List<B2C_SafetyKeywordCheck.ChatBotInput> cbiList = new  List<B2C_SafetyKeywordCheck.ChatBotInput>();
            B2C_SafetyKeywordCheck.ChatBotInput cbi = new  B2C_SafetyKeywordCheck.ChatBotInput();
            cbi.lastCustomerInput = 'Hello,J ai une Allerg à mon doigt.';
            cbi.channelName = 'whatsapp:+33674539751';
            cbiList.add(cbi);
            Test.startTest();
            B2C_SafetyKeywordCheck.checkMSKey(cbiList);
            Test.stopTest();   
        }
    }

}