@isTest
public class B2C_businessHourcheckinBot_Test {
    
    @isTest(SeeAllData=false)
    static void BusinessHourCheckTestMethod()  {
        
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)
            
        {
            BusinessHours stdBusinessHours = [select id from BusinessHours where Name = 'Default'];
            Group grp = [Select id from Group where DeveloperName='Whatsapp_Messaging_Care_India_General' limit 1];

            MessagingChannel MC1 = new MessagingChannel();
            MC1.BusinessHoursId =stdBusinessHours.id;
            MC1.DeveloperName='WhatsappChannel';
            MC1.ConsentType='ImplicitOptIn';
            MC1.IsActive=true;
            MC1.RoutingType='OmniQueue';
            MC1.MasterLabel='WhatsappChannel';
            MC1.InitialResponse='Dear customer, thank you for reaching out to us. We will reply to your message within opening hours.';
            MC1.IsoCountryCode='IN';
            MC1.MessageType='WhatsApp';
            MC1.TargetQueueId=grp.id;
            MC1.MessagingPlatformKey='whatsapp:+919000001236';
            Insert MC1;    

            MessagingEndUser objMsgUser1 = new MessagingEndUser();
            //objMsgUser.ContactId = '<ContactId>';
            objMsgUser1.MessagingChannelId = MC1.id;
            objMsgUser1.MessagingConsentStatus = 'ImplicitlyOptedIn';
            objMsgUser1.MessageType = 'WhatsApp';
            objMsgUser1.MessagingPlatformKey = 'whatsapp:+919000001236';
            objMsgUser1.Name = 'TestWhatsapp';
            insert objMsgUser1; 
            
            List<MessagingSession> MSList = new list<MessagingSession>();
            MessagingSession MS = new MessagingSession();
            MS.StartTime = Datetime.now() - 25 ;
            MS.EndTime = Datetime.now();
            MS.MessagingEndUserId = objMsgUser1.Id;
            MS.MessagingChannelId = MC1.Id;
            MS.Has_Message_Sent__c =false;
            MS.Status='Waiting';
            MSList.add(MS);
            Insert MSList;
            
            
           
            List<B2C_businessHourcheckinBot.botInput> cbiList = new  List<B2C_businessHourcheckinBot.botInput>();
            B2C_businessHourcheckinBot.botInput cbi = new  B2C_businessHourcheckinBot.botInput  ();
            cbi.MsgSession = MS.Id;
            cbi.MsgChannel = MC1.id;
            cbiList.add(cbi);
            System.debug('CBI_LIST' + cbilist[0]);
            Test.startTest();
            B2C_businessHourcheckinBot.checkHours(cbiList);
            B2C_DisplayListofRecords.getRecord(MS.id);
            Test.stopTest();   
        }
    }
}