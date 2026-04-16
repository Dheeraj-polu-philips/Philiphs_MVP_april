/**
@Class Name:       B2C_AI_Chatbot_Dailogue_Test 
@Description :     Test class for B2C_AI_Chatbot_Dailogue and B2C_AI_Chatbot_Service.
@Author:           Shrivatsa S
@Last Modified:    19/Nov/2025   
**/
@IsTest
private class B2C_AI_Chatbot_Dailogue_Test {
    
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
    public static String msTranscript = '[{"id":1,"a":"User","t":"6/18/2025, 12:09:05 PM","c":"hey"},{"id":2,"a":"agent","t":"6/18/2025, 12:09:13 PM","c":"Test","s":"agent"},{"id":3,"a":"bot","t":"6/18/2025, 12:09:13 PM","c":"Test","s":"bot"},{"id":4,"a":"system","t":"6/18/2025, 12:09:13 PM","c":"Test","s":"system"}]';
    public static String msTranscriptAll ='[["U","English",1773310658220],["B","Thank you!.",1773310662667]]';
    // Success mock (HTTP 200)
    private class SuccessMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            // Return provided success JSON
            res.setBody(
                '{"translatedChat":{"translations":[' +
                '{"role":"agent","originalChatMessage":"Hello s, Welcome to Philips Chatbot.","translatedChatMessage":"Hello s, Welcome to Philips Chatbot.","timestamp":""},' +
                '{"role":"agent","originalChatMessage":"Thank you for contacting us. We\'ll add you to our waiting list. Our response may take some time.","timestamp":""},' +
                '{"role":"user","originalChatMessage":"contacting","translatedChatMessage":"contacting","timestamp":""}' +
                '],"sourceLocale":"en-US","targetLocale":"en-US","inputTokens":0,"outputTokens":0,"issues":[],' +
                '"maskingInputTokens":0,"safetyInputTokens":0,"mappedProducts":[],"safetyWords":[],"safetyWordsDetected":false,"productsDetected":false},' +
                '"sourceLocale":"en-US","targetLocale":"en-US"}'
            );
            return res;
        }
    }

    // Non-200 mock
    private class ErrorStatusMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('Internal Error');
            return res;
        }
    }

    // Exception mock
    private class ExceptionMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Simulate unexpected failure
            throw new CalloutException('Simulated callout exception');
        }
    }

    // Helper: sample request JSON
    private static String sampleRequest() {
        return '{"sourceLocale":"en-US","targetLocale":"en-US","agentTimeZone":"America/Los_Angeles","chatMessages":[["A","Hello s, Welcome to Philips Chatbot.",1763467373646],["A","Thank you for contacting us. We\'ll add you to our waiting list. Our response may take some time, depending on our workload. We appreciate your patience and will get back to you as soon as possible.",1763467375049],["U","contacting",1763467381829]],"numberOfMessages":3,"streaming":false}';
    }

    @IsTest
    static void testSuccess() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.setMock(HttpCalloutMock.class, new SuccessMock());
        Test.startTest();
        String resp = B2C_AI_Chatbot_Dailogue.translateChatMessages('500000000000001', sampleRequest());
        Test.stopTest();
        System.assert(resp.contains('"translatedChat"'), 'Expected translatedChat key in response');
        // UUID generation path
        String uuidVal = B2C_AI_Chatbot_Service.generateUUID();
        System.assertEquals(36, uuidVal.length(), 'UUID format length mismatch');
    }
    }

    @IsTest
    static void testNon200Status() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.setMock(HttpCalloutMock.class, new ErrorStatusMock());
        Test.startTest();
        String resp = B2C_AI_Chatbot_Dailogue.translateChatMessages('500000000000002', sampleRequest());
        Test.stopTest();
        System.assertEquals('Callout failed:', resp, 'Should return failure string for non-200');
        // Error log inserted
        //List<Error_Log__c> logs = [SELECT Id, External_System__c FROM Error_Log__c LIMIT 1];
        //System.assert(logs.size() > 0, 'Expected at least one error log record');
    }
    }

    @IsTest
    static void testExceptionPath() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.setMock(HttpCalloutMock.class, new ExceptionMock());
        Test.startTest();
        String resp = B2C_AI_Chatbot_Dailogue.translateChatMessages('500000000000003', sampleRequest());
        Test.stopTest();
        System.assertEquals('Callout failed:', resp, 'Exception path should return failure string');
    }
    }
    
     public static testMethod void createChatBotTest(){
        Group grp = [Select id from Group where DeveloperName =: grpDeveloperName limit 1];
        MessagingChannel mc1 = new MessagingChannel();
        mc1.DeveloperName=msDeveloperName;
        mc1.IsActive=msIsActive;
        mc1.RoutingType=msRoutingType;
        mc1.MasterLabel=msMasterLabel;
        mc1.MessageType=msMessageType;
        mc1.MessagingPlatformKey=msMasterLabel;
        mc1.TargetQueueId=grp.Id;
        Insert mc1; 
       
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {   MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = meName;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = meMessageType;
            messagingEndUser.MessagingPlatformKey = meMessagingPlatformKey;
         	messagingEndUser.B2C_Translated_Chat_Transcript__c = msTranscript;
            insert messagingEndUser;
           
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.B2C_Agent_Translated_Messages__c=meName;
            messagingSession.Status=msStatus;
            insert messagingSession;
         
         
          
         	test.StartTest();
         	B2C_AI_Chatbot_Dailogue.translateAllChatMessages(messagingSession.Id);
         test.StopTest();    
        }
    }
    
    public static testMethod void createsync_Test(){
        Group grp = [Select id from Group where DeveloperName =: grpDeveloperName limit 1];
        MessagingChannel mc1 = new MessagingChannel();
        mc1.DeveloperName=msDeveloperName;
        mc1.IsActive=msIsActive;
        mc1.RoutingType=msRoutingType;
        mc1.MasterLabel=msMasterLabel;
        mc1.MessageType=msMessageType;
        mc1.MessagingPlatformKey=msMasterLabel;
        mc1.TargetQueueId=grp.Id;
        Insert mc1; 
       
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {   MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = meName;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = meMessageType;
            messagingEndUser.MessagingPlatformKey = meMessagingPlatformKey;
         	messagingEndUser.B2C_Translated_Chat_Transcript__c = msTranscript;
            insert messagingEndUser;
           
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.B2C_Agent_Translated_Messages__c=meName;
            messagingSession.OwnerId=usr.Id;
            messagingSession.Status=msStatus;
            messagingSession.B2C_AI_All_Original_Transcript__c=msTranscriptAll;
            insert messagingSession;
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse200());
         	test.StartTest();
             String outJson = B2C_AI_Chatbot_Dailogue.syncConversationMessages(messagingSession.Id);
            test.StopTest();    
            System.assertNotEquals(null, outJson);

        }
    }
      // Mock for 200 response
    class MockHttpResponse200 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"message":"Success"}');
            return res;
        }
    }
 
    // Mock for 500 response
    class MockHttpResponse500 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('{"error":"Internal Server Error"}');
            return res;
        }
    }
}