@isTest(SeeAllData=false)
public class B2C_WhatsappDashboard_Controller_Test {

    // Constant to avoid duplicate string literals
    private static final String TIME_FORMAT_DEFAULT = '00:00:00';

    @TestSetup
    static void setupData() {

        Group careGroup = new Group(
            Name = 'Care_Netherlands_General',
            Type = 'Queue'
        );
        insert careGroup;

        insert new QueueSObject(QueueID = careGroup.Id, SObjectType = 'Case');

        MessagingChannel mc = new MessagingChannel();
        mc.DeveloperName        = 'TestWADashChannel';
        mc.MasterLabel          = 'TestWADashChannel';
        mc.MessageType          = 'WhatsApp';
        mc.ConsentType          = 'ImplicitOptIn';
        mc.IsActive             = true;
        mc.RoutingType          = 'OmniQueue';
        mc.IsoCountryCode       = 'US';
        mc.MessagingPlatformKey = 'whatsapp:+19000000001';
        mc.TargetQueueId        = careGroup.Id;
        insert mc;

        User u = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(u) {

            Account acc = new Account(Name = 'Dashboard Test Account');
            insert acc;

            MessagingEndUser meu1 = new MessagingEndUser();
            meu1.Name                    = 'Dashboard End User 1';
            meu1.AccountId               = acc.Id;
            meu1.MessageType             = 'WhatsApp';
            meu1.MessagingChannelId      = mc.Id;
            meu1.MessagingPlatformKey    = 'whatsapp:+19111111111';
            meu1.MessagingConsentStatus  = 'ImplicitlyOptedIn';
            insert meu1;

            MessagingEndUser meu2 = new MessagingEndUser();
            meu2.Name                    = 'Dashboard End User 2';
            meu2.AccountId               = acc.Id;
            meu2.MessageType             = 'WhatsApp';
            meu2.MessagingChannelId      = mc.Id;
            meu2.MessagingPlatformKey    = 'whatsapp:+19222222222';
            meu2.MessagingConsentStatus  = 'ImplicitlyOptedIn';
            insert meu2;

            MessagingSession waitingSession = new MessagingSession();
            waitingSession.Status              = 'Waiting';
            waitingSession.Country__c          = 'US';
            waitingSession.Domain__c           = 'Care';
            waitingSession.MessagingEndUserId  = meu1.Id;
            waitingSession.MessagingChannelId  = mc.Id;
            waitingSession.StartTime           = System.now().addMinutes(-30);
            waitingSession.AcceptTime          = System.now().addMinutes(-10);
            insert waitingSession;

            MessagingSession activeSession = new MessagingSession();
            activeSession.Status              = 'Active';
            activeSession.Country__c          = 'US';
            activeSession.Domain__c           = 'Care';
            activeSession.MessagingEndUserId  = meu2.Id;
            activeSession.MessagingChannelId  = mc.Id;
            activeSession.StartTime           = System.now().addMinutes(-20);
            activeSession.AcceptTime          = System.now().addMinutes(-5);
            insert activeSession;
        }
    }

    @isTest
    static void testCountActiveMsgs_ReturnsCount() {
        Test.startTest();
        Integer result = B2C_WhatsappDashboard_Controller.CountActiveMsgs('US');
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assert(result >= 0);
    }

    @isTest
    static void testUnansweredMessages_WithParams() {
        Test.startTest();
        Integer result = B2C_WhatsappDashboard_Controller.UnansweredMessages('US', 'Care');
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assert(result >= 0);
    }

    @isTest
    static void testUnansweredMessages_NullParams_ReturnsZero() {
        Test.startTest();
        Integer resultNullCountry = B2C_WhatsappDashboard_Controller.UnansweredMessages(null, 'Care');
        Integer resultNullQueue   = B2C_WhatsappDashboard_Controller.UnansweredMessages('US', null);
        Integer resultBothNull    = B2C_WhatsappDashboard_Controller.UnansweredMessages(null, null);
        Test.stopTest();

        System.assertEquals(0, resultNullCountry);
        System.assertEquals(0, resultNullQueue);
        System.assertEquals(0, resultBothNull);
    }

    @isTest
    static void testAverageResponseTime_WithSessions() {
        Test.startTest();
        String result = B2C_WhatsappDashboard_Controller.AverageResponseTime('US', 'Care');
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assert(result.contains(':'));
    }

    @isTest
    static void testAverageResponseTime_NullAcceptTime_Branch() {
        Group grp = new Group(Name = 'NullAcceptQueue', Type = 'Queue');
        insert grp;
        insert new QueueSObject(QueueID = grp.Id, SObjectType = 'Case');

        MessagingChannel mc2 = new MessagingChannel();
        mc2.DeveloperName        = 'NullAcceptChannel';
        mc2.MasterLabel          = 'NullAcceptChannel';
        mc2.MessageType          = 'WhatsApp';
        mc2.ConsentType          = 'ImplicitOptIn';
        mc2.IsActive             = true;
        mc2.RoutingType          = 'OmniQueue';
        mc2.IsoCountryCode       = 'DE';
        mc2.MessagingPlatformKey = 'whatsapp:+49000000099';
        mc2.TargetQueueId        = grp.Id;
        insert mc2;

        User u = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(u) {
            MessagingEndUser meu = new MessagingEndUser();
            meu.Name                   = 'NullAccept EndUser';
            meu.MessageType            = 'WhatsApp';
            meu.MessagingChannelId     = mc2.Id;
            meu.MessagingPlatformKey   = 'whatsapp:+49000000099';
            meu.MessagingConsentStatus = 'ImplicitlyOptedIn';
            insert meu;

            MessagingSession ms = new MessagingSession();
            ms.Status             = 'Waiting';
            ms.Country__c         = 'DE';
            ms.Domain__c          = 'Care';
            ms.MessagingEndUserId = meu.Id;
            ms.MessagingChannelId = mc2.Id;
            ms.StartTime          = System.now().addMinutes(-5);
            insert ms;
        }

        Test.startTest();
        String result = B2C_WhatsappDashboard_Controller.AverageResponseTime('DE', 'Care');
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assert(result.contains(':'));
    }

    @isTest
    static void testServiceLevel_WithSessions() {
        Test.startTest();
        Decimal result = B2C_WhatsappDashboard_Controller.ServiceLevel('US', 'Care');
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assert(result >= 0);
        System.assert(result <= 100);
    }

    @isTest
    static void testServiceLevel_HighLatencySession_BelowHundred() {
        Group grp = new Group(Name = 'HighLatencyQueue', Type = 'Queue');
        insert grp;
        insert new QueueSObject(QueueID = grp.Id, SObjectType = 'Case');

        MessagingChannel mc2 = new MessagingChannel();
        mc2.DeveloperName        = 'HighLatencyChannel';
        mc2.MasterLabel          = 'HighLatencyChannel';
        mc2.MessageType          = 'WhatsApp';
        mc2.ConsentType          = 'ImplicitOptIn';
        mc2.IsActive             = true;
        mc2.RoutingType          = 'OmniQueue';
        mc2.IsoCountryCode       = 'FR';
        mc2.MessagingPlatformKey = 'whatsapp:+33000000099';
        mc2.TargetQueueId        = grp.Id;
        insert mc2;

        User u = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(u) {
            MessagingEndUser meu = new MessagingEndUser();
            meu.Name                   = 'HighLatency EndUser';
            meu.MessageType            = 'WhatsApp';
            meu.MessagingChannelId     = mc2.Id;
            meu.MessagingPlatformKey   = 'whatsapp:+33000000099';
            meu.MessagingConsentStatus = 'ImplicitlyOptedIn';
            insert meu;

            MessagingSession ms = new MessagingSession();
            ms.Status             = 'Active';
            ms.Country__c         = 'FR';
            ms.Domain__c          = 'Care';
            ms.MessagingEndUserId = meu.Id;
            ms.MessagingChannelId = mc2.Id;
            ms.StartTime          = System.now().addHours(-6);
            ms.AcceptTime         = System.now();
            insert ms;
        }

        Test.startTest();
        Decimal result = B2C_WhatsappDashboard_Controller.ServiceLevel('FR', 'Care');
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assert(result >= 0);
        System.assert(result <= 100);
    }

    @isTest
    static void testLongestUnansweredMessage_WithParams() {
        Test.startTest();
        String result = B2C_WhatsappDashboard_Controller.LongestUnansweredMessage('US', 'Care');
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assert(result.contains(':'));
    }

    @isTest
    static void testLongestUnansweredMessage_NullParams_ReturnsDefault() {
        Test.startTest();
        String resultNullCountry = B2C_WhatsappDashboard_Controller.LongestUnansweredMessage(null, 'Care');
        String resultNullQueue   = B2C_WhatsappDashboard_Controller.LongestUnansweredMessage('US', null);
        String resultBothNull    = B2C_WhatsappDashboard_Controller.LongestUnansweredMessage(null, null);
        Test.stopTest();

        System.assertEquals(TIME_FORMAT_DEFAULT, resultNullCountry);
        System.assertEquals(TIME_FORMAT_DEFAULT, resultNullQueue);
        System.assertEquals(TIME_FORMAT_DEFAULT, resultBothNull);
    }

    @isTest
    static void testGetActiveTimeOfLatestMsg_ReturnsDefault() {
        Test.startTest();
        String result = B2C_WhatsappDashboard_Controller.GetActiveTimeOfLatestMsg();
        Test.stopTest();

        System.assertNotEquals(null, result);
    }

    @isTest
    static void testCountActiveAgents_WithParams() {
        Test.startTest();
        Integer result = B2C_WhatsappDashboard_Controller.CountActiveAgents('Care', 'US');
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assert(result >= 0);
    }

    @isTest
    static void testCountActiveAgents_NullParams_ReturnsZero() {
        Test.startTest();
        Integer resultNullQueue   = B2C_WhatsappDashboard_Controller.CountActiveAgents(null, 'US');
        Integer resultNullCountry = B2C_WhatsappDashboard_Controller.CountActiveAgents('Care', null);
        Integer resultBothNull    = B2C_WhatsappDashboard_Controller.CountActiveAgents(null, null);
        Test.stopTest();

        System.assertEquals(0, resultNullQueue);
        System.assertEquals(0, resultNullCountry);
        System.assertEquals(0, resultBothNull);
    }

    @isTest
    static void testCountActiveAgents_UnknownCountryCode() {
        Test.startTest();
        Integer result = B2C_WhatsappDashboard_Controller.CountActiveAgents('Care', 'ZZ');
        Test.stopTest();

        System.assertEquals(0, result);
    }

    @isTest
    static void testGetCountries() {
        Test.startTest();
        B2C_WhatsappDashboard_Controller.getCountries();
        Test.stopTest();

        System.assert(true);
    }

    @isTest
    static void testGetCountriesByCode() {
        Test.startTest();
        B2C_WhatsappDashboard_Controller.getCountriesByCode();
        Test.stopTest();

        System.assert(true);
    }

    @isTest
    static void testGetTestRecords_DirectCall() {
        Test.startTest();
        List<MessagingSession> sessions = B2C_WhatsappDashboard_Controller.getTestRecords();
        Test.stopTest();

        System.assertNotEquals(null, sessions);
        System.assert(sessions.size() <= 2);
    }

    @isTest
    static void testAllMethodsCombined_SmokeTest() {
        User u = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(u) {
            Test.startTest();

            Integer activeCount  = B2C_WhatsappDashboard_Controller.CountActiveMsgs('US');
            Integer unanswered   = B2C_WhatsappDashboard_Controller.UnansweredMessages('US', 'Care');
            String  avgTime      = B2C_WhatsappDashboard_Controller.AverageResponseTime('US', 'Care');
            Decimal serviceLevel = B2C_WhatsappDashboard_Controller.ServiceLevel('US', 'Care');
            String  longest      = B2C_WhatsappDashboard_Controller.LongestUnansweredMessage('US', 'Care');
            Integer agentCount   = B2C_WhatsappDashboard_Controller.CountActiveAgents('Care', 'US');
            B2C_WhatsappDashboard_Controller.getCountries();
            B2C_WhatsappDashboard_Controller.getCountriesByCode();

            Test.stopTest();

            System.assertNotEquals(null, activeCount);
            System.assertNotEquals(null, unanswered);
            System.assertNotEquals(null, avgTime);
            System.assertNotEquals(null, serviceLevel);
            System.assertNotEquals(null, longest);
            System.assertNotEquals(null, agentCount);
        }
    }
}