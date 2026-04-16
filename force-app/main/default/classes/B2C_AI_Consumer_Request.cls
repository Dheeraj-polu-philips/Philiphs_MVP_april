/**
@Classname :       B2C_AI_Consumer_Request
@Description :     This class is written to build request for LWC component Request Summary Customer.
@Author:           Shrivatsa Sanjeev
**/
public with sharing class B2C_AI_Consumer_Request {
    public static String jsonResponse;
    @AuraEnabled
    public static String processConsumerRequest(String messagingSessionID,String operation){
        try {
            System.debug('processConsumerRequest called with messagingSessionId: ' + messagingSessionID);
            String activityTimestamp = String.valueOf(Datetime.now().getTime() / 1000);
            B2C_AI_Consumer_Request_Callout.ConsumerSummaryRequest request = buildConsumerRequestFromMessagingSession(messagingSessionId,activityTimestamp);

            B2C_AI_Consumer_Request_Callout.ConsumerSummaryResponse response = B2C_AI_Consumer_Request_Callout.processConsumerSummary(request, messagingSessionID,operation);
            // Convert response to JSON string for LWC
            jsonResponse = JSON.serialize(response);
            System.debug('Serialized Response for LWC Consumer Request: ' + jsonResponse);
             return jsonResponse;
        } catch (Exception e) {
            return 'Callout Failed: UC3 Consumer Summary'+e.getMessage();
        }
    }

    @AuraEnabled
    public static B2C_AI_Consumer_Request_Callout.ConsumerSummaryRequest buildConsumerRequestFromMessagingSession(String messagingSessionId, String activityTimestamp) {
        try {
            // Query MessagingSession with related Case data
         
            MessagingSession session = [
                SELECT Id, B2C_System_Message__c, ChannelType, CaseId, OwnerId,B2C_AI_Translated_Script__c,B2C_AI_Original_Transcript__c,
                       Owner.Name, Case.Case_Domain__c, Case.CaseNumber,EndUserLanguage,  
                       Case.B2C_Case_Summary_English__c, Case.B2C_Case_Summary__c, Case.Status
                FROM MessagingSession 
                WHERE Id = :messagingSessionId 
                LIMIT 1
            ];
            
            if (session == null) {
                throw new AuraHandledException('MessagingSession not found: ' + messagingSessionId);
            }
            
            B2C_AI_Consumer_Request_Callout.ConsumerSummaryRequest request = new B2C_AI_Consumer_Request_Callout.ConsumerSummaryRequest();
            
            // Set dialogue from original transcript
            request.dialogue = parseConversationData(session.B2C_AI_Original_Transcript__c);
            // Set customer locale from metadata lookup
            request.customerLocale = getCustomerLocaleFromMetadata(session.EndUserLanguage);
            // Set agent identifier
            request.agentIdentifier = session.Owner.Name;
            // Set communication channel
            request.communicationChannel = session.ChannelType;
            // Set activity timestamp
            request.activityTimestamp = String.valueOf(Datetime.now().getTime() / 1000);
            // Set case number
            request.caseNumber = session.Case.CaseNumber;
            // Set case status
            request.caseStatus = session.Case.Status;

            return request;
            
        } catch (QueryException qex) {
            System.debug('Query error in buildConsumerSummaryRequest: ' + qex.getMessage());
            throw new AuraHandledException('Database query failed: ' + qex.getMessage());
        } catch (Exception ex) {
            System.debug('Error in buildConsumerSummaryRequest: ' + ex.getMessage());
            throw new AuraHandledException('Failed to build Consumer Summary request: ' + ex.getMessage());
        }
    }

    /**
     * Gets customer locale from metadata based on EndUserLanguage
     * @param endUserLanguage The EndUserLanguage value from MessagingSession
     * @return String customer locale from metadata or fallback value
     */
    @TestVisible
    private static String getCustomerLocaleFromMetadata(String endUserLanguage) {
        try {
            if (String.isNotBlank(endUserLanguage)) {
                // Query the metadata for the matching language code
                List<B2C_Translation_Language__mdt> languages = [
                    SELECT Id, B2C_API_Language_Code__c, B2C_User_Locale_Code__c
                    FROM B2C_Translation_Language__mdt 
                    WHERE B2C_User_Locale_Code__c = :endUserLanguage 
                    AND B2C_isActive__c = true
                    LIMIT 1
                ];
                
                if (!languages.isEmpty()) {
                    String customerLocale = languages[0].B2C_API_Language_Code__c;
                    System.debug('Customer locale found from metadata: ' + customerLocale + ' for EndUserLanguage: ' + endUserLanguage);
                    return customerLocale;
                } else {
                    System.debug('No matching language found in metadata for EndUserLanguage: ' + endUserLanguage);
                }
            }
            
            // Fallback to default language if no match is found
            List<B2C_Translation_Language__mdt> fallbackLanguages = [
                SELECT Id, B2C_API_Language_Code__c
                FROM B2C_Translation_Language__mdt 
                WHERE B2C_language_code__c = 'en_US' 
                AND B2C_isActive__c = true
                LIMIT 1
            ];
            
            if (!fallbackLanguages.isEmpty()) {
                String fallbackLocale = fallbackLanguages[0].B2C_API_Language_Code__c;
               
                return fallbackLocale;
            } else {
                System.debug('No fallback language found in metadata. Using hardcoded fallback.');
                return 'en-US'; // Hardcoded fallback
            }
        } catch (Exception ex) {
            System.debug('Error getting customer locale from metadata: ' + ex.getMessage());
            return 'en-US'; // Hardcoded fallback on error
        }
    }
    
        /**
     * Parses conversation data from B2C_AI_Original_Transcript__c field
     * @param conversationData The JSON string from B2C_AI_Original_Transcript__c
     * @return List of dialogue entries for AI service
     */
    public static List<List<String>> parseConversationData(String conversationData) {
        List<List<String>> dialogue = new List<List<String>>();
        
        try {
            if (String.isBlank(conversationData)) {
                System.debug('Conversation data is empty');
                return dialogue;
            }
            
            // Parse the JSON array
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
                        
                        // Map speaker names to expected codes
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
      
    }