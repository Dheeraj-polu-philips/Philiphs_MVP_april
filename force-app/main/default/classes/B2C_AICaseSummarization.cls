/**
@Class Name:       B2C_AICaseSummarization 
@Description :     To make build request for request case summary
@Author:           Shrivatsa Sanjeev
**/
public with sharing class B2C_AICaseSummarization {    
    /**
     * Main method to process AI case summarization from MessagingSession
     * @param messagingSessionId The ID of the MessagingSession record
     * @return String JSON response from AI service
     */
    @AuraEnabled
    public static String processMessagingSessionAI(
        String messagingSessionId, String operation
    ) {
        try {
         
           // Generate current timestamp in Unix epoch format
            String activityTimestamp = String.valueOf(Datetime.now().getTime() / 1000);
            
            // Build the AI request from MessagingSession data
            B2C_AICaseSummarizationService_Callout.CaseSummarizationRequest request = 
                buildAIRequestFromMessagingSession(messagingSessionId, activityTimestamp);
            
            System.debug('AI Request built successfully');
            
            // Process the request using the existing callout service
            B2C_AICaseSummarizationService_Callout.CaseSummarizationResponse response = 
                B2C_AICaseSummarizationService_Callout.processCaseSummarization(request,messagingSessionId,operation);
            
            System.debug('AI Response received: ' + response);
            
            // Convert response to JSON string for LWC
            String jsonResponse = JSON.serialize(response);
            System.debug('Serialized Response for LWC: ' + jsonResponse);
            return jsonResponse;
        } catch (Exception ex) {
            return 'Callout Failed: UC3-Case Summerization'+ex.getMessage();
           
        }
    }
    
    /**
     * Builds AI request from MessagingSession and related data
     * @param messagingSessionId The MessagingSession ID
     * @param activityTimestamp The activity timestamp from LWC
     * @return Complete CaseSummarizationRequest ready for AI service
     */
    @AuraEnabled
    public static B2C_AICaseSummarizationService_Callout.CaseSummarizationRequest buildAIRequestFromMessagingSession(
        String messagingSessionId, 
        String activityTimestamp
    ) {
        try {   
            // Query MessagingSession with related Case data
            MessagingSession session = [
                SELECT Id, B2C_System_Message__c, ChannelType, CaseId, OwnerId,B2C_AI_Translated_Script__c,B2C_AI_Original_Transcript__c,
                       Owner.Name, Case.Case_Domain__c, Case.CaseNumber,
                       Case.B2C_Case_Summary_English__c, Case.B2C_Case_Summary__c, Case.B2C_Summary_Agent__r.B2C_AI_Language_Locale__c, Case.Description
                FROM MessagingSession 
                WHERE Id = :messagingSessionId 
                LIMIT 1
            ];
            
            if (session == null) {
                throw new AuraHandledException('MessagingSession not found: ' + messagingSessionId);
            }
            
            if (session.CaseId == null) {
                throw new AuraHandledException('No Case associated with MessagingSession: ' + messagingSessionId);
            }
            // Query User object for basic information
            User sessionOwner = [
                SELECT Id, Name, B2C_AI_Language_Locale__c,LanguageLocaleKey FROM User 
                WHERE Id = :session.OwnerId 
                LIMIT 1
            ];
            
            if (sessionOwner == null) {
                throw new AuraHandledException('User not found for MessagingSession owner: ' + session.OwnerId);
            }
            // Get agent locale from metadata based on user's B2C_AI_Language_Locale__c
            String customerLocale = getuserLocaleFromMetadata(messagingSessionId);
            String agentLocale = getAgentLocaleFromMetadata(messagingSessionId, sessionOwner);
            // Create the AI request
            B2C_AICaseSummarizationService_Callout.CaseSummarizationRequest request =
                new B2C_AICaseSummarizationService_Callout.CaseSummarizationRequest();
            // Determine which conversation data to use based on B2C_System_Message__c
        	String conversationData;
        if (session.B2C_System_Message__c == true) {
            // Translation is enabled - use translated script
            conversationData = session.B2C_AI_Translated_Script__c;
        } else {
            // Translation is disabled - use original transcript
            conversationData = session.B2C_AI_Original_Transcript__c;
        }
         	// Set dialogue from conversation data
            request.dialogue = parseConversationData(conversationData);
            // Set agent and system information
            request.agentLocale = agentLocale;
            request.customerLocale=customerLocale;
            request.agentIdentifier = sessionOwner.Name;
            request.communicationChannel = session.ChannelType;
            request.activityTimestamp = activityTimestamp;
            // Configure summarization request
            request.summarizationRequest = new B2C_AICaseSummarizationService_Callout.SummarizationRequest();
            request.summarizationRequest.baseLocale = 'en-US';
            request.summarizationRequest.previousSummary = new B2C_AICaseSummarizationService_Callout.PreviousSummary();
            // Populate previous summary fields from existing Case values
            request.summarizationRequest.previousSummary.summaryInBaseLocale =
                session.Case.B2C_Case_Summary_English__c != null ? session.Case.B2C_Case_Summary_English__c : '';
            request.summarizationRequest.previousSummary.summaryInAgentLocale =
                session.Case.B2C_Case_Summary__c != null ? session.Case.B2C_Case_Summary__c : '';
            request.summarizationRequest.previousSummary.agentLocale = agentLocale;
             request.summarizationRequest.previousSummary.caseDescription =
                session.Case.Description != null ? session.Case.Description : '';
            // Fetch case record for comments and categorization
            Case caseRec = [SELECT Case_Domain__c, Type, B2C_Case_Issue__c, Case_Reason__c, Case_Action_Resolution__c, 
                            B2C_Product_Category__c, B2C_Product_Case_Reason__c,B2C_Summary_Date__c
                           FROM Case WHERE Id = :session.CaseId LIMIT 1];
            // Aggregate case comments into agentNotes
            List<CaseComment> caseComments = [SELECT CommentBody,CreatedDate FROM CaseComment WHERE ParentId = :session.CaseId ORDER BY CreatedDate ASC];
            String notes = '';
            if (!caseComments.isEmpty()) {
    if (caseRec.B2C_Summary_Date__c != null) {
        // Check if any comment was created after SummaryDate
        Boolean hasCommentsAfterSummary = false;
        for (CaseComment cc : caseComments) {
            if (cc.CreatedDate > caseRec.B2C_Summary_Date__c) {
                hasCommentsAfterSummary = true;
                break;
            }
        }
        if (hasCommentsAfterSummary) {
            // Send only the first comment
            notes = caseComments[0].CommentBody + '\n';
            System.debug('Using first comment only due to comments after SummaryDate');
        } else {
            // Send all comments
            for (CaseComment cc : caseComments) {
                notes += cc.CommentBody + '\n';
            }
         }
        } else {
        // SummaryDate is null, send all comments
            for (CaseComment cc : caseComments) {
            notes += cc.CommentBody + '\n';
            }
        }
    } else {
            System.debug('No case comments found');
    }
        request.summarizationRequest.agentNotes = notes;
           // Configure categorization request with previous categorization details
            request.categorizationRequest = new B2C_AICaseSummarizationService_Callout.CategorizationRequest();
            request.categorizationRequest.previousCategorization = new B2C_AICaseSummarizationService_Callout.PreviousCategorization();
            String domain = (caseRec.Case_Domain__c == 'CARE') ? 'Product Support' : caseRec.Case_Domain__c;
            request.categorizationRequest.previousCategorization.caseDomain = domain;
            request.categorizationRequest.previousCategorization.caseType = caseRec.Type;
            request.categorizationRequest.previousCategorization.caseIssue = caseRec.B2C_Case_Issue__c;
            request.categorizationRequest.previousCategorization.caseReason = caseRec.Case_Reason__c;
            request.categorizationRequest.previousCategorization.caseActionResolution = caseRec.Case_Action_Resolution__c;
            request.categorizationRequest.previousCategorization.productCategory = caseRec.B2C_Product_Category__c;
            request.categorizationRequest.previousCategorization.productCaseReason = caseRec.B2C_Product_Case_Reason__c;
            return request;
        } catch (QueryException qex) {
            System.debug('Query error in buildAIRequestFromMessagingSession: ' + qex.getMessage());
            throw new AuraHandledException('Database query failed: ' + qex.getMessage());
        } catch (Exception ex) {
            System.debug('Error in buildAIRequestFromMessagingSession: ' + ex.getMessage());
            throw new AuraHandledException('Failed to build AI request: ' + ex.getMessage());
        }
    }
    
    /**
     * Parses conversation data from B2C_ConversationListener1__c field
     * Input format: [["A","hello yeppa"],["U","I have an issue abc"],["A","let me know the issue"]]
     * Output format: Same format for AI service dialogue
     * @param conversationData The JSON string from B2C_ConversationListener1__c
     * @return List of dialogue entries for AI service
     */
    @TestVisible
    private static List<List<String>> parseConversationData(String conversationData) {
        List<List<String>> dialogue = new List<List<String>>();
        
        try {
            if (String.isBlank(conversationData)) {
               return dialogue;
            }
            // Parse the JSON array - JSON.deserializeUntyped returns List<Object>
            List<Object> conversationEntries = (List<Object>) JSON.deserializeUntyped(conversationData);
            
            if (conversationEntries == null || conversationEntries.isEmpty()) {
                System.debug('No conversation entries found');
                return dialogue;
            }
            
            // Convert each conversation entry to dialogue format
        for (Object entryObj : conversationEntries) {
            if (entryObj instanceof Map<String, Object>) {
                // New format: {"a":"User","c":"message"}
                Map<String, Object> entry = (Map<String, Object>) entryObj;
                if (entry.containsKey('a') && entry.containsKey('c')) {
                    String speaker = String.valueOf(entry.get('a')).trim();
                    String message = String.valueOf(entry.get('c')).trim();
                    
                    // Map speaker names to expected codes
                    String speakerCode = mapSpeakerToCode(speaker);
                    dialogue.add(new List<String>{speakerCode, message});
                }
            } else if (entryObj instanceof List<Object>) {
                // Old format: ["A","message"] or ["U","message"]
                List<Object> entry = (List<Object>) entryObj;
                if (entry != null && entry.size() >= 2) {
                    String speaker = String.valueOf(entry[0]).trim();
                    String message = String.valueOf(entry[1]).trim();
                    
                    // Map speaker names to expected codes (in case old format has full names)
                    String speakerCode = mapSpeakerToCode(speaker);
                    dialogue.add(new List<String>{speakerCode, message});
                }
            }
        }
        
        System.debug('Parsed ' + dialogue.size() + ' dialogue entries from conversation data');
        return dialogue;
            
        } catch (JSONException jsonEx) {
            System.debug('JSON parsing error: ' + jsonEx.getMessage());
            throw new AuraHandledException('Invalid conversation data format: ' + jsonEx.getMessage());
        } catch (Exception ex) {
            System.debug('Error parsing conversation data: ' + ex.getMessage());
            throw new AuraHandledException('Failed to parse conversation data: ' + ex.getMessage());
        }
    }
    
    
    /**
 * Maps speaker names to expected speaker codes for AI service
 * @param speaker The speaker name from conversation data
 * @return String speaker code ('A', 'U', or 'B')
 */
@TestVisible
private static String mapSpeakerToCode(String speaker) {
    if (String.isBlank(speaker)) {
        return 'U'; // Default to User if blank
    }
    
    String speakerLower = speaker.toLowerCase().trim();
    
    // Map various speaker names to codes
    if (speakerLower.contains('agent') || speakerLower.equals('a')) {
        return 'A'; // Agent
    } else if (speakerLower.contains('user') || speakerLower.contains('customer') || 
               speakerLower.contains('client') || speakerLower.equals('u')) {
        return 'U'; // User
    } else if (speakerLower.contains('bot') || speakerLower.contains('system') || 
               speakerLower.equals('b')) {
        return 'B'; // Bot
    } else {
        // If we can't determine the speaker type, default to User
        System.debug('Unknown speaker type: ' + speaker + ', defaulting to User (U)');
        return 'U';
    }
}

    /**
     * Helper method to get agent locale from metadata based on user's B2C_AI_Language_Locale__c
     * @param userAILanguageLocale The user's B2C_AI_Language_Locale__c value
     * @return String agent locale from metadata or fallback value
     */
    @TestVisible
    private static String getAgentLocaleFromMetadata(String messagingSessionId, User sessionOwner) {
        try {
            // First check if translation is being used via B2C_System_Message__c field
            MessagingSession session = [
                SELECT Id, B2C_System_Message__c
                FROM MessagingSession 
                WHERE Id = :messagingSessionId 
                LIMIT 1
            ];
    
            String userLanguageToCheck = null;
            String searchField = null;
    
            if (session.B2C_System_Message__c == true) {
                // Translation is used - check user's B2C_AI_Language_Locale__c
                userLanguageToCheck = sessionOwner.B2C_AI_Language_Locale__c;
                searchField = 'B2C_User_Locale_Code__c';
               
            } else {
                // Translation is not used - check user's Language field
                userLanguageToCheck = sessionOwner.LanguageLocaleKey;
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
                    String agentLocale = languages[0].B2C_API_Language_Code__c;
                    
                    return agentLocale;
                } else {
                    System.debug('No matching language found in metadata for user language: ' + userLanguageToCheck);
                }
            }
    
            // Fallback to default language if no match is found
            List<B2C_Translation_Language__mdt> fallbackLanguages = [
                SELECT ID, B2C_Language__c, B2C_language_code__c, B2C_API_Language_Code__c, B2C_isActive__c
                FROM B2C_Translation_Language__mdt 
                WHERE B2C_language_code__c = 'en_US' AND B2C_isActive__c = true
                LIMIT 1
            ];
    
            if (!fallbackLanguages.isEmpty()) {
                String fallbackLocale = fallbackLanguages[0].B2C_API_Language_Code__c;
               
                return fallbackLocale;
            } else {
               
                return 'en-US'; // Hardcoded fallback
            }
        } catch (Exception ex) {
            
            return 'en-US'; // Hardcoded fallback on error
        }
}
  
public static String getuserLocaleFromMetadata(String messagingSessionId) {
    try {
        // Query the MessagingSession to get the EndUserLanguage
        MessagingSession ms = [
            SELECT Id, EndUserLanguage,MessagingEndUserId
            FROM MessagingSession 
            WHERE Id = :messagingSessionId
        ];

      if (ms.EndUserLanguage != null) {
            // Query the metadata for the matching language code
            List<B2C_Translation_Language__mdt> languages = [
                SELECT ID, B2C_Language__c, B2C_language_code__c, B2C_API_Language_Code__c,B2C_User_Locale_Code__c,B2C_isActive__c
 
                FROM B2C_Translation_Language__mdt 
                WHERE B2C_language_code__c = :ms.EndUserLanguage and B2C_isActive__c=true
            ];

            if (!languages.isEmpty()) {
                System.debug('Default language found: ' + languages[0].B2C_API_Language_Code__c);
                return languages[0].B2C_API_Language_Code__c;
            } else {
                return 'en-US';
            }
        }

        // Fallback to default language if no match is found
        List<B2C_Translation_Language__mdt> fallbackLanguages = [
            SELECT ID, B2C_Language__c, B2C_language_code__c, B2C_API_Language_Code__c ,B2C_isActive__c
            FROM B2C_Translation_Language__mdt 
            WHERE B2C_language_code__c = 'en_US' and B2C_isActive__c=true
        ];

        if (!fallbackLanguages.isEmpty()) {
             String fallbackLocale = fallbackLanguages[0].B2C_API_Language_Code__c;
             return fallbackLocale;
        } else {
            System.debug('No fallback language found in metadata.');
            return 'en-US';
        }
    } catch (Exception e) {
        System.debug('Error in getDefaultLanguage: ' + e.getMessage());
        throw new AuraHandledException('Failed to fetch default language: ' + e.getMessage());
    }
}
}