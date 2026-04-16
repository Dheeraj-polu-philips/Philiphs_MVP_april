@isTest
public class B2C_MessagingDashboardTest {
    
    @isTest
    public static void getMesDashboardRecTest(){
        test.startTest();
            System.runAs(new User(Id = UserInfo.getUserId())) {
                B2C_MessagingDashboard.getMesDashboardRec('GB');
                B2C_MessagingDashboard.getMesDashboardRec(NULL);
            }
        test.stopTest();
    }
	
    @isTest
    public static void testGetChannelData() {
        // Setup test data
        String channelType = 'EmbeddedMessaging';
        String channelName = 'Philips Chat Messaging Channel LT';
        String countryCode = 'GB';

        // Create test Group and GroupMember records
        Group careGroup = new Group(Name = 'CareQueue', Type = 'Queue');
        insert careGroup;

        Group onlineShopGroup = new Group(Name = 'OnlineShopQueue', Type = 'Queue');
        insert onlineShopGroup;
        
        Group onlineShopPubGroup = new Group(Name = 'OnlineShopQueuePub', Type = 'Regular');
        insert onlineShopPubGroup;
		
        // Create a unique username
        String uniqueUsername = 'testuser' + DateTime.now().getTime() + '@example.com';
        
        // Create a test user
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Username = uniqueUsername,
            Email = 'testuser@example.com',
            Alias = 'tuser',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = p.Id,
            LanguageLocaleKey = 'en_US'
        );
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert testUser;
        }
        
        GroupMember careGroupMember = new GroupMember(GroupId = careGroup.Id, UserOrGroupId = testUser.Id);

        GroupMember onlineShopGroupMember = new GroupMember(GroupId = onlineShopGroup.Id, UserOrGroupId = testUser.Id);
        
        GroupMember onlineShopPbMember = new GroupMember(GroupId = onlineShopPubGroup.Id, UserOrGroupId = testUser.Id);
        

        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert careGroupMember;
            insert onlineShopGroupMember;
            insert onlineShopPbMember;
        }

        // Create test MessagingSession records
        Case careCase = new Case(Case_Domain__c = 'CARE');
        insert careCase;

        Case onlineShopCase = new Case(Case_Domain__c = 'ONLINE SHOP');
        insert onlineShopCase;
        
        MessagingChannel mc1 = new MessagingChannel();
        MessagingEndUser objMsgUser1 = new MessagingEndUser();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            mc1.DeveloperName='WhatsappChannel90';
            mc1.ConsentType='ImplicitOptIn';
            mc1.IsActive=true;
            mc1.RoutingType='OmniQueue';
            mc1.MasterLabel='WhatsappChannel';
            mc1.InitialResponse='Dear customer, thank you for reaching out to us. We will reply to your message within opening hours.';
            mc1.IsoCountryCode='IN';
            mc1.MessageType='WhatsApp';
            mc1.TargetQueueId=careGroup.id;
            mc1.MessagingPlatformKey='whatsapp:+919000001237';
            Insert mc1; 
        
        
            objMsgUser1.MessagingChannelId = mc1.id;
            objMsgUser1.MessagingConsentStatus = 'ImplicitlyOptedIn';
            objMsgUser1.MessageType = 'WhatsApp';
            objMsgUser1.MessagingPlatformKey = 'whatsapp:+919000001236';
            objMsgUser1.Name = 'TestWhatsapp';
            insert objMsgUser1; 
        }
        
        MessagingSession onlineShopSession = new MessagingSession(
            CaseId = onlineShopCase.Id,
            Status = 'Ended',
            StartTime = Datetime.now() - 25,
            EndTime = Datetime.now(),
            MessagingChannelId = mc1.Id,
            MessagingEndUserId = objMsgUser1.id
        );
        
        insert onlineShopSession;

        // Call the method and verify results
        Test.startTest();
       		B2C_MessagingDashboard.getMessagingSessionData(channelType, channelName, countryCode);
            B2C_MessagingDashboard.getMessagingSessionData('WhatsApp', 'WhatsappChannel90', 'GB');
        Test.stopTest();

    }
}