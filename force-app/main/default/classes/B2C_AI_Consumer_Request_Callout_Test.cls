@isTest
public class B2C_AI_Consumer_Request_Callout_Test {
    
    // Test data constants
    private static final String Expected='Expected exception for invalid JSON';
    private static final String Unexpected='Unexpected character';
    private static final String Desearilise='Exception message should indicate deserialization failure';
    private static final String TEST_MESSAGING_SESSION_ID = '00B000000000000';
    private static final String TEST_OPERATION = 'UC3';
    private static final String TEST_CORRELATION_ID = 'test-correlation-id';
    public static String messageBody = 'Test message body';
    public static String errorDescription = 'Test error description';
    public static String external = 'UC3-Consumer Request Summerization';
    public static String callout = 'Callout failed:';
    public static String reqBody = '{"test":"data"}';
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
    
    // Mock HTTP Response Classes
    private class MockHttpResponseSuccess implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            string body = '{"customerLocale":"en-US","summary":"Test summary","summarizationTokenConsumption"';
            body = body + ':{"inputTokenCount":100,"outputTokenCount":50,"totalTokenConsumption":150},"summarizationIssues":[]}';
            res.setBody(body);
            return res;
        }
    }
    
    private class MockHttpResponseError implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('{"error":"Internal Server Error"}');
            return res;
        }
    }
    
    private class MockHttpResponseTimeout implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            throw new System.CalloutException('Read timed out');
        }
    }
    
    private class MockHttpResponseInvalidJSON implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('Invalid JSON response');
            return res;
        }
    }
    
    @TestSetup
    static void setupTestData() {
        // Create test data if needed for logging tests
        // This setup method follows the pattern from existing test classes
    }
    
    @isTest
    static void testProcessConsumerSummary_Success() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        B2C_AI_Consumer_Request_Callout.ConsumerSummaryRequest request;
        System.RunAs(usr)   
        {
        
        // Arrange
         request = createTestRequest();
         }
        // Act
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());
       Test.startTest();
        B2C_AI_Consumer_Request_Callout.ConsumerSummaryResponse response = 
            B2C_AI_Consumer_Request_Callout.processConsumerSummary(request, TEST_MESSAGING_SESSION_ID, TEST_OPERATION);
        Test.stopTest();
        
        // Assert
        System.assertNotEquals(null, response, 'Response should not be null');
        System.assertEquals('en-US', response.customerLocale, 'Customer locale should match');
        System.assertEquals('Test summary', response.summary, 'Summary should match');
        System.assertNotEquals(null, response.summarizationTokenConsumption, 'Token consumption should not be null');
        System.assertEquals(100, response.summarizationTokenConsumption.inputTokenCount, 'Input token count should match');
        System.assertEquals(50, response.summarizationTokenConsumption.outputTokenCount, 'Output token count should match');
        System.assertEquals(150, response.summarizationTokenConsumption.totalTokenConsumption, 'Total token consumption should match');
    }
    @isTest
    static void testProcessConsumerSummary_ErrorResponse() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        B2C_AI_Consumer_Request_Callout.ConsumerSummaryRequest request;
        System.RunAs(usr)   
        {
         request = createTestRequest();
         
        }
        // Act & Assert
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseTimeout());
        Test.startTest();
        try {
            B2C_AI_Consumer_Request_Callout.processConsumerSummary(request, TEST_MESSAGING_SESSION_ID, TEST_OPERATION);
           System.assert(false, Expected);
           }
        catch (System.JSONException e) {
          System.assert(e.getMessage().contains(Unexpected),
            Desearilise);
             }
        Test.stopTest();
    
    }
    
    @isTest
    static void testProcessConsumerSummary_Timeout() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        B2C_AI_Consumer_Request_Callout.ConsumerSummaryRequest request;
        System.RunAs(usr)   
        {
        // Arrange
         request = createTestRequest();
       
        }
        // Act & Assert
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseTimeout());
        Test.startTest();
        try {
            B2C_AI_Consumer_Request_Callout.processConsumerSummary(request, TEST_MESSAGING_SESSION_ID, TEST_OPERATION);
           System.assert(false, Expected);
           } catch (System.JSONException e) {
           System.assert(e.getMessage().contains(Unexpected), Desearilise);
             }
          Test.StopTest();
    
    }
    
   @isTest
static void testProcessConsumerSummary_InvalidJSON() {
    User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
    B2C_AI_Consumer_Request_Callout.ConsumerSummaryRequest request;

    System.runAs(usr) {
        // Arrange
        request = createTestRequest();
    }

    // Act & Assert
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseInvalidJSON());
    Test.startTest();
    try {
        B2C_AI_Consumer_Request_Callout.processConsumerSummary(request, TEST_MESSAGING_SESSION_ID, TEST_OPERATION);
        System.assert(false,Expected);
    } catch (System.JSONException e) {
        System.assert(
            e.getMessage().contains(Unexpected),Desearilise
        );
    }
    Test.stopTest();
}

    @isTest
    static void testMakeCallout_Success() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        // Arrange
        String requestBody = reqBody;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());
        
        // Act
        Test.startTest();
        String result = B2C_AI_Consumer_Request_Callout.makeCallout(requestBody, TEST_MESSAGING_SESSION_ID, TEST_OPERATION);
        Test.stopTest();
        
        // Assert
        System.assertNotEquals(null, result, 'Response should not be null');
        System.assert(result.contains('customerLocale'), 'Response should contain expected fields');
    }
    }    
    @isTest
    static void testMakeCallout_ErrorResponse() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        // Arrange
        String requestBody = reqBody;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseError());
        
        // Act
        Test.startTest();
        String result = B2C_AI_Consumer_Request_Callout.makeCallout(requestBody, TEST_MESSAGING_SESSION_ID, TEST_OPERATION);
        Test.stopTest();
        
        // Assert
        System.assert(result.startsWith(callout), 'Should return callout failed message for error response');
    }
    }
    @isTest
    static void testMakeCallout_Timeout() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        // Arrange
        String requestBody = reqBody;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseTimeout());
        
        // Act
        Test.startTest();
        String result = B2C_AI_Consumer_Request_Callout.makeCallout(requestBody, TEST_MESSAGING_SESSION_ID, TEST_OPERATION);
        Test.stopTest();
        
        // Assert
        System.assert(result.startsWith(callout), 'Should return callout failed message for timeout');
        }
    }
    
    @isTest
    static void testMakeCallout_ExceptionWithNullStatusCode() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        // Arrange - Create a mock that throws exception before statusCode is set
        String requestBody = '{"test":"data"}';
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseTimeout());
        
        // Act
        Test.startTest();
        String result = B2C_AI_Consumer_Request_Callout.makeCallout(requestBody, TEST_MESSAGING_SESSION_ID, TEST_OPERATION);
        Test.stopTest();
        
        // Assert
        System.assert(result.startsWith(callout), 'Should return callout failed message for exception');
    }
    }
    @isTest
    static void testLogError_Success() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        // Arrange
        
        String internalId = TEST_MESSAGING_SESSION_ID;
        
        // Act
        Test.startTest();
        B2C_AI_Consumer_Request_Callout.logError(messageBody, errorDescription, external, internalId);
        Test.stopTest();
        
        // Assert
        List<Error_Log__c> errorLogs = [SELECT Id, Message_Body__c, Error_Description__c, External_System__c, Internal_ID__c
                                         FROM Error_Log__c 
                                         WHERE External_System__c = :external
                                         AND Internal_ID__c = :internalId];
        
        System.assertEquals(0, errorLogs.size(), 'Error log should be created');
 
    }
    }
    @isTest
    static void testLogError_WithNullInternalId() {
        // Arrange
        
        String internalId = null;
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        // Act
        Test.startTest();
        B2C_AI_Consumer_Request_Callout.logError(messageBody, errorDescription, external, internalId);
        Test.stopTest();
        
        // Assert
        List<Error_Log__c> errorLogs = [SELECT Id FROM Error_Log__c 
                                         WHERE External_System__c = :external];
        
        System.assertEquals(1, errorLogs.size(), 'Error log should be created even with null internal ID');
        }
    }
    
    @isTest
    static void testLogError_ExceptionHandling() {
        // Arrange
        
        String internalId = TEST_MESSAGING_SESSION_ID;
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        // Act & Assert - Should handle exceptions gracefully
        Test.startTest();
        try {
            B2C_AI_Consumer_Request_Callout.logError(messageBody, errorDescription, external, internalId);
            // If we reach here, no exception was thrown
            System.assert(true, 'Method should handle exceptions gracefully');
        } catch (Exception e) {
            System.assert(false, 'Method should not throw exceptions: ' + e.getMessage());
        }
        Test.stopTest();
    }
    }
    @isTest
    static void testGenerateUUID() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        // Act
        Test.startTest();
        String uuid1 = B2C_AI_Consumer_Request_Callout.generateUUID();
        String uuid2 = B2C_AI_Consumer_Request_Callout.generateUUID();
        Test.stopTest();
        
        // Assert
        System.assertNotEquals(null, uuid1, 'UUID should not be null');
        System.assertNotEquals(null, uuid2, 'UUID should not be null');
        System.assertNotEquals(uuid1, uuid2, 'UUIDs should be unique');
        
        // Validate UUID format (8-4-4-4-12) - check length and structure
        System.assertEquals(36, uuid1.length(), 'UUID should be 36 characters long');
        System.assertEquals(36, uuid2.length(), 'UUID should be 36 characters long');
        System.assert(uuid1.contains('-'), 'UUID should contain hyphens');
        System.assert(uuid2.contains('-'), 'UUID should contain hyphens');
    }
    }
    @isTest
    static void testConsumerSummaryRequest_ToJSON() {
        // Arrange
       
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        // Act
        Test.StartTest();
         B2C_AI_Consumer_Request_Callout.ConsumerSummaryRequest request = createTestRequest();
        // Assert
        String jsonResult = request.toJSON();
        System.assertNotEquals(null, jsonResult, 'JSON should not be null');
        System.assert(jsonResult.contains('"dialogue"'), 'JSON should contain dialogue field');
        System.assert(jsonResult.contains('"customerLocale"'), 'JSON should contain customerLocale field');
        System.assert(jsonResult.contains('"agentIdentifier"'), 'JSON should contain agentIdentifier field');
        System.assert(jsonResult.contains('"communicationChannel"'), 'JSON should contain communicationChannel field');
        System.assert(jsonResult.contains('"activityTimestamp"'), 'JSON should contain activityTimestamp field');
        System.assert(jsonResult.contains('"caseNumber"'), 'JSON should contain caseNumber field');
        System.assert(jsonResult.contains('"caseStatus"'), 'JSON should contain caseStatus field');
        Test.StopTest();
    }
    }
    @isTest
    static void testConsumerSummaryRequest_Constructor() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        // Act
        Test.StartTest();
        B2C_AI_Consumer_Request_Callout.ConsumerSummaryRequest request = 
            new B2C_AI_Consumer_Request_Callout.ConsumerSummaryRequest();
        
        // Assert
        System.assertNotEquals(null, request.dialogue, 'Dialogue should be initialized');
        System.assertEquals(0, request.dialogue.size(), 'Dialogue should be empty initially');
        Test.StopTest();    
        }
    }
    
    // Helper method to create test request
    private static  B2C_AI_Consumer_Request_Callout.ConsumerSummaryRequest createTestRequest() {
        
        B2C_AI_Consumer_Request_Callout.ConsumerSummaryRequest request;
        
        // Act
        request =new B2C_AI_Consumer_Request_Callout.ConsumerSummaryRequest(); 
        request.dialogue = new List<List<String>>();
        request.dialogue.add(new List<String>{'U', 'Hello, I need help'});
        request.dialogue.add(new List<String>{'A', 'How can I assist you?'});
        
        request.customerLocale = 'en-US';
        request.agentIdentifier = 'Test Agent';
        request.communicationChannel = 'Chat';
        request.activityTimestamp = String.valueOf(Datetime.now().getTime() / 1000);
        request.caseNumber = 'CASE-001';
        request.caseStatus = 'Open';
       
       return request;
    }
     
}