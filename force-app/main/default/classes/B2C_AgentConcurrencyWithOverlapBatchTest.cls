/*===================================================================================
* Class :          B2C_AgentConcurrencyWithOverlapBatchTest 
* Author :         Mehaboob Arshiya
* Version :        1.0
* Description :    Test class for B2C_AgentConcurrencyWithOverlapBatch
* Created Date :   03-March-2025
* Iteration :      1
==================================================================================*/

@isTest(seeAllData = true)
private class B2C_AgentConcurrencyWithOverlapBatchTest {
    
	@isTest
    static void sendTestMethod()  {
        
        User usr = [Select id from User where id=:userinfo.getUserId()];        
        System.RunAs(usr)            
        {
            List<MessagingChannel> lstMessagingChannel = new List<MessagingChannel>();
            B2C_MIAW_Setting__mdt md = [select id, country__c, Queue_Id__c from B2C_MIAW_Setting__mdt Where country__c = 'DE' limit 1];
            
            MessagingChannel mc1 = new MessagingChannel();
            mc1.DeveloperName='Philips_Chat_WhatsChannel_Channel_LT1';
            mc1.ConsentType='ImplicitOptIn';
            mc1.IsActive=true;
            mc1.MasterLabel='Philips Chat WhatsChannel Channel LT1';
            mc1.MessageType='WhatsApp';
            mc1.MessagingPlatformKey='WhatsChannel001';
            mc1.IsoCountryCode = 'BR';
            lstMessagingChannel.add(mc1);  
            
            MessagingChannel mc2 = new MessagingChannel();
            mc2.DeveloperName='Philips_Chat_EmbeddedMessagingChannel_LT1';
            mc2.ConsentType='ImplicitOptIn';
            mc2.IsActive=true;
            mc2.MasterLabel='Philips Chat EmbeddedMessaging Channel LT1';
            mc2.MessageType='EmbeddedMessaging';
            mc2.MessagingPlatformKey='EmbeddedChannel001';
            lstMessagingChannel.add(mc2);
            
            MessagingChannel mc3 = new MessagingChannel();
            mc3.DeveloperName='Philips_Chat_Line_Channel_LT1';
            mc3.ConsentType='ImplicitOptIn';
            mc3.IsActive=true;
            mc3.MasterLabel='Philips Chat Line Channel LT1';
            mc3.MessageType='Line';
            mc3.MessagingPlatformKey='LineChannel001';
            mc3.IsoCountryCode = 'US';
            lstMessagingChannel.add(mc3);  

            Insert lstMessagingChannel;
            
            
            List<MessagingEndUser> lstMessagingEndUser = new List<MessagingEndUser>();
            
            MessagingEndUser objMsgUser1 = new MessagingEndUser();
            objMsgUser1.MessagingChannelId = lstMessagingChannel[0].id;
            objMsgUser1.MessagingConsentStatus = 'ImplicitlyOptedIn';
            objMsgUser1.MessageType = 'WhatsApp';
            objMsgUser1.MessagingPlatformKey = 'WhatsChannel001';
            objMsgUser1.Name = 'TestembeddedMessaging1';
            lstMessagingEndUser.add(objMsgUser1);
            
            MessagingEndUser objMsgUser2 = new MessagingEndUser();
            objMsgUser2.MessagingChannelId = lstMessagingChannel[1].id;
            objMsgUser2.MessagingConsentStatus = 'ImplicitlyOptedIn';
            objMsgUser2.MessageType = 'EmbeddedMessaging';
            objMsgUser2.MessagingPlatformKey = 'EmbeddedChannel001';
            objMsgUser2.Name = 'TestembeddedMessaging2';
            lstMessagingEndUser.add(objMsgUser2); 
            
            MessagingEndUser objMsgUser3 = new MessagingEndUser();
            objMsgUser3.MessagingChannelId = lstMessagingChannel[2].id;
            objMsgUser3.MessagingConsentStatus = 'ImplicitlyOptedIn';
            objMsgUser3.MessageType = 'Line';
            objMsgUser3.MessagingPlatformKey = 'LineChannel001';
            objMsgUser3.Name = 'TestembeddedMessaging3';
            lstMessagingEndUser.add(objMsgUser3);
            
            Insert lstMessagingEndUser;
            
            List<MessagingSession> lstMessagingSession = new List<MessagingSession>();
            
            MessagingSession ms = new MessagingSession();
            ms.StartTime = Datetime.now() - 25 ;
            ms.EndTime = Datetime.now() + 1;
            ms.MessagingEndUserId = lstMessagingEndUser[0].Id;
            ms.MessagingChannelId = lstMessagingChannel[0].Id;
            ms.Has_Message_Sent__c =false;
            ms.Status='Ended';
            ms.Queue_Id__c = md.Queue_Id__c;
            ms.ownerid = usr.Id;
            ms.AcceptTime = Datetime.now();
            lstMessagingSession.add(ms);
            
            MessagingSession ms2 = new MessagingSession();
            ms2.StartTime = Datetime.now() - 25 ;
            ms2.EndTime = Datetime.now() + 1;
            ms2.MessagingEndUserId = lstMessagingEndUser[1].Id;
            ms2.MessagingChannelId = lstMessagingChannel[1].Id;
            ms2.Has_Message_Sent__c =false;
            ms2.Status='Ended';
            ms2.Queue_Id__c = md.Queue_Id__c;
            ms2.ownerid = usr.Id;
            ms2.AcceptTime = Datetime.now();
            lstMessagingSession.add(ms2);
            
            MessagingSession ms3 = new MessagingSession();
            ms3.StartTime = Datetime.now() - 25 ;
            ms3.EndTime = Datetime.now() + 1;
            ms3.MessagingEndUserId = lstMessagingEndUser[2].Id;
            ms3.MessagingChannelId = lstMessagingChannel[2].Id;
            ms3.Has_Message_Sent__c =false;
            ms3.Status='Ended';
            ms3.Queue_Id__c = md.Queue_Id__c;
            ms3.ownerid = usr.Id;
            ms3.AcceptTime = Datetime.now();
            lstMessagingSession.add(ms3);
            
            Insert lstMessagingSession;
            List<B2C_Concurrency_Batch__c> bc = new List<B2C_Concurrency_Batch__c>();
			B2C_Concurrency_Batch__c inRecord = new B2C_Concurrency_Batch__c();
            
            bc = [Select Name,B2C_Countries__c,Batch_DateTime__c from B2C_Concurrency_Batch__c WHERE B2C_Countries__c = 'DE' limit 1];
            if(bc.isEmpty()){
                bc = [Select Name,B2C_Countries__c,Batch_DateTime__c from B2C_Concurrency_Batch__c WHERE Name = 'DE' limit 1];
                
                if(!bc.isEmpty()){
                    bc[0].B2C_Countries__c = 'DE';
                	Update bc[0];
                }
                else{
                    inRecord.Name = 'DE';
                    inRecord.B2C_Countries__c = 'DE';
                	inRecord.Queue_Id__c = md.Queue_Id__c;
                	inRecord.Batch_DateTime__c = Datetime.now()-25;
                	Insert inRecord;
                }                
            }
            
            Test.startTest();
                B2C_AgentConcurrencyWithOverlapBatch obj = new B2C_AgentConcurrencyWithOverlapBatch();
                obj.processAgentConcurrency();
            
            	B2C_AgentConcurrencyBatch obj1 = new B2C_AgentConcurrencyBatch();
                obj1.processAgentConcurrency('DE', 'TestAngentConcurrency_DE');
            
            	B2C_ScheduleAgentConcurrencyWithOverlap job = new B2C_ScheduleAgentConcurrencyWithOverlap();
            	String cron_exp  = '0 0 23 * * ?';
            	system.schedule('ScheduleAgentConcurrency_DE', cron_exp, job);
            
            	B2C_ScheduleAgentConcurrency job1 = new B2C_ScheduleAgentConcurrency();
            	String cron_exp1  = '0 0 20 * * ?';
            	system.schedule('TestScheduleAgentConcurrency_DE', cron_exp1, job1);
            
            Test.stopTest();                            
        }
    }
}