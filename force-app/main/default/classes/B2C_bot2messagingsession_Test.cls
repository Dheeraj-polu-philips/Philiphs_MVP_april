@IsTest
public class B2C_bot2messagingsession_Test {
    
    @isTest(SeeAllData=false)
    static void SendTestMethod()  {
        
        User usr = [Select id from User where id=:userinfo.getUserId()];
        Group grp = new Group(Name='test group', Type='Queue');
        insert grp;
        
        QueuesObject testQueue = new QueueSObject(QueueID = grp.id, SObjectType = 'Case');
        insert testQueue;       
        
        System.RunAs(usr)
            
        {
            MessagingChannel MC1 = new MessagingChannel();
            //MC1.BusinessHoursId ='Test';
            MC1.DeveloperName='WhatsappChannel90';
            MC1.ConsentType='ImplicitOptIn';
            MC1.IsActive=true;
            MC1.RoutingType='OmniQueue';
            MC1.MasterLabel='WhatsappChannel';
            MC1.InitialResponse='Dear customer, thank you for reaching out to us. We will reply to your message within opening hours.';
            MC1.IsoCountryCode='IN';
            MC1.MessageType='WhatsApp';
            MC1.TargetQueueId=grp.id;
            MC1.MessagingPlatformKey='whatsapp:+919000001237';
            Insert MC1;    
            
            MessagingEndUser objMsgUser1 = new MessagingEndUser();
            //objMsgUser.ContactId = '<ContactId>';
            objMsgUser1.MessagingChannelId = MC1.id;
            objMsgUser1.MessagingConsentStatus = 'ImplicitlyOptedIn';
            objMsgUser1.MessageType = 'WhatsApp';
            objMsgUser1.MessagingPlatformKey = 'whatsapp:+919000001236';
            objMsgUser1.Name = 'TestWhatsapp';
            insert objMsgUser1; 
            
            MessagingSession MS = new MessagingSession();
            MS.StartTime = Datetime.now() - 25 ;
            MS.EndTime = Datetime.now();
            MS.MessagingEndUserId = objMsgUser1.Id;
            MS.MessagingChannelId = MC1.Id;
            MS.Has_Message_Sent__c =false;
            MS.Status='Waiting';
            Insert MS;
            
            Account acc = new account();
            acc.lastname='messaginguser';
            acc.Home_Phone_Ext__pc='23123123';
            insert acc;
            
            case cs = new case();
            cs.status='In Progress';
            cs.AccountId=acc.id;
            //cs.OwnerId=testQueue.id;
            cs.B2C_Messaging_User__c=objMsgUser1.id;
            cs.Origin='WhatsApp';
            cs.Business_Type__c='PH';
            insert cs;
            
            List<B2C_bot2messagingsession.ChatBotInput> cbiList = new  List<B2C_bot2messagingsession.ChatBotInput>();
            B2C_bot2messagingsession.ChatBotInput cbi = new  B2C_bot2messagingsession.ChatBotInput();
            cbi.messagingsessionId = MS.Id;
            cbi.endUserId = objMsgUser1.id;
            cbi.isSafety = false;
            cbi.Old_CaseNumber = '';
            cbi.isOld_Case = false;
            cbiList.add(cbi);
            System.debug('CBI_LIST' + cbilist[0]);
            Test.startTest();
            B2C_bot2messagingsession.checkMS(cbiList);
            Test.stopTest();   
        }
    }
    
    @isTest (SeeAllData=true)
    static void SendTestMethod2()  {
        
        User usr = [Select id from User where id=:userinfo.getUserId()];
        Group grp = new Group(Name='test group', Type='Queue');
        insert grp;
        
        QueuesObject testQueue = new QueueSObject(QueueID = grp.id, SObjectType = 'Case');
        insert testQueue; 
        
        MessagingChannel MC1 = new MessagingChannel();
        //MC1.BusinessHoursId ='Test';
        MC1.DeveloperName='WhatsappChannel91';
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
        System.RunAs(usr)
            
        {  
            MessagingEndUser objMsgUser = new MessagingEndUser();
            //objMsgUser.ContactId = '<ContactId>';
            objMsgUser.MessagingChannelId = MC1.id;
            objMsgUser.MessagingConsentStatus = 'ImplicitlyOptedIn';
            objMsgUser.MessageType = 'WhatsApp';//For SMS Channel
            /*The phone number or Facebook page ID associated with this Messaging end user.*/
            objMsgUser.MessagingPlatformKey = 'whatsapp:+919000001236';
            objMsgUser.Name = 'TestWhatsapp';
            insert objMsgUser; 
            
            MessagingSession MS = new MessagingSession();
            MS.StartTime = Datetime.now() - 25 ;
            MS.EndTime = Datetime.now();
            MS.MessagingEndUserId = objMsgUser.Id;
            MS.MessagingChannelId = MC1.Id;
            MS.Has_Message_Sent__c =false;
            MS.Status='Waiting';
            Insert MS;
            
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
            cs.B2C_Messaging_User__c=objMsgUser.id;
            cs.Origin='WhatsApp';
            cs.Business_Type__c='PH';
            insert cs;
            
            List<B2C_bot2messagingsession.ChatBotInput> cbiList = new  List<B2C_bot2messagingsession.ChatBotInput>();
            B2C_bot2messagingsession.ChatBotInput cbi = new  B2C_bot2messagingsession.ChatBotInput();
            cbi.messagingsessionId = MS.Id;
            cbi.endUserId = objMsgUser.id;
            cbi.isSafety = false;
            cbi.Old_CaseNumber = '';
            cbi.isOld_Case = false;
            cbiList.add(cbi);
            System.debug('CBI_LIST' + cbilist[0]);
            Test.startTest();
            B2C_bot2messagingsession.checkMS(cbiList);
            B2C_DisplayListofRecords.getRecord(MS.id);
            Test.stopTest();            
        }
    }    
    
    @isTest (SeeAllData=true)
    static void SendTestMethod3()  {        
        
        User usr = [Select id from User where name='Platform Integration User'];
        Group grp = new Group(Name='test group', Type='Queue');
        insert grp;
        
        QueuesObject testQueue = new QueueSObject(QueueID = grp.id, SObjectType = 'Case');
        insert testQueue; 
        
        MessagingChannel MC1 = new MessagingChannel();
        //MC1.BusinessHoursId ='Test';
        MC1.DeveloperName='WhatsappChannel92';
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
        
        System.RunAs(usr)
            
        {            
            MessagingEndUser objMsgUser = new MessagingEndUser();
            //objMsgUser.ContactId = '<ContactId>';
            objMsgUser.MessagingChannelId = MC1.id;
            objMsgUser.MessagingConsentStatus = 'ImplicitlyOptedIn';
            objMsgUser.MessageType = 'WhatsApp';//For SMS Channel
            
            objMsgUser.MessagingPlatformKey = 'whatsapp:+919000001236';
            objMsgUser.Name = 'TestWhatsapp';
            insert objMsgUser; 
            
            MessagingSession MS = new MessagingSession();
            MS.StartTime = Datetime.now() - 25 ;
            MS.EndTime = Datetime.now();
            MS.MessagingEndUserId = objMsgUser.Id;
            MS.MessagingChannelId = MC1.Id;
            MS.Has_Message_Sent__c =false;
            MS.Status='Waiting';
            Insert MS;
            
            
            String recordTypeId = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('Business Account').getRecordTypeId();
            Account acc= new Account();
            acc.RecordTypeId=recordTypeId;
            acc.Name='Test FName';
            //acc.LastName='Test LName';
            insert acc;
            
            Product2 pd = new product2();
            pd.name='testproduct1243';
            pd.zqu__SKU__c='1212';
            pd.zqu__SKU2__c='32123';
            insert pd;            
            
            case cs = new case();
            cs.status='Closed';
            cs.Case_Domain__c='CARE';
            cs.Case_Reason__c='Others';
            cs.Case_Action_Resolution__c='Referral';
            cs.Case_Type__c='REFERAL';
            cs.Product__c=pd.id;
            cs.AccountId=acc.id;
            cs.B2C_Messaging_User__c=objMsgUser.id;
            cs.Origin='WhatsApp';
            cs.Business_Type__c='PH';
            insert cs;
            
            /*case cs1 = new case();
            cs1.status='New';
            cs1.B2C_Messaging_User__c=objMsgUser.id;
            cs1.Origin='WhatsApp';
            cs1.Business_Type__c='PH';
            insert cs1;
            
            cs1.OwnerId=grp.id;
            update cs1;
            MS.CaseId=cs1.id;
            update MS;*/
            
            List<B2C_bot2messagingsession.ChatBotInput> cbiList = new  List<B2C_bot2messagingsession.ChatBotInput>();
            B2C_bot2messagingsession.ChatBotInput cbi = new  B2C_bot2messagingsession.ChatBotInput();
            cbi.messagingsessionId = MS.Id;
            cbi.endUserId = objMsgUser.id;
            cbi.isSafety = false;
            cbi.Old_CaseNumber = '';
            cbi.isOld_Case = false;
            cbiList.add(cbi);
            System.debug('CBI_LIST' + cbilist[0]);
            Test.startTest();
            B2C_bot2messagingsession.checkMS(cbiList);
            B2C_DisplayListofRecords.getRecord(MS.id);
            Test.stopTest();            
        } 
    }
}