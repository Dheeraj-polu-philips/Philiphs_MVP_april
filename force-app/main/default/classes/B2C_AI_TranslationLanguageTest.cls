/**
@Class Name:       B2C_AI_TranslationLanguageTest 
@Description :     This class used for UC1 AI translation.
@Author:           Chaithanya, Shrivatsa   
**/
@isTest
public class B2C_AI_TranslationLanguageTest {
   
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
    public static String attribute1='[{"field":"customer Message","oldValue":"kärsi","newValue":"Thank","isChanged":true}]';
    public static String attribute2='Thumbs Up';
    public static String additional='good';
    public static String componentTranslation = 'Translation';
    public static String componentSummary = 'Categorization & Summarization';
    public static String featureLanguage = 'Language Selector';
    public static String featureUpdateCase = 'Update Case'; 
    public static String featureRequest = 'Request Summary'; 
    public static String featureRefresh = 'Refresh/Retry'; 
    public static String featureQuality = 'Quality Feedback';
    public static String textDialogue = 'Hello, how are you?'; 
    public static String source_language = 'en';  
    public static String target_language = 'es';
    public static String namedCredential = 'B2C_OpenAI_Named_Credential';
    public static String resbody='test';
    public static String reqbody='{"sentenceToTranslate":"kärsi"}';
    public static String text;
    public static String srcLang;
    public static String trgLang;
    public static String translationPayload = '{text:textDialogue,srcLang:source_language,trgLang:target_language}';
    
     
    public static testMethod void create_AI_Feedback_Test(){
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
            messagingSession.B2C_Agent_Translated_Messages__c=meName;
            messagingSession.Status=msStatus;
            insert messagingSession;
         
            AI_Feedback__c ai =new AI_Feedback__c();
            ai.B2C_Messaging_Session__c=messagingSession.Id;
            ai.B2C_Component__c=componentTranslation;
            ai.B2C_Feature_Clicked__c=featureLanguage;
            ai.B2C_Attribute1__c='';
            insert ai;
            test.StartTest();
            B2C_AI_TranslationLanguage.create_AI_Feedback(messagingSession.Id,componentTranslation,featureLanguage,'null','null','null');
            B2C_AI_TranslationLanguage.setAgentLastTranslatedMessage(messagingSession.Id,meName); 
            B2C_AI_TranslationLanguage.getAgentLastTranslatedMessage(messagingSession.Id);
            B2C_AI_TranslationLanguage.getMismatch(messagingSession.Id);
         
         test.StopTest();    
        }
    }
    public static testMethod void create_AI_Feedback_UpdateTest(){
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
         
            AI_Feedback__c ai =new AI_Feedback__c();
            ai.B2C_Messaging_Session__c=messagingSession.Id;
            ai.B2C_Component__c=componentSummary;
            ai.B2C_Feature_Clicked__c=featureRequest;
            ai.B2C_Attribute1__c='';
            insert ai;
            test.StartTest();
            B2C_AI_TranslationLanguage.create_AI_Feedback(messagingSession.Id,componentSummary,featureUpdateCase,'null','null','null');
           // B2C_AI_API_Logging_Helper.logSuccess()   
         test.StopTest();    
        }
    }
    
    public static testMethod void create_AI_Feedback_Test2(){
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
            B2C_AI_TranslationLanguage.create_AI_Feedback(messagingSession.Id,componentTranslation,featureLanguage,'null','null','null');
            test.StopTest();    
        }
    }
  public static testMethod void create_AI_Feedback_Quality(){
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
         
            WC_API_Logging__c apilog=new WC_API_Logging__c();
            apilog.WC_Response_Body__c=resbody;
            apilog.WC_Request_Body__c=reqbody;
            apilog.Status__c='Fail';
            apilog.WC_Service__c='UC1-Translation';
            apilog.Messaging_Session__c=messagingSession.Id;
            insert apilog;
            test.StartTest();
            B2C_AI_TranslationLanguage.create_AI_Feedback(messagingSession.Id,componentTranslation,featureQuality,attribute1,attribute1,additional);
            test.StopTest();    
        }
     }
   

     public static testMethod void create_AI_Feedback_Test1(){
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
            B2C_AI_TranslationLanguage.create_AI_Feedback(messagingSession.Id,componentTranslation,featureRefresh,'null','null','null');
            test.StopTest();    
        }
     }
    public static testMethod void getApiCode(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            test.StartTest();
            B2C_AI_TranslationLanguage.getAPILanguageCode('sv');
            test.StopTest();    
        }
    }

 
    
    public static testMethod void getOwnerId_Test(){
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
            messagingEndUser.MessagingPlatformKey = meMessagingPlatformKey;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.B2C_AI_Operations__c='UC1 - OfflineMessages';
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus;
            insert messagingSession;
            test.StartTest();
            B2C_AI_TranslationLanguage.getOwnerId(messagingSession.Id);
            B2C_AI_TranslationLanguage.getOperationField(messagingSession.Id);
            test.StopTest();    
        }
    }  
    
    public static testMethod void getStatus_Test(){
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
            messagingEndUser.Name = msMasterLabel;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = msMessageType;
            messagingEndUser.MessagingPlatformKey = msMasterLabel;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus;
            insert messagingSession;
            test.StartTest();
            B2C_AI_TranslationLanguage.getStatus(messagingSession.Id);
            B2C_AI_TranslationLanguage.getOwnerName(messagingSession.Id);
            B2C_AI_TranslationLanguage.getOperationField(messagingSession.Id);
            test.StopTest();    
        }
    }   
    public static testMethod void getMetadaError(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            test.StartTest();
            B2C_AI_TranslationLanguage.getErrorMetadata('de','UC1');
            B2C_AI_TranslationLanguage.getSystemErrorMetadata('de');
            B2C_AI_TranslationLanguage.getErrorMetadata('nl','UC1');
            B2C_AI_TranslationLanguage.getErrorMetadata('sv','UC1');
            B2C_AI_TranslationLanguage.getErrorMetadata('dk','UC1');
            B2C_AI_TranslationLanguage.getErrorMetadata('en','UC1');
            B2C_AI_TranslationLanguage.getErrorMetadata('es','UC1');
            B2C_AI_TranslationLanguage.getErrorMetadata('ep','UC1');
            test.StopTest();    
        }
    }
    public static testMethod void getLanguages(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            test.StartTest();
            B2C_AI_TranslationLanguage.getLanguages();
            test.StopTest();    
        }
    }
    public static testMethod void getdefLanguages(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)
            
        {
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
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = msMasterLabel;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = msMessageType;
            messagingEndUser.MessagingPlatformKey = msMasterLabel;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus;
            insert messagingSession;
            test.StartTest();
            B2C_AI_TranslationLanguage.getDefaultLanguage(messagingSession.Id);
            B2C_AI_TranslationLanguage.getAgentLanguage(messagingSession.Id);
            B2C_AI_TranslationLanguage.get_AgentLanguage(messagingSession.Id);
            test.StopTest();    
        }
    }
    public static testMethod void getChatTranscript_Test1(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)
            
        {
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
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = msMasterLabel;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = msMessageType;
            messagingEndUser.MessagingPlatformKey = msMasterLabel;
            messagingEndUser.B2C_Translated_Chat_Transcript__c='[{"id":1,"a":"User","t":"26/05/2025, 12:10:38","c":"Could you please explain that?"}]';
            insert messagingEndUser;
            
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus; 
            messagingSession.B2C_System_Message__c=true;
            messagingSession.B2C_Client_Original_Messages__c=clientOriginalMessage;
            insert messagingSession;
            test.StartTest();
            B2C_AI_TranslationLanguage.getChatTranscript(messagingSession.Id);
            B2C_AI_TranslationLanguage.getChatTranscriptMessages(messagingSession.Id);
            B2C_AI_TranslationLanguage.getAgentLanguage(messagingSession.Id);
            B2C_AI_TranslationLanguage.get_AgentLanguage(messagingSession.Id);
            test.StopTest();    
        }
    }
    public static testMethod void getChatTranscript_Test2(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)
            
        {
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
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = msMasterLabel;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = msMessageType;
            messagingEndUser.MessagingPlatformKey = msMasterLabel;
            messagingEndUser.B2C_Translated_Chat_Transcript__c='[{"id":1,"a":"System","t":"26/05/2025, 11:09:18","c":"Transalation issue:","s":"User"}]';
            insert messagingEndUser;
            
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus; 
            messagingSession.B2C_Client_Original_Messages__c=clientOriginalMessage;
            insert messagingSession;
            test.StartTest();
            B2C_AI_TranslationLanguage.getChatTranscript(messagingSession.Id);
            B2C_AI_TranslationLanguage.getChatTranscriptMessages(messagingSession.Id);
            test.StopTest();    
        }
    }
    public static testMethod void getChatTranscript_Test3(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)
            
        {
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
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = msMasterLabel;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = msMessageType;
            messagingEndUser.MessagingPlatformKey = msMasterLabel;
            messagingEndUser.B2C_Translated_Chat_Transcript__c='[{"id":1,"a":"System","t":"26/05/2025, 11:09:18","c":"Transalation issue:","s":"Agent"}]';
            insert messagingEndUser;
            
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus; 
            messagingSession.B2C_Client_Original_Messages__c=clientOriginalMessage;
            insert messagingSession;
            test.StartTest();
            B2C_AI_TranslationLanguage.getChatTranscript(messagingSession.Id);
            B2C_AI_TranslationLanguage.getChatTranscriptMessages(messagingSession.Id);
            test.StopTest();    
        }
    }
    public static testMethod void getChatTranscript_Test4(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)
            
        {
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
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = msMasterLabel;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = msMessageType;
            messagingEndUser.MessagingPlatformKey = msMasterLabel;
            messagingEndUser.B2C_Translated_Chat_Transcript__c='[{"id":1,"a":"Agent","t":"26/05/2025, 11:09:18","c":"Please check the input"}]';
            insert messagingEndUser;
            
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus; 
            messagingSession.B2C_Client_Original_Messages__c=clientOriginalMessage;
            insert messagingSession;
            test.StartTest();
            B2C_AI_TranslationLanguage.getChatTranscript(messagingSession.Id);
            B2C_AI_TranslationLanguage.getChatTranscriptMessages(messagingSession.Id);
            B2C_AI_TranslationLanguage.getAgentLastTranslatedMessage(messagingSession.Id);
            B2C_AI_TranslationLanguage.setAgentLastTranslatedMessage(messagingSession.Id,'Hei');
            test.StopTest();    
        }
    }
    
    
    public static testMethod void getLastMessagesTest(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)
            
        {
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
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = msMasterLabel;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = msMessageType;
            messagingEndUser.MessagingPlatformKey = msMasterLabel;
            insert messagingEndUser;
            
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus; 
            messagingSession.B2C_Client_Original_Messages__c=clientOriginalMessage;
            insert messagingSession;
            test.StartTest();
            B2C_AI_TranslationLanguage.getLastMessages(messagingSession.Id);
            test.StopTest();    
        }
    }
    
    public static testMethod void getdefTargetLanguage(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)
            
        {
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
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = msMasterLabel;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = msMessageType;
            messagingEndUser.MessagingPlatformKey = msMasterLabel;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus;
            insert messagingSession;
            test.StartTest();
            B2C_AI_TranslationLanguage.getDefaultTargetLanguage(messagingSession.Id);
            test.StopTest();    
        }
    }   
    public static testMethod void getMetadaError_Catch_Test(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            test.StartTest();
            B2C_AI_TranslationLanguage.getErrorMetadata('ab','UC1');
            test.StopTest();    
        }
    }
    public static testMethod void logError_Test(){
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
            test.StartTest();
            B2C_AI_Callout_Service.logError('test','test','test','0MwVc0000060Yw1OOO');
            test.StopTest();    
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
 
    @isTest
    static void test200Response() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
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
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = msMasterLabel;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = msMessageType;
            messagingEndUser.MessagingPlatformKey = msMasterLabel;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus;
            insert messagingSession;    
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse200());
        Test.startTest();
         String result=B2C_AI_TranslationLanguage.languageTranslate(translationPayload,
                                                                    namedCredential,String.Valueof(messagingSession.Id),'null');
        Test.stopTest();
        System.assertEquals(success, result, 'Expected successful response body.');
        }
    }
    @isTest
    static void test200Response_Test() {
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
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
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = msMasterLabel;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = msMessageType;
            messagingEndUser.MessagingPlatformKey = msMasterLabel;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus;
            insert messagingSession;    
            
            AI_Feedback__c ai =new AI_Feedback__c();
            ai.B2C_Messaging_Session__c=messagingSession.Id;
            ai.B2C_Component__c=componentTranslation;
            ai.B2C_Feature_Clicked__c=featureRefresh;
            ai.B2C_Attribute1__c='';
            insert ai;
            
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse200());
            Test.startTest();
            String result=B2C_AI_TranslationLanguage.languageTranslate(translationPayload,
                                                                    namedCredential,String.Valueof(messagingSession.Id),'null');
            Test.stopTest();
            System.assertEquals(success, result, 'Expected successful response body.');
        }
    }
    
    
    @isTest
    static void test500Response() {
         User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)   
        {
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
            
            MessagingEndUser messagingEndUser = new MessagingEndUser();
            messagingEndUser.Name = msMasterLabel;
            messagingEndUser.MessagingChannelId = mc1.Id;
            messagingEndUser.MessageType = msMessageType;
            messagingEndUser.MessagingPlatformKey = msMasterLabel;
            insert messagingEndUser;
            
            MessagingSession messagingSession = new MessagingSession();
            messagingSession.MessagingChannelId =mc1.Id;
            messagingSession.MessagingEndUserId = messagingEndUser.Id;
            messagingSession.Status=msStatus;
            insert messagingSession;    
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse500());
            Test.startTest();
            Boolean exceptionThrown = false;
            try {
                String result = B2C_AI_TranslationLanguage.languageTranslate(translationPayload,
                                                                    namedCredential,String.Valueof(messagingSession.Id),'null');
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            Test.stopTest();
            System.assert(exceptionThrown, 'Expected AuraHandledException to be thrown for 500 response.');
        }
    }
    
}