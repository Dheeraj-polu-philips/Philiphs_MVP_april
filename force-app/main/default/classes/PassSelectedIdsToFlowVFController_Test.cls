@isTest
private class PassSelectedIdsToFlowVFController_Test {
    
    @isTest(SeeAllData=false)
    static void PassSelectedIdsToFlowVFControllerTest()  {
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
            MC1.MasterLabel='Whatsapp Netherlands-+31634336579';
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
            MS.StartTime = Datetime.now() + 25 ;
            MS.MessagingEndUserId = objMsgUser1.Id;
            MS.MessagingChannelId = MC1.Id;
            MS.Has_Message_Sent__c =false;
            MS.Status='Waiting';
            MSList.add(MS);
            Insert MSList;
            
            
            
            case cs = new case();
            cs.status='In Progress';
            cs.B2C_Messaging_User__c=objMsgUser1.id;
            cs.Origin='WhatsApp';
            cs.Business_Type__c='PH';
            insert cs;
            
            Test.startTest();
            Test.setCurrentPage(Page.PassSelectedIdsToFlowVF);
            ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(MSList);
            stdSetController.setSelected(MSList);
            PassSelectedIdsToFlowVFController ext = new PassSelectedIdsToFlowVFController(stdSetController);
            Test.stopTest();
        }
    }
    
    @isTest(SeeAllData=true)
    static void PassSelectedIdsToFlowVFControllerTest2()  {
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
            DateTime dt = System.now();
            DateTime earlier = dt.addHours(-40);
            MS.StartTime = earlier;
            MS.MessagingEndUserId = objMsgUser1.Id;
            MS.MessagingChannelId = MC1.Id;
            MS.Has_Message_Sent__c =false;
            MS.Status='Waiting';
            MSList.add(MS);
            Insert MSList;
            
            
            
            case cs = new case();
            cs.status='In Progress';
            cs.B2C_Messaging_User__c=objMsgUser1.id;
            cs.Origin='WhatsApp';
            cs.Business_Type__c='PH';
            insert cs;
            
            
            
            
            Test.startTest();
            Test.setCurrentPage(Page.PassSelectedIdsToFlowVF);
            ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(MSList);
            stdSetController.setSelected(MSList);
            PassSelectedIdsToFlowVFController ext = new PassSelectedIdsToFlowVFController(stdSetController);
            //Page reference to your VF Page
            PageReference pageRef = Page.PassSelectedIdsToFlowVF;
            Test.setCurrentPage(pageRef);
            
            //Pass necessary parameter
            pageRef.getParameters().put('Id',MS.id); 
            
            
            //Call pageRef mymethod
            PageReference objPageRef = ext.getlistView();
            
            Test.stopTest();
        }
    }
}