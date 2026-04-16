@IsTest
public class B2C_Enhanced_bot2messagingsession_Test {
    
    @isTest
    static void sendTestMethod()  {
        
        User usr = [Select id from User where id=:userinfo.getUserId()];
       	Group grp =[Select Id from Group where Name='Line Fallback queue Thailand' and type = 'Queue' limit 1];
        
        QueuesObject testQueue = new QueueSObject(QueueID = grp.id, SObjectType = 'Case');
        insert testQueue;       
        
        String intResp ='Dear customer, thank you for reaching out to us. We will reply to your message within opening hours.';
        System.RunAs(usr)
            
        {
            MessagingChannel mc1 = new MessagingChannel();
            mc1.DeveloperName='WhatsappChannel90';
            mc1.ConsentType='ImplicitOptIn';
            mc1.IsActive=true;
            mc1.MasterLabel='Philips Care - TH';
            mc1.InitialResponse=intResp;
            mc1.IsoCountryCode='IN';
            mc1.MessageType='WhatsApp';
            mc1.MessagingPlatformKey='whatsapp:+919000001237';
            Insert mc1;    
            
            MessagingEndUser objMsgUser1 = new MessagingEndUser();
            objMsgUser1.MessagingChannelId = mc1.id;
            objMsgUser1.MessagingConsentStatus = 'ImplicitlyOptedIn';
            objMsgUser1.MessageType = 'WhatsApp';
            objMsgUser1.MessagingPlatformKey = 'whatsapp:+919000001237';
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
            cs.status='In Progress';
            cs.AccountId=acc.id;
            cs.OwnerId=grp.id;
            cs.B2C_Messaging_User__c=objMsgUser1.id;
            cs.Origin= mc1.MessageType;
            cs.Business_Type__c='PH';
            insert cs;
            
            List<B2C_Enhanced_bot2messagingsession.ChatBotInput> cbiList = new  List<B2C_Enhanced_bot2messagingsession.ChatBotInput>();
            B2C_Enhanced_bot2messagingsession.ChatBotInput cbi = new  B2C_Enhanced_bot2messagingsession.ChatBotInput();
            cbi.messagingsessionId = ms.Id;
            cbi.endUserId = objMsgUser1.id;
            cbi.isSafety = false;
            cbi.Old_CaseNumber = '';
            cbi.isOld_Case = false;
            cbiList.add(cbi);
            System.debug('CBI_LIST' + cbilist[0]);
            Test.startTest();
            B2C_Enhanced_bot2messagingsession.checkMS(cbiList);
            Test.stopTest();                            
        }
    }

    

    @isTest
    static void sendTestMethod2()  {
        
        User usr = [Select id from User where id=:userinfo.getUserId()];
       
		Group grp =[Select Id from Group where Name='Line Fallback queue Thailand' and type = 'Queue' limit 1];
        
        QueuesObject testQueue = new QueueSObject(QueueID = grp.id, SObjectType = 'Case');
        insert testQueue;       
        
        String intResp ='Dear customer, thank you for reaching out to us. We will reply to your message within opening hours.';
        System.RunAs(usr)
            
        {
            MessagingChannel mc1 = new MessagingChannel();
            mc1.DeveloperName='WhatsappChannel90';
            mc1.ConsentType='ImplicitOptIn';
            mc1.IsActive=true;
            mc1.MasterLabel='Philips Care - TH';
            mc1.InitialResponse=intResp;
            mc1.IsoCountryCode='IN';
            mc1.MessageType='WhatsApp';
            mc1.MessagingPlatformKey='whatsapp:+919000001237';
            Insert mc1;    
            
            MessagingEndUser objMsgUser1 = new MessagingEndUser();
            objMsgUser1.MessagingChannelId = mc1.id;
            objMsgUser1.MessagingConsentStatus = 'ImplicitlyOptedIn';
            objMsgUser1.MessageType = 'WhatsApp';
            objMsgUser1.MessagingPlatformKey = 'whatsapp:+919000001237';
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
            acc.Lastname='messaginguser';
            acc.Home_Phone_Ext__pc='23123123';
            acc.PersonOtherCountry='India';
            insert acc;
            
            Product2 pd = new product2();
            pd.name='testproduct1243';
            pd.zqu__SKU__c='1212';
            pd.zqu__SKU2__c='32123';
            insert pd;
            
            case cs = new case();
            cs.status='Closed';
            cs.Case_Domain__c='CARE';
            cs.B2C_Case_Issue__c = 'Sustainability';
            cs.Case_Reason__c='Recycling queries';
            cs.Case_Action_Resolution__c='Referral';
            cs.Case_Type__c='Philips Brand';
            cs.Product__c=pd.id;
            cs.AccountId=acc.id;
            cs.B2C_Messaging_User__c=objMsgUser1.id;
            cs.Origin= mc1.MessageType;
            cs.Business_Type__c='PH';
            insert cs;
            
            List<B2C_Enhanced_bot2messagingsession.ChatBotInput> cbiList = new  List<B2C_Enhanced_bot2messagingsession.ChatBotInput>();
            B2C_Enhanced_bot2messagingsession.ChatBotInput cbi = new  B2C_Enhanced_bot2messagingsession.ChatBotInput();
            cbi.messagingsessionId = ms.Id;
            cbi.endUserId = objMsgUser1.id;
            cbi.isSafety = false;
            cbi.Old_CaseNumber = '';
            cbi.isOld_Case = false;
            //cbi.Channel_Name=MC1.MasterLabel;
            cbiList.add(cbi);
            System.debug('CBI_LIST' + cbilist[0]);
            Test.startTest();
            B2C_Enhanced_bot2messagingsession.checkMS(cbiList);
            B2C_DisplayListofRecords.getRecord(ms.id);
            Test.stopTest();            
        }
    }



    @isTest
    static void sendTestMethod3()  {
        
        User usr = [Select id from User where id=:userinfo.getUserId()];
       
        Group grp =[Select Id from Group where Name='Line Fallback queue Thailand' and type = 'Queue' limit 1];
        
        QueuesObject testQueue = new QueueSObject(QueueID = grp.id, SObjectType = 'Case');
        insert testQueue;       
        
        String intResp ='Dear customer, thank you for reaching out to us. We will reply to your message within opening hours.';
        System.RunAs(usr)
            
        {
            MessagingChannel mc1 = new MessagingChannel();
            mc1.DeveloperName='WhatsappChannel90';
            mc1.ConsentType='ImplicitOptIn';
            mc1.IsActive=true;
            mc1.MasterLabel='Philips Care - TH';
            mc1.InitialResponse=intResp;
            mc1.IsoCountryCode='IN';
            mc1.MessageType='WhatsApp';
            mc1.MessagingPlatformKey='whatsapp:+919000001237';
            Insert mc1;    
            
            MessagingEndUser objMsgUser1 = new MessagingEndUser();
            objMsgUser1.MessagingChannelId = mc1.id;
            objMsgUser1.MessagingConsentStatus = 'ImplicitlyOptedIn';
            objMsgUser1.MessageType = 'WhatsApp';
            objMsgUser1.MessagingPlatformKey = 'whatsapp:+919000001237';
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
            cs.status='In Progress';
            cs.AccountId=acc.id;
            cs.OwnerId=grp.id;
            cs.B2C_Messaging_User__c=objMsgUser1.id;
            cs.Origin= mc1.MessageType;
            cs.Business_Type__c='PH';
            insert cs;
            
            List<B2C_Enhanced_bot2messagingsession.ChatBotInput> cbiList = new  List<B2C_Enhanced_bot2messagingsession.ChatBotInput>();
            B2C_Enhanced_bot2messagingsession.ChatBotInput cbi = new  B2C_Enhanced_bot2messagingsession.ChatBotInput();
            cbi.messagingsessionId = ms.Id;
            cbi.endUserId = objMsgUser1.id;
            cbi.isSafety = false;
            cbi.Old_CaseNumber = cs.Id;
            cbi.isOld_Case = true;
            cbiList.add(cbi);
            System.debug('CBI_LIST' + cbilist[0]);
            Test.startTest();
            B2C_Enhanced_bot2messagingsession.checkMS(cbiList);
            Test.stopTest();                                                   
        }
    }
}