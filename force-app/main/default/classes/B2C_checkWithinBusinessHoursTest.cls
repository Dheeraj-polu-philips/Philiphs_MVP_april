@isTest
public class B2C_checkWithinBusinessHoursTest {

    @isTest
    static void withinBusinessHoursTest(){
        User usr = [Select id from User where id=:userinfo.getUserId()];
       
        Group grp =[Select Id from Group where Name='Line Fallback queue Thailand' and type = 'Queue' limit 1];
        
        QueuesObject testQueue = new QueueSObject(QueueID = grp.id, SObjectType = 'Case');
        insert testQueue;       
        
        System.RunAs(usr)
            
        {
            MessagingChannel mc1 = new MessagingChannel();
            
            mc1.DeveloperName='WhatsappChannel90';
            mc1.ConsentType='ImplicitOptIn';
            mc1.IsActive=true;
            mc1.MasterLabel='Philips Care - TH';
            mc1.InitialResponse='Dear customer, thank you for reaching out to us. We will reply to your message within opening hours.';
            mc1.IsoCountryCode='IN';
            mc1.MessageType='WhatsApp';
            mc1.MessagingPlatformKey='whatsapp:+919000001237';
            Insert mc1;    
            
       MessagingEndUser objMsgUser1 = new MessagingEndUser();
            //objMsgUser.ContactId = '<ContactId>';
            objMsgUser1.MessagingChannelId = MC1.id;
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
            
            
            List<B2C_checkWithinBusinessHours.BotInput> cbiList = new  List<B2C_checkWithinBusinessHours.BotInput>();
            B2C_checkWithinBusinessHours.BotInput cbi = new  B2C_checkWithinBusinessHours.BotInput();
            cbi.MsgSession = ms.Id;
            cbi.BHName = 'BusinessHour_Netherlands';
            cbiList.add(cbi);
            
            System.debug('CBI_LIST' + cbilist[0]);
        List<String> bhName = new List<String>();
        bhName.add('BusinessHour_Netherlands');
        Test.startTest();
        B2C_checkWithinBusinessHours.makeGetCallout(cbiList);
        Test.stopTest();
        
    }
        
    }
    
    
}