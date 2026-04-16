/**
@Class Name:       B2C_AI_TranslationLanguage 
@Description :     This class used for UC1 AI translation.
@Author:           Chaithanya, Shrivatsa
@Last Modified:    31/Jul/2025   
**/

public with sharing class B2C_AI_TranslationLanguage {
    
public static String componentTranslation = 'Translation';
public static String featureLanguage = 'Language Selector'; 
public static String featureRefresh = 'Refresh/Retry';    
public static String componentSummary = 'Categorization & Summarization';
public static String featureRequest = 'Request Summary'; 
public static String featureQuality = 'Quality Feedback';  
public static String featureUpdateCase = 'Update Case'; 
public static String featureCustomerSummary='Request Customer Summary';
public static String componentCustomerSummary = 'Customer Summary';
public static String classStyle = 'slds-chat-listitem slds-chat-listitem_inbound';
public static String classStyleOutbound = 'slds-chat-listitem slds-chat-listitem_outbound';
public static String msgClass='slds-chat-message__text slds-chat-message__text_system fixed-width-message safety-alert-box';
public static String userString='slds-chat-message__text slds-chat-message__text_inbound fixed-width-message';
public static String botString='slds-chat-message__text slds-chat-message__text_outbound fixed-width-message outbound-chat-bot';
public static String agentString='slds-chat-message__text slds-chat-message__text_outbound fixed-width-message outbound-color';

    
@AuraEnabled
public static String create_AI_Feedback(Id recId, String component, String feature, String attribute1, String attribute2,String additional) {
    try {
        MessagingSession ms = [SELECT Id, CaseId FROM MessagingSession WHERE Id = :recId LIMIT 1];
        String result;

        // Declare feedbackList outside the conditional blocks
        List<AI_Feedback__c> feedbackList;

  if ((feature == featureRefresh||feature ==featureQuality) && component == componentTranslation) {
      String matchedLogId=null;
      if(feature ==featureQuality){ 
        List<WC_API_Logging__c> logs = [SELECT Id, WC_Request_Body__c, WC_Response_Body__c, Messaging_Session__c, WC_Service__c,createdDate FROM WC_API_Logging__c
                                         WHERE WC_Service__c = 'UC1-Translation'AND Messaging_Session__c = :recId order by createdDate Desc];

       Map<Id, String> mapLogs = new Map<Id, String>();
       for (WC_API_Logging__c logRec : logs) {
            mapLogs.put(logRec.Id, logRec.WC_Request_Body__c);
        }

            // Extract oldValue from attribute1 (expected JSON array with objects containing 'oldValue')
            String oldValueToMatch;
            try {
                if (!String.isBlank(attribute1)) {
                    List<Object> attrList = (List<Object>) JSON.deserializeUntyped(attribute1);
                    if (attrList != null && !attrList.isEmpty()) {
                        Map<String, Object> first = (Map<String, Object>) attrList[0];
                        if (first != null && first.containsKey('oldValue')) {
                            Object ov = first.get('oldValue');
                            oldValueToMatch = ov == null ? null : String.valueOf(ov);
                        }
                    }
                }
            } catch (Exception ignore) {
                // If parsing fails, proceed without matching
                oldValueToMatch = null;
            }

            // Attempt to find a matching log whose request sentenceToTranslate contains oldValue
            
            if (!String.isBlank(oldValueToMatch) && !mapLogs.isEmpty()) {
                String normOld = oldValueToMatch.replace('\n','').trim().toLowerCase();
                for (Id logId : mapLogs.keySet()) {
                    String reqBody = mapLogs.get(logId);
                    if (String.isBlank(reqBody)) {
                        continue;
                    }
                    try {
                        Map<String, Object> req = (Map<String, Object>) JSON.deserializeUntyped(reqBody);
                        if (req != null && req.containsKey('sentenceToTranslate')) {
                            String sentence = req.get('sentenceToTranslate') == null ? null : String.valueOf(req.get('sentenceToTranslate'));
                            if (!String.isBlank(sentence)) {
                                String normSentence = sentence.replace('\n','').trim().toLowerCase();
                                if (normSentence.contains(normOld)) {
                                    matchedLogId = (String) logId;
                                    break;
                                }
                            }
                        }
                    } catch (Exception ignore) {
                        // Skip any malformed request body
                    }
                }
            }
           }
            AI_Feedback__c feedback = new AI_Feedback__c();
            feedback.B2C_Messaging_Session__c = recId;
            feedback.B2C_Case__c = ms.CaseId;
            feedback.B2C_Component__c = component;
            feedback.B2C_Feature_Clicked__c = feature;
            feedback.B2C_Attribute1__c = attribute1;
            feedback.B2C_Attribute2__c = attribute2;
            feedback.B2C_Additional_Feedback__c =additional;
            if(matchedLogId!=null){
            feedback.B2C_Log_Id__c=matchedLogId;
            }
            insert feedback;
            result = 'success';
            return result;
        } else {
            if (feature == featureUpdateCase) {
                feedbackList = [SELECT Id, B2C_Messaging_Session__c, B2C_Component__c, B2C_Feature_Clicked__c 
                                FROM AI_Feedback__c 
                                WHERE B2C_Messaging_Session__c = :recId 
                                AND B2C_Component__c = :component 
                                AND B2C_Feature_Clicked__c = :featureRequest 
                                LIMIT 1];
            } else {
                feedbackList = [SELECT Id, B2C_Messaging_Session__c, B2C_Component__c, B2C_Feature_Clicked__c 
                                FROM AI_Feedback__c 
                                WHERE B2C_Messaging_Session__c = :recId 
                                AND B2C_Component__c = :component 
                                AND B2C_Feature_Clicked__c = :feature 
                                LIMIT 1];
            }

            if (feedbackList.isEmpty() && feature != featureUpdateCase) {
                AI_Feedback__c feedback = new AI_Feedback__c();
                feedback.B2C_Messaging_Session__c = recId;
                feedback.B2C_Case__c = ms.CaseId;
                feedback.B2C_Component__c = component;
                feedback.B2C_Feature_Clicked__c = feature;
                feedback.B2C_Attribute1__c = attribute1;
                feedback.B2C_Attribute2__c = attribute2;
                insert feedback;
                result = 'success';
                return result;
            } else {
                AI_Feedback__c feedback = new AI_Feedback__c();
                feedback.Id = feedbackList[0].Id;
                feedback.B2C_Component__c = component;
                feedback.B2C_Feature_Clicked__c = feature;
                feedback.B2C_Messaging_Session__c = recId;
                feedback.B2C_Case__c = ms.CaseId;
                if(feature!=featureLanguage){
                    feedback.B2C_Attribute1__c = attribute1;
                }
                feedback.B2C_Attribute2__c = attribute2;
                update feedback;
                result = 'success';
                return result;
            }
        }
    } catch (Exception e) {
        System.debug('error: ' + e.getMessage());
        throw new AuraHandledException(e.getMessage());
    }
}

    @AuraEnabled
    public static List<String> getOperationField(Id recId) {
    if (recId == null) {
        return null;
    }

    MessagingSession session = [
        SELECT Id, B2C_AI_Operations__c 
        FROM MessagingSession 
        WHERE Id = :recId 
        LIMIT 1
    ];

    if (session != null && String.isNotBlank(session.B2C_AI_Operations__c)) {
        List<String> selectedValues = session.B2C_AI_Operations__c.split(';');
        return selectedValues;
    }

    return null;
}
   
      @AuraEnabled
    public static String getAgentLastTranslatedMessage(Id recId) {
    if (recId == null) {
        return null;
    }

    MessagingSession session = [
        SELECT Id,  B2C_Agent_Translated_Messages__c
        FROM MessagingSession 
        WHERE Id = :recId 
        LIMIT 1
    ];

    if (session != null && String.isNotBlank(session.B2C_Agent_Translated_Messages__c)) {
        String selectedValues = session.B2C_Agent_Translated_Messages__c;
        return selectedValues;
    }

    return null;
}
   
    @AuraEnabled
public static String setAgentLastTranslatedMessage(Id recId, String agentLastMessage) {
    try {
        // Use FOR UPDATE to lock the record and prevent concurrent modifications
        List<MessagingSession> sessions = [
            SELECT Id, B2C_Agent_Translated_Messages__c
            FROM MessagingSession 
            WHERE Id = :recId 
            LIMIT 1
            FOR UPDATE
        ];

        if (sessions.isEmpty()) {
            return 'Session not found';
        }

        MessagingSession session = sessions[0];
        
        // Check if field is null or blank - first message (insert case)
        if (String.isBlank(session.B2C_Agent_Translated_Messages__c)) {
            session.B2C_Agent_Translated_Messages__c = agentLastMessage;
        } else {
            // Append subsequent messages with delimiter (append case)
            session.B2C_Agent_Translated_Messages__c = session.B2C_Agent_Translated_Messages__c + '{{' + agentLastMessage;
        }
        
        update session;
        return 'Success';
        
    } catch (Exception e) {
        System.debug('Error in setAgentLastTranslatedMessage: ' + e.getMessage());
        throw new AuraHandledException('Error saving translated message: ' + e.getMessage());
    }
}
    
   @AuraEnabled
    public static Map<String, String> getOwnerId(Id recId){
        try {
             MessagingSession ms = [SELECT Id, OwnerId, Owner.FirstName FROM MessagingSession WHERE Id = :recId LIMIT 1];
             Map<String, String> result = new Map<String, String>();
             result.put('OwnerId', ms.OwnerId);
             result.put('OwnerFirstName', ms.Owner.FirstName);
             return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    //Used for B2C_LogConversation LWC to check MS Owner
    @AuraEnabled
    public static string getOwnerName(Id recId){
        try {
             MessagingSession ms = [SELECT Id, Owner.Name FROM MessagingSession WHERE Id = :recId LIMIT 1];
             return ms.Owner.Name;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static string getStatus(Id recId){
        try {
             MessagingSession ms = [SELECT Id, status FROM MessagingSession WHERE Id = :recId LIMIT 1];
             return ms.status;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }



@AuraEnabled
   public static Map<String, String> getErrorMetadata(String agentLanguage,String operation) {
    Map<String, String> errorMap = new Map<String, String>();
    try {
        // Dynamically get all field names
        Map<String, Schema.SObjectField> fieldMap = B2C_Translation_Error__mdt.SObjectType.getDescribe().fields.getMap();
        List<String> fieldNames = new List<String>(fieldMap.keySet());
        String soql = 'SELECT ' + String.join(fieldNames, ',') +
                      ' FROM B2C_Translation_Error__mdt WHERE B2C_isActive__c = true and B2C_Operation__c=\'' + operation + '\'';
        system.debug('soql'+soql);
        List<B2C_Translation_Error__mdt> errorList = Database.query(soql);

        // Build the field name dynamically, e.g., 'B2C_Error_Description_Es__c'
        String langCode = String.isBlank(agentLanguage) ? 'En' : agentLanguage.capitalize();
        String fieldName = 'B2C_Error_Description_' + langCode + '__c';
        
        
        for (B2C_Translation_Error__mdt errorRecord : errorList) {
            String errorMsg;
            if (errorRecord.getSObjectType().getDescribe().fields.getMap().containsKey(fieldName)) {
                errorMsg = (String)errorRecord.get(fieldName);
            }
            // Fallback to English if the selected language is blank
            if (String.isBlank(errorMsg)) {
                errorMsg = errorRecord.B2C_Error_Description_En__c;
            }
            errorMap.put(errorRecord.ErrorCode__c, errorMsg);
        }
        System.debug('errorMap-->'+errorMap);
        return errorMap;
    } catch (Exception e) {
        throw new AuraHandledException('Error fetching Translation Error Metadata: ' + e.getMessage());
    }
}
     
    @AuraEnabled
    public static String getSystemErrorMetadata(String agentLanguage) {
     
           String errorDescription = '';
           List<B2C_Translation_Error__mdt> errorList = [SELECT Id, B2C_Error_Description_En__c,B2C_Operation__c,B2C_isActive__c,Country__c
                                                         FROM B2C_Translation_Error__mdt WHERE 
                                                         (B2C_isActive__c = true AND Country__c =:agentLanguage AND B2C_Operation__c='UC1') LIMIT 1];
           if (!errorList.isEmpty()) {
             errorDescription = errorList[0].B2C_Error_Description_En__c;
            }
           return errorDescription;
      }
    

    @AuraEnabled
    public static string languageTranslate(string requestBody,String namedCredential, String recordID,String operation){
       try{
        B2C_AI_Callout_Service util = new B2C_AI_Callout_Service();
        String response = util.makeCallout(requestBody, namedCredential, recordID,operation);
        system.debug('Response in Trans-->' + response);
        // Parse the response to extract translatedText.translation
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response);
        if (responseMap != null && responseMap.containsKey('translatedText')) {
            Map<String, Object> translatedTextMap = (Map<String, Object>) responseMap.get('translatedText');
            if (translatedTextMap != null && translatedTextMap.containsKey('translation')) {
                String agentLastMessage = (String) translatedTextMap.get('translation');
                
                // Call setAgentLastTranslatedMessage with recordID and translated text
               setAgentLastTranslatedMessage(recordID, agentLastMessage);
            }
        }
            return response;
       }catch (Exception e) {
        throw new AuraHandledException('Error in languageTranslate: ' + e.getMessage());
    }
       
        
    }

     @AuraEnabled(cacheable=true)
    public static List<B2C_Translation_Language__mdt> getLanguages() {
        return [SELECT ID, B2C_Language__c, B2C_language_code__c,B2C_Translation_Active__c  FROM B2C_Translation_Language__mdt where B2C_Translation_Active__c =true];
    }
    
    
   @AuraEnabled(cacheable=true)
    public static B2C_Translation_Language__mdt getDefaultLanguage(Id recId) {
    try {
        // Query the MessagingSession to get the EndUserLanguage
        MessagingSession ms = [
            SELECT Id, EndUserLanguage,MessagingEndUserId
            FROM MessagingSession 
            WHERE Id = :recId
        ];

      if (ms.EndUserLanguage != null) {
            // Query the metadata for the matching language code
            List<B2C_Translation_Language__mdt> languages = [
                SELECT ID, B2C_Language__c, B2C_language_code__c, B2C_API_Language_Code__c,B2C_User_Locale_Code__c,B2C_isActive__c
 
                FROM B2C_Translation_Language__mdt 
                WHERE B2C_language_code__c = :ms.EndUserLanguage and B2C_isActive__c=true
            ];

            if (!languages.isEmpty()) {
                System.debug('Default language found: ' + languages[0].B2C_Language__c);
                return languages[0];
            } else {
                System.debug('No matching language found in metadata for EndUserLanguage: ' + ms.EndUserLanguage);
            }
        }

        // Fallback to default language if no match is found
        List<B2C_Translation_Language__mdt> fallbackLanguages = [
            SELECT ID, B2C_Language__c, B2C_language_code__c, B2C_API_Language_Code__c ,B2C_isActive__c
            FROM B2C_Translation_Language__mdt 
            WHERE B2C_language_code__c = 'en_US' and B2C_isActive__c=true
        ];

        if (!fallbackLanguages.isEmpty()) {
            return fallbackLanguages[0];
        } else {
            System.debug('No fallback language found in metadata.');
            return null;
        }
    } catch (Exception e) {
        System.debug('Error in getDefaultLanguage: ' + e.getMessage());
        throw new AuraHandledException('Failed to fetch default language: ' + e.getMessage());
    }
}

    

    
//Setting Target Locale for agent and end user.
@AuraEnabled(cacheable=true)
public static B2C_Translation_Language__mdt getDefaultTargetLanguage(Id recId) {
   try {
       

        // Query the MessagingSession to get the EndUserLanguage
        MessagingSession ms = [
            SELECT Id, EndUserLanguage,MessagingEndUserId,OwnerId
            FROM MessagingSession 
            WHERE Id = :recId
        ];
         
        User msUser = [Select Id, B2C_AI_Language_Locale__c from User where ID=:ms.OwnerId];
        
       
      if (ms.EndUserLanguage != null) {
            // Query the metadata for the matching language code
            List<B2C_Translation_Language__mdt> languages = [
                SELECT ID,B2C_isActive__c, B2C_Language__c, B2C_language_code__c, B2C_API_Language_Code__c,B2C_User_Locale_Code__c
                FROM B2C_Translation_Language__mdt 
                WHERE B2C_User_Locale_Code__c = :msUser.B2C_AI_Language_Locale__c and B2C_isActive__c=true
            ];

            if (!languages.isEmpty()) {
                
                return languages[0];
            } else {
                System.debug('No matching language found in metadata for EndUserLanguage: ' + ms.EndUserLanguage);
            }
        }

        // Fallback to default language if no match is found
        List<B2C_Translation_Language__mdt> fallbackLanguages = [
            SELECT ID, B2C_Language__c, B2C_language_code__c, B2C_API_Language_Code__c ,B2C_isActive__c
            FROM B2C_Translation_Language__mdt 
            WHERE B2C_language_code__c = 'en_US' and B2C_isActive__c=true
        ];

        if (!fallbackLanguages.isEmpty()) {
            System.debug('Fallback language found: ' + fallbackLanguages[0].B2C_API_Language_Code__c);
            return fallbackLanguages[0];
        } else {
            System.debug('No fallback language found in metadata.');
            return null;
        }
    } catch (Exception e) {
        System.debug('Error in getDefaultLanguage: ' + e.getMessage());
        throw new AuraHandledException('Failed to fetch default language: ' + e.getMessage());
    }
}
 	@AuraEnabled(cacheable=true)
    public static String getAgentLanguage(Id recId) {
        
        String agentLocale = 'en-US';
        try {
            // First check if translation is being used via B2C_System_Message__c field
            MessagingSession session = [
                SELECT Id, B2C_System_Message__c, OwnerId
                FROM MessagingSession 
                WHERE Id = :recId 
                LIMIT 1
            ];
    		User usr = [Select ID, B2C_AI_Language_Locale__c,LanguageLocaleKey from User Where Id =: session.OwnerId];
            String userLanguageToCheck = null;
            String searchField = null;
    
            if (session.B2C_System_Message__c == true) {
                // Translation is used - check user's B2C_AI_Language_Locale__c
                userLanguageToCheck = usr.B2C_AI_Language_Locale__c;
                searchField = 'B2C_User_Locale_Code__c';
               
            } else {
                system.debug('Else');
                // Translation is not used - check user's Language field
                userLanguageToCheck = usr.LanguageLocaleKey;
                searchField = 'B2C_User_Locale_Code__c';
                
            }
            
            if (String.isNotBlank(userLanguageToCheck)) {
                // Query the metadata for the matching language code
                String queryString = 'SELECT ID, B2C_Language__c, B2C_language_code__c, B2C_API_Language_Code__c, B2C_User_Locale_Code__c, B2C_isActive__c ' +
                                   'FROM B2C_Translation_Language__mdt ' +
                                   'WHERE ' + searchField + ' = :userLanguageToCheck AND B2C_isActive__c = true ' +
                                   'LIMIT 1';
                
                List<B2C_Translation_Language__mdt> languages = Database.query(queryString);
                system.debug('languages'+languages);
    			if (!languages.isEmpty()) {
                    agentLocale = languages[0].B2C_API_Language_Code__c;
                    system.debug('agent'+agentLocale);
                    return agentLocale;
                } else {
                    system.debug('else agent'+agentLocale);
                    return agentLocale;
                }
              
            }
            system.debug('Nothing agentLocale'+agentLocale);
            return agentLocale;
    
        } catch (Exception ex) {
            system.debug('Catch'+ex.getMessage());
          return 'en-US'; // Hardcoded fallback on error
        }
   }
    
    @AuraEnabled(cacheable=true)
    public static Boolean getMismatch(Id recId) {
        
        try {
            // First check if translation is being used via B2C_System_Message__c field
            MessagingSession session = [
                SELECT Id, B2C_Langauge_Mismatch__c, OwnerId
                FROM MessagingSession 
                WHERE Id = :recId 
                LIMIT 1
            ];
            return session.B2C_Langauge_Mismatch__c;
        }
        catch(exception ex){
          system.debug('Catch'+ex.getMessage());
          return false;
        }
        }
   @AuraEnabled(cacheable=true)
    public static String get_AgentLanguage(Id recId) {
        
        String agentLocale = 'en-US';
        try {
            // First check if translation is being used via B2C_System_Message__c field
            MessagingSession session = [
                SELECT Id, B2C_Langauge_Mismatch__c, OwnerId
                FROM MessagingSession 
                WHERE Id = :recId 
                LIMIT 1
            ];
    		User usr = [Select ID, B2C_AI_Language_Locale__c,LanguageLocaleKey from User Where Id =: session.OwnerId];
            String userLanguageToCheck = null;
            String searchField = null;
    
            if (session.B2C_Langauge_Mismatch__c == true) {
                // Translation is used - check user's B2C_AI_Language_Locale__c
                userLanguageToCheck = usr.B2C_AI_Language_Locale__c;
                searchField = 'B2C_User_Locale_Code__c';
               
            } else {
                // Translation is not used - check user's Language field
                userLanguageToCheck = usr.LanguageLocaleKey;
                searchField = 'B2C_User_Locale_Code__c';
                
            }
            
            if (String.isNotBlank(userLanguageToCheck)) {
                // Query the metadata for the matching language code
                String queryString = 'SELECT ID, B2C_Language__c, B2C_language_code__c, B2C_API_Language_Code__c, B2C_User_Locale_Code__c, B2C_isActive__c ' +
                                   'FROM B2C_Translation_Language__mdt ' +
                                   'WHERE ' + searchField + ' = :userLanguageToCheck AND B2C_isActive__c = true ' +
                                   'LIMIT 1';
                
                List<B2C_Translation_Language__mdt> languages = Database.query(queryString);
    			if (!languages.isEmpty()) {
                    agentLocale = languages[0].B2C_API_Language_Code__c;
                    return agentLocale;
                } else {
                    return agentLocale;
                }
              
            }
            return agentLocale;
    
        } catch (Exception ex) {
            system.debug('Catch'+ex.getMessage());
          return 'en-US'; // Hardcoded fallback on error
        }
   }


    @AuraEnabled(cacheable=true)
    public static String getChatTranscript(String sessionId) {
        try {
            // Query the MessagingSession to get the associated MessagingUserId
            MessagingSession session = [
                SELECT MessagingEndUserId 
                FROM MessagingSession 
                WHERE Id = :sessionId 
                LIMIT 1
            ];

            if (session == null || session.MessagingEndUserId == null) {
                throw new AuraHandledException('No MessagingSession or MessagingUser found for the given sessionId.');
            }

            // Query the MessagingUser to get the chat transcript
            MessagingEndUser user = [
                SELECT Id, B2C_Translated_Chat_Transcript__c,B2C_Translated_Chat_Transcript2__c
                FROM MessagingEndUser 
                WHERE Id = :session.MessagingEndUserId 
                LIMIT 1
            ];
            
            // Merge both transcript fields into a single list
            List<Object> transcript = mergeTranscriptFields(user.B2C_Translated_Chat_Transcript__c, user.B2C_Translated_Chat_Transcript2__c);
            // Parse the B2C_Translated_Chat_Transcript__c field
            if(!transcript.isEmpty()){
            
            // Map the fields
            for (Object entryObj : transcript) {
                Map<String, Object> entry = (Map<String, Object>) entryObj;
                String author = (String) entry.get('a');
                String source = (String) entry.get('s');
          
                
      if (entry.containsKey('c')) {
        String rawContent = (String) entry.get('c');
        
        // Check if decoded content contains a hyperlink
        Boolean hasLinks = rawContent != null && rawContent.toLowerCase().contains('<a href=');
        entry.put('hasLinks', hasLinks);
    }
        if(source =='Bot' && (Author=='User'||Author=='Bot')){
            if(Author=='User'){
             entry.put('type', 'received');
             entry.put('class', classStyle);
             entry.put('msgClass', userString);

            }
            else {
                entry.put('type', 'system');
                entry.put('class', classStyleOutbound);
                entry.put('msgClass', botString);
        
            }
        
         }  
        else if (author == 'User') {
        entry.put('type', 'received');
        entry.put('class', classStyle);
        entry.put('msgClass', userString);

        } 
                
        else if (author == 'System' && source =='User') {
        entry.put('type', 'system');
        entry.put('class', classStyle);
        entry.put('msgClass',msgClass);
        } 
        else if (author == 'System' && source =='Agent') {
        entry.put('type', 'system');
        entry.put('class', classStyleOutbound);
        entry.put('msgClass', msgClass);
        } 
        else {
        entry.put('type', 'sent');
        entry.put('class', classStyleOutbound);
        entry.put('msgClass', agentString);
        }
        }
        
            return JSON.serialize(transcript);
            }
            else{
                return null;
            }
        } catch (Exception e) {
            throw new AuraHandledException('Failed to fetch chat transcript: ' + e.getMessage());
        }
    }
    
   @AuraEnabled
    public static String getChatTranscriptMessages(String sessionId) {
        try {
            // Query the MessagingSession to get the associated MessagingUserId
            MessagingSession session = [
                SELECT MessagingEndUserId 
                FROM MessagingSession 
                WHERE Id = :sessionId 
                LIMIT 1
            ];

            if (session == null || session.MessagingEndUserId == null) {
                throw new AuraHandledException('No MessagingSession or MessagingUser found for the given sessionId.');
            }

            // Query the MessagingUser to get the chat transcript
            MessagingEndUser user = [
                SELECT Id, B2C_Translated_Chat_Transcript__c,B2C_Translated_Chat_Transcript2__c
                FROM MessagingEndUser 
                WHERE Id = :session.MessagingEndUserId 
                LIMIT 1
            ];

			// Merge both transcript fields into a single list
            List<Object> transcript = mergeTranscriptFields(user.B2C_Translated_Chat_Transcript__c, user.B2C_Translated_Chat_Transcript2__c);
            // Parse the B2C_Translated_Chat_Transcript__c field
            if(!transcript.isEmpty()){
            
            // Map the fields
            for (Object entryObj : transcript) {
                Map<String, Object> entry = (Map<String, Object>) entryObj;
                String author = (String) entry.get('a');
                String source = (String) entry.get('s');
          
                
      if (entry.containsKey('c')) {
        String rawContent = (String) entry.get('c');
        
        // Check if decoded content contains a hyperlink
        Boolean hasLinks = rawContent != null && rawContent.toLowerCase().contains('<a href=');
        entry.put('hasLinks', hasLinks);
    }
        if(source =='Bot' && (Author=='User'||Author=='Bot')){
            if(Author=='User'){
             entry.put('type', 'received');
             entry.put('class', classStyle);
             entry.put('msgClass', userString);

            }
            else {
                entry.put('type', 'system');
                entry.put('class', classStyleOutbound);
                entry.put('msgClass', botString);
        
            }
        
         }  
        else if (author == 'User') {
        entry.put('type', 'received');
        entry.put('class', classStyle);
        entry.put('msgClass', userString);

        } 
                
        else if (author == 'System' && source =='User') {
        entry.put('type', 'system');
        entry.put('class', classStyle);
        entry.put('msgClass',msgClass);
        } 
        else if (author == 'System' && source =='Agent') {
        entry.put('type', 'system');
        entry.put('class', classStyleOutbound);
        entry.put('msgClass', msgClass);
        } 
        else {
        entry.put('type', 'sent');
        entry.put('class', classStyleOutbound);
        entry.put('msgClass', agentString);
        }
        }
            return JSON.serialize(transcript);
            }
            else{
                return null;
            }
        } catch (Exception e) {
            throw new AuraHandledException('Failed to fetch chat transcript: ' + e.getMessage());
        }
    }
    
    
   @AuraEnabled 
    public static List<String> getLastMessages(String sessionId) {
        try {
            // Query the MessagingSession record
            MessagingSession session = [
                SELECT B2C_Client_Original_Messages__c 
                FROM MessagingSession 
                WHERE Id = :sessionId 
                LIMIT 1
            ];

            if (session == null || String.isBlank(session.B2C_Client_Original_Messages__c)) {
                return new List<String>(); // Return an empty list if no messages are found
            }

            // Split the messages using the {} delimiter
            String messagesField = session.B2C_Client_Original_Messages__c;
            List<String> messages = new List<String>();
            for (String msg : messagesField.split('\\{\\{')) {
                if (String.isNotBlank(msg)) {
                messages.add(msg.trim()); // Trim any extra spaces
               }
            }
            


            // Get the number of messages to send from the custom label
            Integer numberOfMessagesToSend = Integer.valueOf(Label.B2C_set_client_messages);

            // Extract the last N messages manually
            List<String> lastMessages = new List<String>();
            Integer size = messages.size();
            for (Integer i = Math.max(0, size - numberOfMessagesToSend); i < size; i++) {
                lastMessages.add(messages[i]);
            }
            system.debug('Last Message returned-->'+lastMessages);
            return lastMessages;
            
        } catch (Exception e) {
            throw new AuraHandledException('Failed to fetch messages: ' + e.getMessage());
        }
    }
    
        

    @AuraEnabled
        public static String getAPILanguageCode(String languageCode) {
            try {
        // Query the metadata for the matching language code
            B2C_Translation_Language__mdt languageMetadata = [
            SELECT B2C_API_Language_Code__c,B2C_isActive__c
            FROM B2C_Translation_Language__mdt
            WHERE B2C_language_code__c = :languageCode and B2C_isActive__c=true
            LIMIT 1
            ];

        if (languageMetadata != null) {
            return languageMetadata.B2C_API_Language_Code__c;
        } else {
            throw new AuraHandledException('No matching language found for the provided language code.');
        }
    } catch (Exception e) {
        throw new AuraHandledException('Error fetching API language code: ' + e.getMessage());
    }
  }
    // Helper method to merge two JSON array transcript fields into a single list
  private static List<Object> mergeTranscriptFields(String transcript1, String transcript2) {
    List<Object> merged = new List<Object>();
    if (String.isNotBlank(transcript1)) {
        merged.addAll((List<Object>) JSON.deserializeUntyped(transcript1));
    }
    if (String.isNotBlank(transcript2)) {
        merged.addAll((List<Object>) JSON.deserializeUntyped(transcript2));
    }
    return merged;
}

}