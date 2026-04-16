/**
 * @description Optimized handler for OutboundPartnerMessage__e platform events.
 * Transforms complex outbound messages into simplified OutboundChannelMessage__e events
 * for external middleware to consume for Zalo, KakaoTalk, Viber, and other BYOC channels.
 * 
 * OPTIMIZATIONS:
 * - Bulk SOQL query for channel type detection (1 query instead of N)
 * - Static caching to avoid duplicate queries in same transaction
 * - Reduced code duplication with helper methods
 * 
 * @date 2024
 * @author Salesforce B2C Team
 */
public class BYOCOutboundMessageHandlerOptimized {
    
    // Static cache to avoid duplicate channel queries in same transaction
    private static Map<String, String> channelTypeCache = new Map<String, String>();
    
    /**
     * @description Handle outbound partner messages by transforming and publishing simplified events
     * @param messages List of OutboundPartnerMessage__e platform events
     */
    public static void handleOutboundMessage(List<OutboundPartnerMessage__e> messages) {
        if (messages == null || messages.isEmpty()) {
            return;
        }
        
        // Step 1: Collect unique channel IDs and parse payloads
        Set<String> channelIds = new Set<String>();
        List<ParsedMessage> parsedMessages = new List<ParsedMessage>();
        
        for (OutboundPartnerMessage__e message : messages) {
            try {
                if (String.isBlank(message.Payload__c)) {
                    System.debug(LoggingLevel.WARN, 'Skipping message with empty payload');
                    continue;
                }
                
                Map<String, Object> payload = (Map<String, Object>) JSON.deserializeUntyped(message.Payload__c);
                
                // Filter: Only process "Message" entry types
                String entryType = extractNestedString(payload, new List<String>{'payload', 'entryType'});
                if (entryType != 'Message') {
                    System.debug(LoggingLevel.INFO, 'Ignoring non-message entry type: ' + entryType);
                    continue;
                }
                
                // Parse message data
                ParsedMessage parsed = new ParsedMessage();
                parsed.recipientId = extractNestedString(payload, new List<String>{'recipient', 'subject'});
                parsed.conversationIdentifier = (String) payload.get('conversationIdentifier');
                parsed.channelAddressIdentifier = (String) payload.get('channelAddressIdentifier');
                parsed.senderName = extractNestedString(payload, new List<String>{'payload', 'senderDisplayName'});
                parsed.messageText = extractNestedString(payload, new List<String>{
                    'payload', 'entryPayload', 'abstractMessage', 'staticContent', 'text'
                });
                parsed.attachments = extractAttachments(payload);
                
                parsedMessages.add(parsed);
                
                // Collect channel ID for bulk query
                if (String.isNotBlank(parsed.channelAddressIdentifier)) {
                    channelIds.add(parsed.channelAddressIdentifier);
                }
                
            } catch (Exception e) {
                System.debug(LoggingLevel.ERROR, 'Error parsing message: ' + e.getMessage());
            }
        }
        
        if (parsedMessages.isEmpty()) {
            return;
        }
        
        // Step 2: Bulk query channel types (ONE query for all unique channels)
        bulkLoadChannelTypes(channelIds);
        
        // Step 3: Bulk query User Key and Sender Key for all conversations
        Map<String, UserSenderKeys> userSenderKeysMap = bulkLoadUserSenderKeys(parsedMessages);
        
        // Step 4: Build and publish events
        List<OutboundChannelMessage__e> eventsToPublish = new List<OutboundChannelMessage__e>();
        
        for (ParsedMessage parsed : parsedMessages) {
            try {
                // Get channel type from cache
                String channelType = getChannelTypeFromCache(parsed.channelAddressIdentifier);
                
                if (String.isBlank(channelType) || channelType == 'Unknown') {
                    System.debug(LoggingLevel.WARN, 'Skipping message with unknown channel: ' + parsed.channelAddressIdentifier);
                    continue;
                }
                
                // Get User Key and Sender Key from bulk query results
                UserSenderKeys keys = userSenderKeysMap.get(parsed.conversationIdentifier);
                String userKey = (keys != null && String.isNotBlank(keys.userKey)) ? keys.userKey : parsed.recipientId;
                String senderKey = (keys != null) ? keys.senderKey : null;
                
                // Determine message type
                String messageType = (!parsed.attachments.isEmpty()) ? 'Attachment' : 'Text';
                
                // Build simplified payload with User Key and Sender Key
                Map<String, Object> simplifiedPayload = new Map<String, Object>{
                    'recipientId' => parsed.recipientId,
                    'conversationIdentifier' => parsed.conversationIdentifier,
                    'senderName' => parsed.senderName,
                    'messageType' => messageType,
                    'text' => parsed.messageText,
                    'attachments' => parsed.attachments
                };
                
                // Add User Key (user_key for KakaoTalk, user_id_by_app for Zalo)
                if (String.isNotBlank(userKey)) {
                    simplifiedPayload.put('userKey', userKey);
                }
                
                // Add Sender Key (sender_key for KakaoTalk, oa_id for Zalo)
                if (String.isNotBlank(senderKey)) {
                    simplifiedPayload.put('senderKey', senderKey);
                }
                
                // Create platform event
                OutboundChannelMessage__e evt = new OutboundChannelMessage__e(
                    ChannelType__c = channelType,
                    Payload__c = JSON.serialize(simplifiedPayload),
                    ConversationId__c = parsed.conversationIdentifier,
                    ChannelAddressIdentifier__c = parsed.channelAddressIdentifier,
                    UserKey__c = userKey,
                    SenderKey__c = senderKey
                );
                
                eventsToPublish.add(evt);
                
                System.debug(LoggingLevel.INFO, 'Prepared event for channel: ' + channelType + 
                           ', Conversation: ' + parsed.conversationIdentifier);
                
            } catch (Exception e) {
                System.debug(LoggingLevel.ERROR, 'Error building event: ' + e.getMessage());
            }
        }
        
        // Step 4: Publish all events at once
        publishEvents(eventsToPublish);
    }
    
    /**
     * @description Bulk load channel types for all unique channel IDs
     * @param channelIds Set of unique MessagingChannel IDs
     */
    private static void bulkLoadChannelTypes(Set<String> channelIds) {
        if (channelIds.isEmpty()) {
            return;
        }
        
        // Remove already cached IDs
        Set<String> idsToQuery = new Set<String>();
        for (String channelId : channelIds) {
            if (!channelTypeCache.containsKey(channelId)) {
                idsToQuery.add(channelId);
            }
        }
        
        if (idsToQuery.isEmpty()) {
            return; // All channels already cached
        }
        
        try {
            // Single bulk query for all channels
            // Note: channelAddressIdentifier can be either:
            //   - Salesforce Record Id (18-char) for agent messages
            //   - MessagingPlatformKey (UUID) for bot messages
            // Query both fields to handle both scenarios
            for (MessagingChannel channel : [
                SELECT Id, MessagingPlatformKey, DeveloperName 
                FROM MessagingChannel 
                WHERE (Id IN :idsToQuery OR MessagingPlatformKey IN :idsToQuery) 
                AND IsActive = true
            ]) {
                // Cache by BOTH Id and MessagingPlatformKey to support both agent and bot messages
                channelTypeCache.put(channel.Id, channel.DeveloperName);
                channelTypeCache.put(channel.MessagingPlatformKey, channel.DeveloperName);
            }
            
            System.debug(LoggingLevel.INFO, 'Loaded ' + idsToQuery.size() + ' channel types in bulk query');
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error bulk loading channel types: ' + e.getMessage());
        }
    }
    
    /**
     * @description Get channel type from cache
     * @param channelId The MessagingChannel ID
     * @return String The channel type or 'Unknown'
     */
    private static String getChannelTypeFromCache(String channelId) {
        if (String.isBlank(channelId)) {
            return 'Unknown';
        }
        return channelTypeCache.containsKey(channelId) ? channelTypeCache.get(channelId) : 'Unknown';
    }
    
    /**
     * @description Bulk load User Key and Sender Key for all conversations
     * @param parsedMessages List of parsed messages with conversationIdentifiers
     * @return Map<String, UserSenderKeys> Map of conversationIdentifier -> (userKey, senderKey)
     */
    private static Map<String, UserSenderKeys> bulkLoadUserSenderKeys(List<ParsedMessage> parsedMessages) {
        Map<String, UserSenderKeys> resultMap = new Map<String, UserSenderKeys>();
        
        if (parsedMessages == null || parsedMessages.isEmpty()) {
            return resultMap;
        }
        
        // Collect unique conversationIdentifiers
        Set<String> conversationIdentifiers = new Set<String>();
        for (ParsedMessage parsed : parsedMessages) {
            if (String.isNotBlank(parsed.conversationIdentifier)) {
                conversationIdentifiers.add(parsed.conversationIdentifier);
            }
        }
        
        if (conversationIdentifiers.isEmpty()) {
            return resultMap;
        }
        
        try {
            // Step 1: Query Conversation by ConversationIdentifier to get Conversation.Id
            Map<String, Id> conversationIdMap = new Map<String, Id>();
            for (Conversation conv : [
                SELECT Id, ConversationIdentifier
                FROM Conversation
                WHERE ConversationIdentifier IN :conversationIdentifiers
            ]) {
                conversationIdMap.put(conv.ConversationIdentifier, conv.Id);
            }
            
            if (conversationIdMap.isEmpty()) {
                System.debug(LoggingLevel.WARN, 'No Conversations found for identifiers: ' + conversationIdentifiers);
                return resultMap;
            }
            
            // Step 2: Query MessagingSession by ConversationId to get Business_Account_Key__c and MessagingEndUserId
            Set<Id> conversationIds = new Set<Id>(conversationIdMap.values());
            Map<Id, MessagingSession> conversationToSessionMap = new Map<Id, MessagingSession>();
            for (MessagingSession session : [
                SELECT Id, Business_Account_Key__c, MessagingEndUserId, ConversationId
                FROM MessagingSession
                WHERE ConversationId IN :conversationIds
                ORDER BY CreatedDate DESC
            ]) {
                // Use the most recent session for each conversation
                if (!conversationToSessionMap.containsKey(session.ConversationId)) {
                    conversationToSessionMap.put(session.ConversationId, session);
                }
            }
            
            if (conversationToSessionMap.isEmpty()) {
                System.debug(LoggingLevel.WARN, 'No MessagingSessions found for conversations: ' + conversationIds);
                return resultMap;
            }
            
            // Step 3: Collect MessagingEndUser IDs
            Set<Id> endUserIds = new Set<Id>();
            for (MessagingSession session : conversationToSessionMap.values()) {
                if (session.MessagingEndUserId != null) {
                    endUserIds.add(session.MessagingEndUserId);
                }
            }
            
            // Step 4: Query MessagingEndUser to get MessagingPlatformKey (User Key)
            Map<Id, String> endUserToUserKeyMap = new Map<Id, String>();
            if (!endUserIds.isEmpty()) {
                for (MessagingEndUser endUser : [
                    SELECT Id, MessagingPlatformKey
                    FROM MessagingEndUser
                    WHERE Id IN :endUserIds
                ]) {
                    if (String.isNotBlank(endUser.MessagingPlatformKey)) {
                        endUserToUserKeyMap.put(endUser.Id, endUser.MessagingPlatformKey);
                    }
                }
            }
            
            // Step 5: Build result map
            for (String conversationIdentifier : conversationIdentifiers) {
                // Get Conversation.Id from conversationIdentifier
                Id conversationId = conversationIdMap.get(conversationIdentifier);
                if (conversationId == null) {
                    continue;
                }
                
                // Get MessagingSession from Conversation.Id
                MessagingSession session = conversationToSessionMap.get(conversationId);
                if (session == null) {
                    continue;
                }
                
                UserSenderKeys keys = new UserSenderKeys();
                
                // Get User Key from MessagingEndUser
                if (session.MessagingEndUserId != null) {
                    keys.userKey = endUserToUserKeyMap.get(session.MessagingEndUserId);
                }
                
                // Get Sender Key from MessagingSession.Business_Account_Key__c
                keys.senderKey = session.Business_Account_Key__c;
                
                resultMap.put(conversationIdentifier, keys);
            }
            
            System.debug(LoggingLevel.INFO, 'Loaded User/Sender keys for ' + resultMap.size() + ' conversations');
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error bulk loading User/Sender keys: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Stack trace: ' + e.getStackTraceString());
        }
        
        return resultMap;
    }
    
    /**
     * @description Publish OutboundChannelMessage__e events with error handling
     * @param eventsToPublish List of events to publish
     */
    private static void publishEvents(List<OutboundChannelMessage__e> eventsToPublish) {
        if (eventsToPublish.isEmpty()) {
            return;
        }
        
        List<Database.SaveResult> results = EventBus.publish(eventsToPublish);
        
        for (Integer i = 0; i < results.size(); i++) {
            if (results[i].isSuccess()) {
                System.debug(LoggingLevel.INFO, 'Successfully published event for channel: ' + 
                           eventsToPublish[i].ChannelType__c);
            } else {
                for (Database.Error error : results[i].getErrors()) {
                    System.debug(LoggingLevel.ERROR, 'Error publishing event: ' + error.getMessage());
                }
            }
        }
    }
    
    /**
     * @description Extract nested string value from JSON payload using key path
     * @param payload The JSON payload map
     * @param keys List of keys representing the path (e.g., ['payload', 'senderDisplayName'])
     * @return String The extracted value or empty string
     */
    private static String extractNestedString(Map<String, Object> payload, List<String> keys) {
        try {
            Object current = payload;
            for (String key : keys) {
                if (current instanceof Map<String, Object>) {
                    Map<String, Object> currentMap = (Map<String, Object>) current;
                    if (currentMap.containsKey(key)) {
                        current = currentMap.get(key);
                    } else {
                        return '';
                    }
                } else {
                    return '';
                }
            }
            return current != null ? String.valueOf(current) : '';
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error extracting nested value: ' + e.getMessage());
            return '';
        }
    }
    
    /**
     * @description Extract attachments from payload
     * @param payload The parsed JSON payload
     * @return List<Map<String, String>> List of attachment objects
     */
    private static List<Map<String, String>> extractAttachments(Map<String, Object> payload) {
        List<Map<String, String>> attachments = new List<Map<String, String>>();
        
        try {
            Object attachmentListObj = getNestedValue(payload, new List<String>{
                'payload', 'entryPayload', 'abstractMessage', 'staticContent', 'attachments'
            });
            
            if (attachmentListObj instanceof List<Object>) {
                List<Object> attachmentList = (List<Object>) attachmentListObj;
                
                for (Object attachmentObj : attachmentList) {
                    if (attachmentObj instanceof Map<String, Object>) {
                        Map<String, Object> attachment = (Map<String, Object>) attachmentObj;
                        
                        Map<String, String> simplified = new Map<String, String>();
                        if (attachment.containsKey('name')) {
                            simplified.put('name', (String) attachment.get('name'));
                        }
                        if (attachment.containsKey('mimeType')) {
                            simplified.put('mimeType', (String) attachment.get('mimeType'));
                        }
                        if (attachment.containsKey('url')) {
                            simplified.put('url', (String) attachment.get('url'));
                        }
                        
                        if (!simplified.isEmpty()) {
                            attachments.add(simplified);
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error extracting attachments: ' + e.getMessage());
        }
        
        return attachments;
    }
    
    /**
     * @description Get nested value from map (generic helper)
     * @param payload The map to traverse
     * @param keys List of keys representing the path
     * @return Object The value at the path or null
     */
    private static Object getNestedValue(Map<String, Object> payload, List<String> keys) {
        Object current = payload;
        for (String key : keys) {
            if (current instanceof Map<String, Object>) {
                Map<String, Object> currentMap = (Map<String, Object>) current;
                if (currentMap.containsKey(key)) {
                    current = currentMap.get(key);
                } else {
                    return null;
                }
            } else {
                return null;
            }
        }
        return current;
    }
    
    /**
     * @description Inner class to hold parsed message data
     */
    private class ParsedMessage {
        String recipientId;
        String conversationIdentifier;
        String channelAddressIdentifier;
        String senderName;
        String messageText;
        List<Map<String, String>> attachments = new List<Map<String, String>>();
    }
    
    /**
     * @description Inner class to hold User Key and Sender Key
     */
    private class UserSenderKeys {
        String userKey;      // user_key (KakaoTalk) or user_id_by_app (Zalo)
        String senderKey;    // sender_key (KakaoTalk) or oa_id (Zalo)
    }
}