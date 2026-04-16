/*===================================================================================
* Class :          B2C_MIAW_businessHourcheckinBot_Test 
* Author :         Naresh Chenikkayala
* Version :        1.0
* Description :    Test class for B2C_MIAW_businessHourcheckinBot
* Created Date :   27-March-2025
* Iteration :      1
==================================================================================*/

@isTest
public class B2C_MIAW_businessHourcheckinBot_Test {
    
    @isTest(SeeAllData=false)
    static void businessHourCheckTestMethod()  {
        
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)
            
        {
            BusinessHours stdBusinessHours = [select id from BusinessHours where Name = 'Default'];
            Group grp = [Select id from Group where DeveloperName='WhatsApp_Messaging_Argentina_Care' limit 1];

            MessagingChannel mc1 = new MessagingChannel();
            mc1.BusinessHoursId =stdBusinessHours.id;
            mc1.DeveloperName='WhatsappChannel';
            mc1.ConsentType='ImplicitOptIn';
            mc1.IsActive=true;
            mc1.RoutingType='OmniQueue';
            mc1.MasterLabel='WhatsappChannel';
            mc1.InitialResponse='Dear customer, thank you for reaching out to us. We will reply to your message within opening hours.';
            mc1.IsoCountryCode='AR';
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
            
            List<MessagingSession> msList = new list<MessagingSession>();
            MessagingSession ms = new MessagingSession();
            ms.StartTime = Datetime.now() - 25 ;
            ms.EndTime = Datetime.now();
            ms.MessagingEndUserId = objMsgUser1.Id;
            ms.MessagingChannelId = mc1.Id;
            ms.Has_Message_Sent__c =false;
            ms.country__c = 'AR';
            ms.Status='Waiting';
            msList.add(ms);
            Insert msList;
         
            List<B2C_MIAW_businessHourcheckinBot.BotInput> cbiList = new  List<B2C_MIAW_businessHourcheckinBot.BotInput>();
            B2C_MIAW_businessHourcheckinBot.BotInput cbi = new  B2C_MIAW_businessHourcheckinBot.BotInput();
            cbi.MsgSession = ms.Id;
            cbiList.add(cbi);
            System.debug('CBI_LIST' + cbilist[0]);
            Test.startTest();
            B2C_MIAW_businessHourcheckinBot.checkHours(cbiList);
            B2C_DisplayListofRecords.getRecord(ms.id);
            Test.stopTest();   
            
        }
    }
}