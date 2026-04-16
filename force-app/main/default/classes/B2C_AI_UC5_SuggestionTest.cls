@isTest
public class B2C_AI_UC5_SuggestionTest {
    public static String msDeveloperName = 'Channel';
    public static Boolean msIsActive = true;
    public static String msRoutingType = 'OmniQueue';
    public static String msMasterLabel='TEST';
    public static String Message='Message';
    public static String msMessageType='Whatsapp';
    public static String msMessagingPlatformKey='TEST';
    public static String msStatus= 'Waiting';
    public static String meName='Test';
    public static String meMessageType='Whatsapp';
    public static String meMessagingPlatformKey='TEST';
    public static String grpDeveloperName = 'Care_Germany_General';
    
    
    public static String namedCredential = 'B2C_OpenAI_Named_Credential';
    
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
    
    public static testMethod void methodTest1(){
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
            insert messagingEndUser;
            Case caseRec =new case();
            caseRec.B2C_Case_Summary__c=msMasterLabel;
            caseRec.B2C_Case_Summary_English__c=msMasterLabel;
            insert caseRec;
         
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus;
            messagingSession.B2C_AI_Context_UC5__c=meName;
            messagingSession.CaseId=caseRec.Id;     
            insert messagingSession;
       
         
                
            B2C_AI_UC5_Suggestion__c suggestion= new B2C_AI_UC5_Suggestion__c();
            suggestion.Suggestion_Content__c=msMasterLabel;
            suggestion.Suggestion_Id__c=msMasterLabel;
            suggestion.Additional_Data__c=msMasterLabel;
            suggestion.Suggestion_Type__c=Message;
            suggestion.Messaging_Session__c=messagingSession.Id;
            insert suggestion;
         
           
            test.StartTest();
            B2C_AI_UC5_SuggestionController.saveSuggestion( msMasterLabel,'suggestionType','content',messagingSession.Id,'test');
            B2C_AI_UC5_SuggestionController.loadSuggestions(messagingSession.Id);
            B2C_AI_UC5_SuggestionController.deleteSuggestion(msMasterLabel,messagingSession.Id);
            B2C_AI_UC5_SuggestionController.getOwnerName(messagingSession.Id);
            B2C_AI_UC5_SuggestionController.getCaseDetails(messagingSession.Id);
            B2C_AI_UC5_SuggestionController.getMessageContext(messagingSession.Id);
         
            test.StopTest();    
        }

    }
    public static testMethod void mehtodTest2(){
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
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus;
            insert messagingSession;
           
            test.StartTest();
            B2C_AI_UC5_SuggestionController.saveSuggestion( msMasterLabel,'suggestionType','content',messagingSession.Id,'test');
            B2C_AI_UC5_SuggestionController.loadSuggestions(messagingSession.Id);
            B2C_AI_UC5_SuggestionController.deleteSuggestion(msMasterLabel,messagingSession.Id);
         B2C_AI_UC5_SuggestionController.getMessageContext(null);
            test.StopTest();    
        }

    
}
      // Mock for 500 response
   
     
    @isTest
    static void test200Response() {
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
        { 
             MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = meName;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = meMessageType;
            messagingEndUser.MessagingPlatformKey = meMessagingPlatformKey;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus;
            insert messagingSession;
         
        // Prepare payload
        String payload = '{"dialogue":[["U","i need help "]],"language":"en-US","kb_region":"en-GB","conversationStage":"AUTO_DETECTION","personalityType":"AUTO_DETECTION","facts":"","sessionContext":""}';

        Test.setMock(HttpCalloutMock.class, new MockHttpResponse200());
        Test.startTest();
        String result = B2C_AI_UC5_SuggestionController.getAISuggestions(
            payload,
            namedCredential,
            String.valueOf(messagingSession.Id),
            'null','message'
        );
        }
        Test.stopTest();
}

    @isTest
    static void test500Response() {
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
        { 
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = meName;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = meMessageType;
            messagingEndUser.MessagingPlatformKey = meMessagingPlatformKey;
            insert messagingEndUser;
            Account acc =new Account();
            acc.RecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType='Account' AND IsPersonType=true LIMIT 1].Id;
            acc.FirstName = 'John';
            acc.LastName = 'Doe';
            acc.PersonEmail='test@23.com';
            acc.PersonMobilePhone='12345432';
            acc.UUID__c='1234-2344';
            insert acc;
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus;
            messagingSession.AccountId__c=acc.Id;
            messagingSession.Country__c='en_US';
            insert messagingSession;
           
          
        String payload = '{"dialogue":[["U","i need help "]],"language":"en-US","kb_region":"en-GB","conversationStage":"AUTO_DETECTION","personalityType":"AUTO_DETECTION","facts":"","sessionContext":""}';

        Test.setMock(HttpCalloutMock.class, new MockHttpResponse500());
        Test.startTest();
      	B2C_AI_UC5_SuggestionController.getUserInfoFromAccount(messagingSession.Id);
        String result = B2C_AI_UC5_SuggestionController.getAISuggestions(
            payload,
            namedCredential,
            String.valueOf(messagingSession.Id),
            'null','guidance'
        );
            Test.stopTest();
        }

   }
     public static testMethod void getUser_Test(){
        Group grp = [Select id from Group where DeveloperName =: grpDeveloperName limit 1];
        MessagingChannel mc1 = new MessagingChannel();
        mc1.DeveloperName=msDeveloperName;
        mc1.IsActive=msIsActive;
        mc1.RoutingType=msRoutingType;
        mc1.MasterLabel=msMasterLabel;
        mc1.MessageType=msMessageType;
        mc1.MessagingPlatformKey=msMessagingPlatformKey;
        mc1.TargetQueueId=grp.Id;
        Insert mc1;  
        
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = meName;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = meMessageType;
            messagingEndUser.Language='en_US';
            messagingEndUser.MessagingPlatformKey = meMessagingPlatformKey;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.B2C_AI_Operations__c='UC1 - OfflineMessages';
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus;
            messagingSession.Country__c='US';
            insert messagingSession;
            
        
            test.StartTest();
            B2C_AI_UC5_SuggestionController.getUserInfoFromAccount(messagingSession.Id);
         	test.StopTest();    
        }
    }  

       @isTest(SeeAllData=false)
    static void sendTestMethod()  {
        User usr = [Select id from User where id=:userinfo.getUserId()];
        Group grp = new Group(Name='test group', Type='Queue');
        insert grp;
        QueuesObject testQueue = new QueueSObject(QueueID = grp.id, SObjectType = 'Case');
        insert testQueue;
        
         System.RunAs(usr)
            
        {
            MessagingChannel mc1 = new MessagingChannel();
            mc1.DeveloperName='WhatsappChannel';
            mc1.ConsentType='ImplicitOptIn';
            mc1.IsActive=true;
            mc1.RoutingType='OmniQueue';
            mc1.MasterLabel='WhatsappChannel';
            mc1.InitialResponse='Dear customer, thank you for reaching out to us. We will reply to your message within opening hours.';
            mc1.IsoCountryCode='US';
            mc1.MessageType='WhatsApp';
            mc1.TargetQueueId=grp.id;
            mc1.MessagingPlatformKey='whatsapp:+919000001236';
            Insert mc1;    
            
            MessagingEndUser objMsgUser1 = new MessagingEndUser();
            objMsgUser1.MessagingChannelId = mc1.id;
            objMsgUser1.MessagingConsentStatus = 'ImplicitlyOptedIn';
            objMsgUser1.MessageType = 'WhatsApp';
            objMsgUser1.MessagingPlatformKey = 'whatsapp:+919000001236';
            objMsgUser1.Name = 'TestWhatsapp';
            insert objMsgUser1; 
            
            MessagingSession ms = new MessagingSession();
            ms.StartTime = Datetime.now() - 25 ;
            ms.EndTime = Datetime.now();
            ms.MessagingEndUserId = objMsgUser1.Id;
            ms.MessagingChannelId = mc1.Id;
            ms.Has_Message_Sent__c =false;
            ms.Status='Waiting';
            ms.Country__c='US';
             
            Test.startTest();
            Insert ms; 
            B2C_AI_UC5_SuggestionController.getConsumerRegion(ms.Id);
            Test.stopTest();   
        }
    }
}