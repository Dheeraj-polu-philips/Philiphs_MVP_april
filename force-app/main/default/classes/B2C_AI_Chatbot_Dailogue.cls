/**
@Classname :       B2C_AI_Chatbot_Dailogue
@Description :     This is used for ChatbotMessages endpoint for AI-track to get bot messages and Translate all button.
@Author:           Chaithanya, Shrivatsa
@Last Modified:    12/03/2025
**/
public with sharing class B2C_AI_Chatbot_Dailogue {
    
    public static String session='Session Id required';

    @AuraEnabled
    public static String translateChatMessages(String sessionId, String request) {
        if (sessionId == null) {
            throw new AuraHandledException(session);
        }

      B2C_AI_Chatbot_Service svc = new B2C_AI_Chatbot_Service();
         String response = svc.makeCallout(
            request,
            'AI_Chatbot_Messages',
            sessionId,
            'UC1-Chatbot Messages'
        );
         System.debug('translateChatMessages RESPONSE: ' + response);
        return response;
    }

   //Used for Translate All button
    @AuraEnabled
    public static String translateAllChatMessages(String recId) {
 
        if (String.isBlank(recId)) {
            throw new AuraHandledException(session);
        }
 
        // 1) Query MessagingSession with Owner locale and EndUser transcript
        MessagingSession session = [
            SELECT Id,
                   OwnerId,
                   MessagingEndUserId,
                   MessagingEndUser.B2C_Translated_Chat_Transcript__c
            FROM MessagingSession
            WHERE Id = :recId
            LIMIT 1
        ];
 
        // 2) Resolve sourceLocale from session owner
        // Query owner User to resolve source locale (handles polymorphic Owner)
        User ownerUser = [SELECT Id, B2C_AI_Language_Locale__c  FROM User WHERE Id = :session.OwnerId LIMIT 1];
        String sourceLocale = String.isBlank(ownerUser.B2C_AI_Language_Locale__c ) ? 'en_US' : ownerUser.B2C_AI_Language_Locale__c ;
        B2C_Translation_Language__mdt langSource = [
                SELECT B2C_User_Locale_Code__c, B2C_API_Language_Code__c
                FROM B2C_Translation_Language__mdt
                WHERE B2C_User_Locale_Code__c = :sourceLocale
                LIMIT 1
            ];
        // Normalize to API format (hyphen instead of underscore)
        sourceLocale = langSource != null ? langSource.B2C_API_Language_Code__c : null;
 
        // 3) Resolve targetLocale and agentTimeZone from current user with metadata mapping
        User currentUser = [SELECT Id, B2C_AI_Language_Locale__c, TimeZoneSidKey FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        String userLocaleCode = currentUser.B2C_AI_Language_Locale__c;
 
        String targetLocale = null;
        try {
            List<B2C_Translation_Language__mdt> lang = [
                SELECT Id, B2C_User_Locale_Code__c, B2C_API_Language_Code__c
                FROM B2C_Translation_Language__mdt
                WHERE B2C_User_Locale_Code__c = :userLocaleCode AND B2C_isActive__c=true
                LIMIT 1
            ];
        targetLocale = !lang.isEmpty()? lang[0].B2C_API_Language_Code__c: null;
        } catch (Exception e) {
            throw new AuraHandledException('Failed to fetch metadata ' + e.getMessage());
        }

        String agentTimeZone = currentUser.TimeZoneSidKey;
 
        // 4) Build chatMessages from EndUser transcript
        List<Object> chatMessages = new List<Object>();
        String transcriptJson = session.MessagingEndUser != null ? session.MessagingEndUser.B2C_Translated_Chat_Transcript__c : null;
        if (!String.isBlank(transcriptJson)) {
            List<Object> transcript = (List<Object>) JSON.deserializeUntyped(transcriptJson);
            for (Object entry : transcript) {
                if (!(entry instanceof Map<String, Object>)) {
                    continue;
                }
                Map<String, Object> msg = (Map<String, Object>) entry;
                String author = (String) msg.get('a');
                String content = (String) msg.get('c');
                Object tsObj = msg.get('timestamp');
 
                // Determine role code: U (User), A (Agent), B (Bot); skip System/unknown
                String roleCode = null;
                if (!String.isBlank(author)) {
                    String aLower = author.toLowerCase();
                    if (aLower == 'user') {
                        roleCode = 'U';
                    } else if (aLower == 'agent') {
                        roleCode = 'A';
                    } else if (aLower == 'bot') {
                        roleCode = 'B';
                    } else if (aLower == 'system') {
                        // Skip system messages
                        roleCode = null;
                    }
                }
                // If role not resolved from 'a', try fallback using 's' (sender) or 'type'
                if (roleCode == null) {
                    String sender = (String) msg.get('s');
                    if (!String.isBlank(sender)) {
                        String sLower = sender.toLowerCase();
                        if (sLower == 'user') roleCode = 'U';
                        else if (sLower == 'agent') roleCode = 'A';
                        else if (sLower == 'bot') roleCode = 'B';
                    }
                }
 
                if (roleCode == null || String.isBlank(content) || tsObj == null) {
                    continue;
                }
 
                Long tsLong;
                try {
                    tsLong = Long.valueOf(String.valueOf(tsObj));
                } catch (Exception e) {
                    continue;
                }
 
                // Each item: [roleCode, content, timestamp]
                List<Object> row = new List<Object>();
                row.add(roleCode);
                row.add(content);
                row.add(tsLong);
                chatMessages.add(row);
            }
        }
 
        // 5) Assemble request payload
        Map<String, Object> payload = new Map<String, Object>();
        payload.put('sourceLocale', sourceLocale);
        payload.put('targetLocale', targetLocale);
        payload.put('agentTimeZone', agentTimeZone);
        payload.put('chatMessages', chatMessages);
        payload.put('streaming', false);
 
        String requestBody = JSON.serialize(payload);
        System.debug('translateAllChatMessages REQUEST: ' + requestBody);
        // 6) Call the Chatbot service
        B2C_AI_Chatbot_Service svc = new B2C_AI_Chatbot_Service();
        String response = svc.makeCallout(
            requestBody,
            'AI_Chatbot_Messages',
            recId,
            'UC1-Chatbot Translate All'
        );
 
        System.debug('translateAllChatMessages RESPONSE: ' + response);
        return response;
 
    }    
    //Used for syncing messages from native conversation to translation
    @AuraEnabled
    public static String syncConversationMessages(String recId) {

        if (String.isBlank(recId)) {
            throw new AuraHandledException(session);
        }

        // 1) Query MessagingSession with Owner locale and EndUser transcript
        MessagingSession session = [
            SELECT Id,
                   OwnerId,EndUserLanguage,
                   MessagingEndUserId,
                   B2C_AI_All_Original_Transcript__c
            FROM MessagingSession
            WHERE Id = :recId
            LIMIT 1
        ];

        // 2) Resolve sourceLocale from session owner
        // Query owner User to resolve source locale (handles polymorphic Owner)
        String sLocale=''; 
        
        if(session.EndUserLanguage!=''&& session.EndUserLanguage!=null)
        {
            sLocale=session.EndUserLanguage;
           
        }
        else{
            sLocale='en_US';
        }
        // 3) Resolve targetLocale and agentTimeZone from current user with metadata mapping
        User currentUser = [SELECT Id, B2C_AI_Language_Locale__c, TimeZoneSidKey FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
   
        String sourceLocale = null;
        String targetLocale = 'en-US';
        try {
            B2C_Translation_Language__mdt langsource = [
                SELECT B2C_isActive__c,B2C_User_Locale_Code__c, B2C_API_Language_Code__c
                FROM B2C_Translation_Language__mdt
                WHERE B2C_User_Locale_Code__c = :sLocale and B2C_isActive__c=true
                LIMIT 1
            ];
          
            sourceLocale= langsource != null ? langsource.B2C_API_Language_Code__c : null;
        } catch (Exception e) {
            throw new AuraHandledException('Failed to fetch metadata ' + e.getMessage());
        }
      
        String agentTimeZone = currentUser.TimeZoneSidKey;

        // 4) Build chatMessages from EndUser transcript and collect timestamps
        List<Object> chatMessages = new List<Object>();
        List<Long> timestamps = new List<Long>();
        String transcriptJson = session.B2C_AI_All_Original_Transcript__c != null ?session.B2C_AI_All_Original_Transcript__c:'' ;
        if (!String.isBlank(transcriptJson)) {
            List<Object> transcript = (List<Object>) JSON.deserializeUntyped(transcriptJson);
            chatMessages = transcript;
            for (Object entry : transcript) {
                if (entry instanceof List<Object>) {
                    List<Object> row = (List<Object>) entry;
                    if (row.size() >= 3 && row[2] != null) {
                        try {
                            timestamps.add(Long.valueOf(String.valueOf(row[2])));
                        } catch (Exception e) {
                            // skip non-numeric timestamps
                        }
                    }
                }
            }
        }

        // 5) Assemble request payload
        Map<String, Object> payload = new Map<String, Object>();
        payload.put('sourceLocale', sourceLocale);
        payload.put('targetLocale', targetLocale);
        payload.put('agentTimeZone', agentTimeZone);
        payload.put('chatMessages', chatMessages);
        payload.put('streaming', false);

        String requestBody = JSON.serialize(payload);
        System.debug('syncConversationMessages REQUEST: ' + requestBody);
        // 6) Call the Chatbot service
        B2C_AI_Chatbot_Service svc = new B2C_AI_Chatbot_Service();
        String response = svc.makeCallout(
            requestBody,
            'AI_Chatbot_Messages',
            recId,
            'UC1-Chatbot Translate All'
        );

        System.debug('syncConversationMessages RESPONSE: ' + response);
        // response = API response JSON string
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(response);

        result.put('timestamps', timestamps);

        return JSON.serialize(result);

    }
}