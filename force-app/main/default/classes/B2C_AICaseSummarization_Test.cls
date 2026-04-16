/**
@Class Name:       B2C_AICaseSummarization_Test 
@Description :     This class used for UC1 AI translation.
@Author:           Chaithanya, Shrivatsa
@Last Modified:    1/Sep/2025   
**/
@isTest
public class B2C_AICaseSummarization_Test {
    public static String request='Request Summary';
    public static String testtext='test';
    private static final String TEST_MESSAGING_SESSION_ID = '00B000000000000';
    public static final String TEST_TRANSCRIPT = '[{"a":"User","c":"Hello, I need help with my product"},{"a":"Agent","c":"How can I assist you today?"}]';
    public static final String TEST_TRANSLATED_SCRIPT = '[{"a":"User","c":"Hola, necesito ayuda con mi producto"},{"a":"Agent","c":"¿Cómo puedo ayudarte hoy?"}]';
    
  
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
    public static String clientOriginalMessage = 'hi{{how are you';
    public static String success='{"message":"Success"}';
    public static String error='Callout failed:';



      // Mock HTTP Response Classes
    private class MockHttpResponseSuccess implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody(
    '{' +
        '"agentLocale":"en-US",' +
        '"summary":"Test case summary",' +
        '"categorization":{' +
            '"caseDomain":"Product Support",' +
            '"caseType":"Technical Issue"' +
        '},' +
        '"summarizationTokenConsumption":{' +
            '"inputTokenCount":100,' +
            '"outputTokenCount":50,' +
            '"totalTokenConsumption":150' +
        '}' +
    '}'
);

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
        
     public static testMethod void getprocess_Test(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            Case caseRecord=new Case();
            caseRecord.B2C_Case_Summary__c=meName;
            caseRecord.Case_Domain__c='Product Support';
            caseRecord.B2C_Summary_Date__c=DateTime.now().addDays(-1);
            insert caseRecord;
            CaseComment casecom =new CaseComment();
            casecom.CommentBody=testtext;
            casecom.ParentId=caseRecord.Id;
            insert casecom;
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
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());
        B2C_AICaseSummarization.getuserLocaleFromMetadata(messagingSession.Id);
        String jsonResponse = B2C_AICaseSummarization.processMessagingSessionAI(messagingSession.Id,request);
        Test.stopTest();
        
        // Assert
        System.assertNotEquals(null, jsonResponse, 'Response should not be null');
        }
     }
     public static testMethod void getprocessed_Test(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            Case caseRecord=new Case();
            caseRecord.B2C_Case_Summary__c=meName;
            caseRecord.Case_Domain__c='Product Support';
            caseRecord.B2C_Summary_Date__c=DateTime.now().addDays(-1);
            insert caseRecord;
            CaseComment casecom =new CaseComment();
            casecom.CommentBody=testtext;
            casecom.ParentId=caseRecord.Id;
            insert casecom;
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
            messagingSession.B2C_System_Message__c=true;
            messagingSession.B2C_AI_Translated_Script__c=meName;
            messagingSession.CaseId=caseRecord.Id;
            insert messagingSession;
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());
            B2C_AICaseSummarization.getuserLocaleFromMetadata(messagingSession.Id);
        String jsonResponse = B2C_AICaseSummarization.processMessagingSessionAI(messagingSession.Id,request);
        Test.stopTest();
        
        // Assert
        System.assertNotEquals(null, jsonResponse, 'Response should not be null');
        }
     }

  

    @isTest
    static void testParseConversationData_NewFormat() {
        // Arrange
        String conversationData = '[{"a":"User","c":"Hello"},{"a":"Agent","c":"Hi there"}]';
        
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        List<List<String>> dialogue = B2C_AICaseSummarization.parseConversationData(conversationData);
        Test.stopTest();
        
        // Assert
        System.assertEquals(2, dialogue.size(), 'Should parse 2 dialogue entries');
        System.assertEquals('U', dialogue[0][0], 'First speaker should be User');
        System.assertEquals('Hello', dialogue[0][1], 'First message should match');
        System.assertEquals('A', dialogue[1][0], 'Second speaker should be Agent');
        System.assertEquals('Hi there', dialogue[1][1], 'Second message should match');
    }
    }
    //
    //
    // @isTest
    static void testParseConversationData_OldFormat() {
        // Arrange
        String conversationData = '[["U","Hello"],["A","Hi there"]]';
        
          User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        List<List<String>> dialogue = B2C_AICaseSummarization.parseConversationData(conversationData);
        Test.stopTest();
        
        // Assert
        System.assertEquals(2, dialogue.size(), 'Should parse 2 dialogue entries');
        System.assertEquals('U', dialogue[0][0], 'First speaker should be User');
        System.assertEquals('Hello', dialogue[0][1], 'First message should match');
        System.assertEquals('A', dialogue[1][0], 'Second speaker should be Agent');
        System.assertEquals('Hi there', dialogue[1][1], 'Second message should match');
    }
    }
    
    @isTest
    static void testParseConversationData_EmptyData() {
        // Arrange
        String conversationData = '';
        
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        List<List<String>> dialogue = B2C_AICaseSummarization.parseConversationData(conversationData);
        Test.stopTest();
        
        // Assert
        System.assertEquals(0, dialogue.size(), 'Should return empty dialogue for empty data');
    }
    }
    
    @isTest
    static void testParseConversationData_NullData() {
        // Arrange
        String conversationData = null;
        
          User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        List<List<String>> dialogue = B2C_AICaseSummarization.parseConversationData(conversationData);
        Test.stopTest();
        
        // Assert
        System.assertEquals(0, dialogue.size(), 'Should return empty dialogue for null data');
    }
    }    
   
    
    @isTest
    static void testMapSpeakerToCode_AllVariants() {
          User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        // Test Agent variants
        System.assertEquals('A', B2C_AICaseSummarization.mapSpeakerToCode('Agent'), 'Should map "Agent" to "A"');
        System.assertEquals('A', B2C_AICaseSummarization.mapSpeakerToCode('a'), 'Should map "a" to "A"');
        System.assertEquals('A', B2C_AICaseSummarization.mapSpeakerToCode('AGENT'), 'Should map "AGENT" to "A"');
        
        // Test User variants
        System.assertEquals('U', B2C_AICaseSummarization.mapSpeakerToCode('User'), 'Should map "User" to "U"');
        System.assertEquals('U', B2C_AICaseSummarization.mapSpeakerToCode('Customer'), 'Should map "Customer" to "U"');
        System.assertEquals('U', B2C_AICaseSummarization.mapSpeakerToCode('u'), 'Should map "u" to "U"');
        
        // Test Bot variants
        System.assertEquals('B', B2C_AICaseSummarization.mapSpeakerToCode('Bot'), 'Should map "Bot" to "B"');
        System.assertEquals('B', B2C_AICaseSummarization.mapSpeakerToCode('System'), 'Should map "System" to "B"');
        System.assertEquals('B', B2C_AICaseSummarization.mapSpeakerToCode('b'), 'Should map "b" to "B"');
        
        // Test Unknown variants
        System.assertEquals('U', B2C_AICaseSummarization.mapSpeakerToCode('Unknown'), 'Should map unknown speaker to "U"');
        System.assertEquals('U', B2C_AICaseSummarization.mapSpeakerToCode(''), 'Should map empty string to "U"');
        System.assertEquals('U', B2C_AICaseSummarization.mapSpeakerToCode(null), 'Should map null to "U"');
        Test.stopTest();
    }
    }    
        
     @isTest
     static void testLogError() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
        Test.startTest();
        B2C_AICaseSummarizationService_Callout.createDialogueEntry('','');
        B2C_AICaseSummarizationService_Callout.logError(testtext,testtext,testtext,null);
        Test.StopTest();
    } 
     }
}