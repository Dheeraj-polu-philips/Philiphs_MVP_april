/**
@Class Name:       B2C_AI_Consumer_Request_Test 
@Description :     This class used for UC1 AI translation.
@Author:           Chaithanya, Shrivatsa
@Last Modified:    1/Sep/2025   
**/
@isTest
public class B2C_AI_Consumer_Request_Test {

    // Static variables for test references
    public static Id testCaseId;
    public static Id testMessagingSessionId;
    public static Id testUserId;
    public static final String TEST_OPERATION = 'Request Customer Summary';
    public static final String TEST_TRANSCRIPT = '[{"a":"User","c":"Hallo. Ik wil graag meer informatie over een trimmer die ik ongeveer 6 maanden geleden heb gekocht."},' +
        '{"a":"User","c":"Zeker. Product-ID is 132TRPP"},' +
        '{"a":"User","c":"Dat zou geweldig zijn, bedankt."}]';
    
    public static String msDeveloperName = 'Channel';
    public static Boolean msIsActive = true;
    public static String msRoutingType = 'OmniQueue';
    public static String msMasterLabel='TEST';
    public static String msMessageType='Whatsapp';
    public static String msMessagingPlatformKey='TEST';
    public static String msStatus= 'Waiting';
    public static String meName='Test';
    public static String meMessageType='Whatsapp';
    public static String meMessagingPlatformKey='TEST';
    public static String grpDeveloperName = 'Care_Germany_General';

    // --- HTTP Callout Mocks ---
    public class MockHttpResponseSuccess implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            string body = '{"customerLocale":"nl-NL","summary":"Test summary",';
            body = body+ '"summarizationTokenConsumption":{"inputTokenCount":1147,"outputTokenCount":142,"totalTokenConsumption":1289},"summarizationIssues":[]}';
            res.setBody(body);
            return res;
        }
    }

    public class MockHttpResponseTimeout implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            throw new System.CalloutException('Read timed out');
        }
    }

    // --- Test Methods ---

    @isTest
    static void testProcessConsumerRequest_Success() {
         User u = [Select id from User where Id = :UserInfo.getUserId()];
    System.runAs(u) {
        // 1. Get an existing Group
        Group grp = [SELECT Id FROM Group WHERE DeveloperName =: grpDeveloperName LIMIT 1];

        // 2. Create MessagingChannel
        MessagingChannel messagingChannel = new MessagingChannel(
            DeveloperName = msDeveloperName,
            IsActive = true,
            RoutingType = msRoutingType,
            MasterLabel = msDeveloperName,
            MessageType = meMessageType,
            MessagingPlatformKey = msMessagingPlatformKey,
            TargetQueueId = grp.Id
        );
        insert messagingChannel;

        // 3. Create MessagingEndUser
        MessagingEndUser messagingEndUser = new MessagingEndUser(
            Name = msDeveloperName,
            MessagingChannelId = messagingChannel.Id,
            MessageType = meMessageType,
            MessagingPlatformKey = msMessagingPlatformKey
        );
        insert messagingEndUser;

        // 4. Create Case
        Case testCase = new Case(
            Subject = 'Test Case',
            Status = 'New',
            Origin = 'Web'
        );
        insert testCase;

        // 5. Create MessagingSession
        MessagingSession session = new MessagingSession(
            CaseId = testCase.Id,
            Status = 'Waiting',
            //EndUserLanguage = 'nl_NL',
            B2C_AI_Original_Transcript__c = TEST_TRANSCRIPT,
            OwnerId = u.Id,
            MessagingChannelId = messagingChannel.Id,
            MessagingEndUserId = messagingEndUser.Id
        );
        insert session;

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());

        Test.startTest();
        String jsonResponse = B2C_AI_Consumer_Request.processConsumerRequest(session.ID, TEST_OPERATION);
        Test.stopTest();

        System.debug('Test Response: ' + jsonResponse);

        System.assertNotEquals(null, jsonResponse, 'Response should not be null');
        System.assert(jsonResponse.contains('Test summary'), 'Response should contain the summary');
    }
    }       
   
    @isTest
    static void testBuildConsumerRequestFromMessagingSession_Success() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            Case caseRecord=new Case();
            caseRecord.B2C_Case_Summary__c=meName;
            caseRecord.Case_Domain__c='Product Support';
            caseRecord.B2C_Summary_Date__c=DateTime.now().addDays(-1);
            insert caseRecord;
            Group grp = [Select id from Group where DeveloperName =: grpDeveloperName limit 1];
            MessagingChannel mc1 = new MessagingChannel();
            mc1.DeveloperName= msDeveloperName;
            mc1.IsActive= msIsActive;
            mc1.RoutingType= msRoutingType;
            mc1.MasterLabel= msMasterLabel;
            mc1.MessageType= msMessageType;
            mc1.MessagingPlatformKey= msMessagingPlatformKey;
            mc1.TargetQueueId=grp.Id;
            Insert mc1;  
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = meName;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = meMessageType;
            messagingEndUser.MessagingPlatformKey = meMessagingPlatformKey;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status= msStatus;
            messagingSession.B2C_AI_Translated_Script__c=meName;
            messagingSession.CaseId=caseRecord.Id;
            insert messagingSession;
           
              Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());
              Test.startTest();
              B2C_AI_Consumer_Request_Callout.ConsumerSummaryRequest request = 
              B2C_AI_Consumer_Request.buildConsumerRequestFromMessagingSession(messagingSession.Id, String.valueOf(Datetime.now().getTime() / 1000));
              Test.stopTest();
            
        }
       
    }
    
    @isTest
    static void testBuildConsumerRequestFromMessagingSession_InvalidSessionId() {
        // Arrange
        String invalidSessionId = '00B000000000000';
        
        // Act & Assert
        Test.startTest();
        try {
            B2C_AI_Consumer_Request.buildConsumerRequestFromMessagingSession(invalidSessionId, String.valueOf(Datetime.now().getTime() / 1000));
            System.assert(false, 'Expected exception for invalid session ID');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('MessagingSession not found') || e.getMessage().contains('Database query failed') || e.getMessage().contains('Script-thrown exception'),
                'Exception message should indicate session not found. Found: ' + e.getMessage());
        }
        Test.stopTest();
    }
    
    @isTest
    static void testGetCustomerLocaleFromMetadata_Success() {
        // Act
        Test.startTest();
        String customerLocale = B2C_AI_Consumer_Request.getCustomerLocaleFromMetadata('en_US');
        Test.stopTest();
        
        // Assert
        System.assertNotEquals(null, customerLocale, 'Customer locale should not be null');
    }
    
    @isTest
    static void testGetCustomerLocaleFromMetadata_NonExistentLanguage() {
        // Act
        Test.startTest();
        String customerLocale = B2C_AI_Consumer_Request.getCustomerLocaleFromMetadata('non-existent-language');
        Test.stopTest();
        
        // Assert
        System.assertNotEquals(null, customerLocale, 'Customer locale should not be null even with fallback');
    }
    
    @isTest
    static void testGetCustomerLocaleFromMetadata_NullLanguage() {
        // Act
        Test.startTest();
        String customerLocale = B2C_AI_Consumer_Request.getCustomerLocaleFromMetadata(null);
        Test.stopTest();
        
        // Assert
        System.assertNotEquals(null, customerLocale, 'Customer locale should not be null even with null input');
    }
    
    @isTest
    static void testMapSpeakerToCode_AllVariants() {
        // Act
        Test.startTest();
        // Test Agent variants
        System.assertEquals('A', B2C_AI_Consumer_Request.mapSpeakerToCode('Agent'), 'Should map "Agent" to "A"');
        System.assertEquals('A', B2C_AI_Consumer_Request.mapSpeakerToCode('a'), 'Should map "a" to "A"');
        System.assertEquals('A', B2C_AI_Consumer_Request.mapSpeakerToCode('AGENT'), 'Should map "AGENT" to "A"');
        
        // Test User variants
        System.assertEquals('U', B2C_AI_Consumer_Request.mapSpeakerToCode('User'), 'Should map "User" to "U"');
        System.assertEquals('U', B2C_AI_Consumer_Request.mapSpeakerToCode('Customer'), 'Should map "Customer" to "U"');
        System.assertEquals('U', B2C_AI_Consumer_Request.mapSpeakerToCode('u'), 'Should map "u" to "U"');
        
        // Test Bot variants
        System.assertEquals('B', B2C_AI_Consumer_Request.mapSpeakerToCode('Bot'), 'Should map "Bot" to "B"');
        System.assertEquals('B', B2C_AI_Consumer_Request.mapSpeakerToCode('System'), 'Should map "System" to "B"');
        System.assertEquals('B', B2C_AI_Consumer_Request.mapSpeakerToCode('b'), 'Should map "b" to "B"');
        
        // Test Unknown variants
        System.assertEquals('U', B2C_AI_Consumer_Request.mapSpeakerToCode('Unknown'), 'Should map unknown speaker to "U"');
        System.assertEquals('U', B2C_AI_Consumer_Request.mapSpeakerToCode(''), 'Should map empty string to "U"');
        System.assertEquals('U', B2C_AI_Consumer_Request.mapSpeakerToCode(null), 'Should map null to "U"');
        Test.stopTest();
    }
    
    @isTest
    static void testParseConversationData_Data() {
        // Arrange
        String conversationData = '["A", "Hello"], ["U", "Hi there"]';
       
        // Act
        User u = [Select id from User where Id = :UserInfo.getUserId()];
        system.runAs(u){
        Test.startTest();
        List<List<String>> dialogue = B2C_AI_Consumer_Request.parseConversationData(conversationData);
        Test.stopTest();
        
        // Assert
        System.assertEquals(0, dialogue.size(), 'Should return empty dialogue for empty data');
    }
    }
    
    @isTest
    static void testParseConversationData_NullData() {
        // Arrange
        String conversationData = null;
        
        // Act
         User u = [Select id from User where Id = :UserInfo.getUserId()];
        system.runAs(u){
        Test.startTest();
        List<List<String>> dialogue = B2C_AI_Consumer_Request.parseConversationData(conversationData);
        Test.stopTest();
        
        
        // Assert
        System.assertEquals(0, dialogue.size(), 'Should return empty dialogue for null data');
        }
    }
    
    @isTest
    static void testParseConversationData_InvalidJSON() {
        // Arrange
        String conversationData = 'Invalid JSON';
        
        // Act & Assert
        Test.startTest();
        try {
            B2C_AI_Consumer_Request.parseConversationData(conversationData);
            System.assert(false, 'Expected exception for invalid JSON');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('Invalid conversation data format') 
                          || e.getMessage().contains('Failed to parse conversation data') 
                          || e.getMessage().contains('Script-thrown exception'),
                'Exception message should indicate invalid format. Found: ' + e.getMessage());
        }
        Test.stopTest();
    }
    
    @isTest
    static void testParseConversationData_ValidData() {
        // Arrange
        String conversationData = '[{"a":"Agent","c":"Hello, how can I help you?"},{"a":"User","c":"I need help with my order"}]';
        
        // Act
        Test.startTest();
        List<List<String>> dialogue = B2C_AI_Consumer_Request.parseConversationData(conversationData);
        Test.stopTest();
        
        // Assert
        System.assertEquals(2, dialogue.size(), 'Should return 2 dialogue entries');
        System.assertEquals('A', dialogue[0][0], 'First speaker should be Agent');
        System.assertEquals('U', dialogue[1][0], 'Second speaker should be User');
    }

    @isTest
    static void testParseConversationData_MixedSpeakers() {
        // Arrange
        String conversationData = '[{"a":"Bot","c":"Welcome"},{"a":"Customer","c":"Hi"},{"a":"System","c":"Processing"}]';
        
        // Act
        Test.startTest();
        List<List<String>> dialogue = B2C_AI_Consumer_Request.parseConversationData(conversationData);
        Test.stopTest();
        
        // Assert
        System.assertEquals(3, dialogue.size(), 'Should return 3 dialogue entries');
        System.assertEquals('B', dialogue[0][0], 'First speaker should be Bot');
        System.assertEquals('U', dialogue[1][0], 'Second speaker should be Customer (mapped to U)');
        System.assertEquals('B', dialogue[2][0], 'Third speaker should be System (mapped to B)');
    }

    @isTest
    static void testGetCustomerLocaleFromMetadata_VariousLanguages() {
        // Act
        Test.startTest();
        // Test various language codes
        String locale1 = B2C_AI_Consumer_Request.getCustomerLocaleFromMetadata('en_US');
        String locale2 = B2C_AI_Consumer_Request.getCustomerLocaleFromMetadata('nl_NL');
        String locale3 = B2C_AI_Consumer_Request.getCustomerLocaleFromMetadata('de_DE');
        String locale4 = B2C_AI_Consumer_Request.getCustomerLocaleFromMetadata('fr_FR');
        String locale5 = B2C_AI_Consumer_Request.getCustomerLocaleFromMetadata('es_ES');
        Test.stopTest();
        
        // Assert
        System.assertNotEquals(null, locale1, 'English locale should not be null');
        System.assertNotEquals(null, locale2, 'Dutch locale should not be null');
        System.assertNotEquals(null, locale3, 'German locale should not be null');
        System.assertNotEquals(null, locale4, 'French locale should not be null');
        System.assertNotEquals(null, locale5, 'Spanish locale should not be null');
    }
    
    @isTest
    static void testParseConversationData() {
        // Directly test parseConversationData
        Test.startTest();
        List<List<String>> dialogue = B2C_AI_Consumer_Request.parseConversationData(TEST_TRANSCRIPT);
        System.assertEquals(3, dialogue.size(), 'Dialogue should have 3 entries');
        System.assertEquals('U', dialogue[0][0], 'First speaker should be User');
        System.assertEquals('U', dialogue[1][0], 'Second speaker should be User');
        System.assertEquals('U', dialogue[2][0], 'Third speaker should be User');
        Test.stopTest();
    }
}