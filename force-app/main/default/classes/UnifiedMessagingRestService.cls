/**
 * @description Unified REST service for inbound messages from Zalo, KakaoTalk, and future channels
 * Single API endpoint for ITAAP to call without needing to decide which Salesforce service to use
 * Endpoint: /services/apexrest/BYOCMessaging
 * Authentication: OAuth 2.0
 * @date 2024
 * Created by Naveen Singhal
 */
@RestResource(urlMapping='/BYOCMessaging/*')
global with sharing class UnifiedMessagingRestService {
    
    @HttpPost
    global static void handleIncomingMessage() {
        String interactionEventId = null;
        String messageId = null;
        String channelType = null;
        
        try {
            // Get the request body
            String requestBody = RestContext.request.requestBody.toString();
            System.debug(LoggingLevel.INFO, 'Received unified messaging API payload: ' + requestBody);
            
            // Parse JSON payload
            Map<String, Object> payload = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
            
            // Detect channel type from payload structure
            channelType = detectChannelType(payload);
            System.debug(LoggingLevel.INFO, 'Detected channel type: ' + channelType);
            
            if (channelType == 'Unknown') {
                // Return error response for unsupported channel
                RestContext.response.statusCode = 400;
                RestContext.response.responseBody = Blob.valueOf(JSON.serialize(new Map<String, String>{
                    'status' => 'error',
                    'error' => 'Unsupported channel type or invalid payload structure'
                }));
                return;
            }
            
            // Parse and route message to appropriate processor
            UnifiedWebhookHandler.UnifiedMessageWrapper messageData = parseAndRouteMessage(payload, channelType);
            
            if (messageData != null) {
                messageId = messageData.messageId;
                
                // Call Interaction Service API with unified format
                interactionEventId = callInteractionServiceAPI(messageData);
                
                // Return success response
                RestContext.response.statusCode = 200;
                RestContext.response.responseBody = Blob.valueOf(JSON.serialize(new Map<String, String>{
                    'status' => 'success',
                    'channel' => channelType,
                    'messageId' => messageId != null ? messageId : '',
                    'interactionEventId' => interactionEventId != null ? interactionEventId : ''
                }));
            } else {
                // Return error response for invalid message format
                RestContext.response.statusCode = 400;
                RestContext.response.responseBody = Blob.valueOf(JSON.serialize(new Map<String, String>{
                    'status' => 'error',
                    'channel' => channelType != null ? channelType : 'Unknown',
                    'error' => 'Invalid message format or unable to parse payload'
                }));
            }
            
        } catch (JSONException e) {
            System.debug(LoggingLevel.ERROR, 'Error parsing JSON payload: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Stack trace: ' + e.getStackTraceString());
            
            // Return error response for malformed JSON
            RestContext.response.statusCode = 400;
            RestContext.response.responseBody = Blob.valueOf(JSON.serialize(new Map<String, String>{
                'status' => 'error',
                'error' => 'Invalid JSON format: ' + e.getMessage()
            }));
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error processing unified messaging API: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Stack trace: ' + e.getStackTraceString());
            
            // Return error response
            RestContext.response.statusCode = 500;
            RestContext.response.responseBody = Blob.valueOf(JSON.serialize(new Map<String, String>{
                'status' => 'error',
                'channel' => channelType != null ? channelType : 'Unknown',
                'error' => 'Internal server error: ' + e.getMessage()
            }));
        }
    }
    
    /**
     * @description Detect channel type based on payload structure
     * @param payload The parsed JSON payload
     * @return String The detected channel type (KakaoTalk, Zalo, Unknown)
     */
    private static String detectChannelType(Map<String, Object> payload) {
        // KakaoTalk detection: has 'user_key', 'sender_key', and 'type' fields at root level
        // Check KakaoTalk BEFORE Zalo to avoid conflicts
        if (payload.containsKey('user_key') && 
            payload.containsKey('sender_key') && 
            payload.containsKey('type')) {
            return 'KakaoTalk';
        }
        
        // Zalo detection: has 'app_id', 'event_name', and 'user_id_by_app' fields at root level
        if (payload.containsKey('app_id') && 
            payload.containsKey('event_name') && 
            (payload.containsKey('user_id_by_app') || payload.containsKey('sender'))) {
            return 'Zalo';
        }
        
        return 'Unknown';
    }
    
    /**
     * @description Parse incoming message and route to appropriate processor
     * @param payload The parsed JSON payload
     * @param channelType The detected channel type
     * @return UnifiedWebhookHandler.UnifiedMessageWrapper Parsed message data in unified format
     */
    private static UnifiedWebhookHandler.UnifiedMessageWrapper parseAndRouteMessage(Map<String, Object> payload, String channelType) {
        try {
            switch on channelType {
                when 'KakaoTalk' {
                    return KakaoTalkMessageProcessor.processMessage(payload);
                }
                when 'Zalo' {
                    return ZaloMessageProcessor.processMessage(payload);
                }
                when else {
                    System.debug(LoggingLevel.WARN, 'Unsupported channel type: ' + channelType);
                    return null;
                }
            }
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error parsing and routing message: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Stack trace: ' + e.getStackTraceString());
            return null;
        }
    }
    
    /**
     * @description Call Interaction Service API to create message in Salesforce
     * @param messageData The parsed message data in unified format
     * @return String The created Interaction Event ID
     */
    private static String callInteractionServiceAPI(UnifiedWebhookHandler.UnifiedMessageWrapper messageData) {
        try {
            String interactionEventId;
            
            // Get AuthorizationContext based on channel type
            String authContext = getAuthorizationContext(messageData.channelType);
            System.debug(LoggingLevel.INFO, 'Using AuthorizationContext: ' + authContext + ' for channel: ' + messageData.channelType);
            
            // Check if message has attachments
            if (messageData.mediaInfo != null && (String.isNotBlank(messageData.mediaInfo.url) || String.isNotBlank(messageData.mediaInfo.fileId))) {
                // Handle message with attachment
                Map<String, Object> attachmentPayload = buildAttachmentPayload(messageData);
                // Convert UnifiedWebhookHandler.MediaInfo to ViberWebhookHandler.MediaInfo
                ViberWebhookHandler.MediaInfo viberMediaInfo = new ViberWebhookHandler.MediaInfo();
                viberMediaInfo.type = messageData.mediaInfo.type;
                viberMediaInfo.url = messageData.mediaInfo.url;
                viberMediaInfo.filename = messageData.mediaInfo.filename;
                // Only set fileSize if it exists in the inbound payload
                Integer sizeValue = messageData.mediaInfo.fileSize;
                if (sizeValue != null) {
                    viberMediaInfo.fileSize = sizeValue;
                }
                
                interactionEventId = ViberInteractionServiceHelper.createInteractionEventWithAttachment(attachmentPayload, viberMediaInfo, authContext);
                System.debug(LoggingLevel.INFO, 'Processed message with attachment: ' + messageData.mediaInfo.filename);
            } else {
                // Handle text-only message
                Map<String, Object> interactionPayload = buildInteractionPayload(messageData);
                interactionEventId = ViberInteractionServiceHelper.createInteractionEvent(interactionPayload, authContext);
                System.debug(LoggingLevel.INFO, 'Processed text-only message');
            }
            
            // Log successful message processing
            logMessageProcessing(messageData, interactionEventId, 'SUCCESS');
            
            return interactionEventId;
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error calling Interaction Service API: ' + e.getMessage());
            logMessageProcessing(messageData, null, 'ERROR');
            throw e;
        }
    }
    
    /**
     * @description Build the payload for Interaction Service API
     * @param messageData The parsed message data
     * @return Map<String, Object> Interaction Event payload
     */
    private static Map<String, Object> buildInteractionPayload(UnifiedWebhookHandler.UnifiedMessageWrapper messageData) {
        Map<String, Object> payload = new Map<String, Object>();
        
        // Generate unique ID for this callout
        String uniqueId = messageData.messageId + '_' + String.valueOf(System.currentTimeMillis());
        
        // Get messaging channel ID dynamically based on channel type
        String channelId = getMessagingChannelId(messageData.channelType);
        
        // Build payload structure matching working Postman request
        payload.put('to', channelId);
        payload.put('from', messageData.userId); // Use user ID from unified message
        
        // Build interactions array
        List<Map<String, Object>> interactions = new List<Map<String, Object>>();
        Map<String, Object> interaction = new Map<String, Object>();
        
        // Use timestamp from message or current time
        Long timestampMs = messageData.timestamp != null ? messageData.timestamp : System.currentTimeMillis();
        interaction.put('timestamp', timestampMs);
        interaction.put('interactionType', 'EntryInteraction');
        
        // Build payload for the interaction
        Map<String, Object> interactionPayload = new Map<String, Object>();
        interactionPayload.put('id', uniqueId); // Use unique ID
        interactionPayload.put('entryType', 'Message');
        
        // Build abstractMessage
        Map<String, Object> abstractMessage = new Map<String, Object>();
        abstractMessage.put('messageType', 'StaticContentMessage');
        abstractMessage.put('id', uniqueId); // Use same unique ID
        
        // Build staticContent
        Map<String, Object> staticContent = new Map<String, Object>();
        staticContent.put('formatType', 'Text');
        staticContent.put('text', messageData.messageText);
        
        abstractMessage.put('staticContent', staticContent);
        interactionPayload.put('abstractMessage', abstractMessage);
        
        interaction.put('payload', interactionPayload);
        interactions.add(interaction);
        
        payload.put('interactions', interactions);
        
        // Add routingAttributes to pass sender_key/oa_id for storage in MessagingSession
        System.debug(LoggingLevel.ERROR, '=== BEFORE buildRoutingAttributes CALL ===');
        System.debug(LoggingLevel.ERROR, 'messageData: ' + (messageData != null ? 'NOT NULL' : 'NULL'));
        if (messageData != null) {
            System.debug(LoggingLevel.ERROR, 'messageData.channelType: ' + messageData.channelType);
            System.debug(LoggingLevel.ERROR, 'messageData.channelMetadata: ' + (messageData.channelMetadata != null ? JSON.serialize(messageData.channelMetadata) : 'NULL'));
        }
        
        Map<String, Object> routingAttributes = buildRoutingAttributes(messageData);
        System.debug(LoggingLevel.ERROR, '[buildInteractionPayload] routingAttributes isEmpty: ' + routingAttributes.isEmpty());
        System.debug(LoggingLevel.ERROR, '[buildInteractionPayload] routingAttributes: ' + JSON.serialize(routingAttributes));
        
        if (!routingAttributes.isEmpty()) {
            payload.put('routingAttributes', routingAttributes);
            System.debug(LoggingLevel.ERROR, '[buildInteractionPayload] SUCCESS: Added routingAttributes to payload');
        } else {
            System.debug(LoggingLevel.ERROR, '[buildInteractionPayload] WARNING: routingAttributes is empty - NOT adding to payload');
        }
        
        System.debug(LoggingLevel.ERROR, '[buildInteractionPayload] Final Interaction API Payload: ' + JSON.serialize(payload));
        
        return payload;
    }
    
    /**
     * @description Build the payload for Attachment Interaction Service API
     * @param messageData The parsed message data
     * @return Map<String, Object> Attachment Interaction Event payload
     */
    private static Map<String, Object> buildAttachmentPayload(UnifiedWebhookHandler.UnifiedMessageWrapper messageData) {
        Map<String, Object> payload = new Map<String, Object>();
        
        // Generate unique ID for this callout
        String uniqueId = messageData.messageId + '_' + String.valueOf(System.currentTimeMillis());
        
        // Get messaging channel ID dynamically based on channel type
        String channelId = getMessagingChannelId(messageData.channelType);
        
        // Build payload structure for attachments - use same format as working text messages
        payload.put('to', channelId);
        payload.put('from', messageData.userId); // Use user ID from unified message
        
        // Build interactions array for attachment
        List<Map<String, Object>> interactions = new List<Map<String, Object>>();
        Map<String, Object> attachmentInteraction = new Map<String, Object>();
        
        // Use timestamp from message or current time
        Long timestampMs = messageData.timestamp != null ? messageData.timestamp : System.currentTimeMillis();
        attachmentInteraction.put('timestamp', timestampMs);
        attachmentInteraction.put('interactionType', 'AttachmentInteraction');
        attachmentInteraction.put('id', uniqueId + '_attachment');
        attachmentInteraction.put('attachmentIndex', 0); // Always 0 for single file
        attachmentInteraction.put('contentLength', messageData.mediaInfo.fileSize != null ? messageData.mediaInfo.fileSize : 0);
        
        // Add optional text if present
        if (String.isNotBlank(messageData.messageText)) {
            attachmentInteraction.put('text', messageData.messageText);
        }
        
        interactions.add(attachmentInteraction);
        payload.put('interactions', interactions);
        
        // Add routingAttributes to pass sender_key/oa_id for storage in MessagingSession
        Map<String, Object> routingAttributes = buildRoutingAttributes(messageData);
        System.debug(LoggingLevel.INFO, '[buildInteractionPayload] routingAttributes isEmpty: ' + routingAttributes.isEmpty());
        if (!routingAttributes.isEmpty()) {
            payload.put('routingAttributes', routingAttributes);
            System.debug(LoggingLevel.INFO, '[buildInteractionPayload] SUCCESS: Added routingAttributes to payload: ' + JSON.serialize(routingAttributes));
        } else {
            System.debug(LoggingLevel.WARN, '[buildInteractionPayload] routingAttributes is empty - NOT adding to payload');
        }
        
        System.debug(LoggingLevel.INFO, '[buildInteractionPayload] Final Interaction API Payload: ' + JSON.serialize(payload));
        
        return payload;
    }
    
    /**
     * @description Build routingAttributes to pass sender_key/oa_id for storage in MessagingSession
     * @param messageData The parsed message data in unified format
     * @return Map<String, Object> routingAttributes with sender_key if available
     */
    private static Map<String, Object> buildRoutingAttributes(UnifiedWebhookHandler.UnifiedMessageWrapper messageData) {
        Map<String, Object> routingAttributes = new Map<String, Object>();
        
        System.debug(LoggingLevel.ERROR, '=== DEBUG: buildRoutingAttributes START ===');
        System.debug(LoggingLevel.ERROR, 'messageData: ' + (messageData != null ? 'NOT NULL' : 'NULL'));
        
        if (messageData == null) {
            System.debug(LoggingLevel.ERROR, 'messageData is NULL - returning empty routingAttributes');
            return routingAttributes;
        }
        
        System.debug(LoggingLevel.ERROR, 'Channel Type: ' + messageData.channelType);
        System.debug(LoggingLevel.ERROR, 'channelMetadata: ' + (messageData.channelMetadata != null ? 'NOT NULL' : 'NULL'));
        
        if (messageData.channelMetadata == null) {
            System.debug(LoggingLevel.ERROR, 'channelMetadata is NULL - returning empty routingAttributes');
            return routingAttributes;
        }
        
        System.debug(LoggingLevel.ERROR, 'channelMetadata keys: ' + messageData.channelMetadata.keySet());
        System.debug(LoggingLevel.ERROR, 'channelMetadata values: ' + JSON.serialize(messageData.channelMetadata));
        
        // Extract sender_key/oa_id based on channel type
        // NOTE: Key name "Sender_Key" must match Channel Variable Name in Custom Parameter configuration (case-sensitive)
        if (messageData.channelType == 'KakaoTalk') {
            // For KakaoTalk, extract sender_key from channelMetadata
            String senderKey = (String) messageData.channelMetadata.get('sender_key');
            System.debug(LoggingLevel.ERROR, 'KakaoTalk sender_key from metadata: ' + senderKey);
            if (String.isNotBlank(senderKey)) {
                routingAttributes.put('Sender_Key', senderKey); // Channel Variable Name must match admin configuration (case-sensitive)
                System.debug(LoggingLevel.ERROR, 'SUCCESS: Added sender_key to routingAttributes for KakaoTalk: ' + senderKey);
            } else {
                System.debug(LoggingLevel.ERROR, 'KakaoTalk sender_key is blank or null');
            }
        } else if (messageData.channelType == 'Zalo') {
            // For Zalo, extract oa_id from channelMetadata and pass as Sender_Key
            // (using "Sender_Key" to match Channel Variable Name in Custom Parameter configuration)
            String oaId = (String) messageData.channelMetadata.get('oa_id');
            System.debug(LoggingLevel.ERROR, 'Zalo oa_id from metadata: ' + oaId);
            if (String.isNotBlank(oaId)) {
                routingAttributes.put('Sender_Key', oaId); // Channel Variable Name must match admin configuration (case-sensitive)
                System.debug(LoggingLevel.ERROR, 'SUCCESS: Added oa_id as Sender_Key to routingAttributes for Zalo: ' + oaId);
            } else {
                System.debug(LoggingLevel.ERROR, 'Zalo oa_id is blank or null');
            }
        } else {
            System.debug(LoggingLevel.ERROR, 'Unknown channel type: ' + messageData.channelType);
        }
        
        System.debug(LoggingLevel.ERROR, 'Final routingAttributes: ' + JSON.serialize(routingAttributes));
        System.debug(LoggingLevel.ERROR, '=== DEBUG: buildRoutingAttributes END ===');
        
        return routingAttributes;
    }
    
    /**
     * @description Get messaging channel ID based on channel type
     * @param channelType The channel type (Zalo, KakaoTalk, etc.)
     * @return String The MessagingChannel ID
     */
    private static String getMessagingChannelId(String channelType) {
        String channelId = MessagingChannelUtil.getMessagingChannelId(channelType);
        
        // Fallback to default if not found
        if (String.isBlank(channelId)) {
            // Try to get any available messaging channel as fallback
            channelId = 'd9871918-e980-4709-9719-42fea9051cd6'; // Default fallback
            System.debug(LoggingLevel.WARN, 'Using fallback channel ID for: ' + channelType);
        }
        
        return channelId;
    }
    
    /**
     * @description Log message processing for debugging and monitoring
     * @param messageData The message data
     * @param interactionEventId The created Interaction Event ID
     * @param status The processing status
     */
    private static void logMessageProcessing(UnifiedWebhookHandler.UnifiedMessageWrapper messageData, String interactionEventId, String status) {
        try {
            // Create a custom log record or use debug logs
            System.debug(LoggingLevel.INFO, 'Unified Messaging API Processing Log:');
            System.debug(LoggingLevel.INFO, 'Channel: ' + messageData.channelType);
            System.debug(LoggingLevel.INFO, 'User ID: ' + messageData.userId);
            System.debug(LoggingLevel.INFO, 'Message Text: ' + messageData.messageText);
            System.debug(LoggingLevel.INFO, 'Timestamp: ' + messageData.timestamp);
            System.debug(LoggingLevel.INFO, 'Interaction Event ID: ' + interactionEventId);
            System.debug(LoggingLevel.INFO, 'Status: ' + status);
            
        } catch (Exception e) {
            System.debug(LoggingLevel.WARN, 'Error logging message processing: ' + e.getMessage());
        }
    }
    
    /**
     * @description Get AuthorizationContext based on detected channel type
     * @param channelType The detected channel type (Zalo, KakaoTalk, Viber, etc.)
     * @return String The AuthorizationContext value for Interaction Service API header
     */
    private static String getAuthorizationContext(String channelType) {
        // Map channel type to MessagingChannel DeveloperName for AuthorizationContext header
        // NOTE: These must EXACTLY match the DeveloperName in MessagingChannel (case-sensitive!)
        if (channelType == 'Zalo') {
            return 'Zalo';
        } else if (channelType == 'KakaoTalk') {
            return 'KakaoTalk';  // Match DeveloperName from SOQL query
        } else if (channelType == 'Viber') {
            return 'Viber';
        } else {
            // Default to Messaggio for backward compatibility
            return 'Messaggio';
        }
    }
}