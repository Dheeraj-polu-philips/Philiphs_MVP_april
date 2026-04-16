@IsTest
public class B2C_invokeReminderFlow_Test {
    
    @IsTest
    static void testInhancedFlow(){
        
        User usr = [Select id from User where id=:userinfo.getUserId()];
        
        System.RunAs(usr){
            
            MessagingChannel mc = new MessagingChannel();
            mc.DeveloperName='LINEChannel90';
            mc.ConsentType='ImplicitOptIn';
            mc.IsActive=true;
            mc.MasterLabel='Philips Care - TH';
            mc.IsoCountryCode='IN';
            mc.MessageType='Line';
            mc.MessagingPlatformKey='whatsapp:+919000001237';
            Insert mc;    
            
            MessagingEndUser objMsgUser = new MessagingEndUser();
            objMsgUser.MessagingChannelId = mc.id;
            objMsgUser.MessagingConsentStatus = 'ImplicitlyOptedIn';
            objMsgUser.MessageType = 'WhatsApp';
            objMsgUser.MessagingPlatformKey = 'whatsapp:+919000001237';
            objMsgUser.Name = 'TestWhatsapp';
            insert objMsgUser; 
            
            MessagingSession ms = new MessagingSession();
            ms.StartTime = Datetime.now() - 25 ;
            ms.EndTime = Datetime.now();
            ms.MessagingEndUserId = objMsgUser.Id;
            ms.MessagingChannelId = mc.Id;
            ms.Has_Message_Sent__c =false;
            ms.Status='Waiting';
            Insert ms;
            
            Account acc = new account();
            acc.lastname='messaginguser';
            insert acc;
            
            
            List<B2C_invokeReminderFlow.Flowinput> rtList= new List<B2C_invokeReminderFlow.Flowinput>();
            B2C_invokeReminderFlow.Flowinput rti = new B2C_invokeReminderFlow.Flowinput();
            rti.MessagingChannelId=mc.id;
            rti.MessagingEndUserId=objMsgUser.id;
            rti.MessagingSessionId=ms.id;
            rtList.add(rti);
            Test.startTest();
            B2C_invokeReminderFlow.invokeEnhancedSubflowsAsync(rtList);
            Test.stopTest();
            
        }
    }
}