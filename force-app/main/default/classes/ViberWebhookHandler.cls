/**
 * @description Handles incoming Viber messages from Messaggio webhook
 * @created by Naveen Singhal
 * @date 2024
 */
@RestResource(urlMapping='/viber/webhook/*')
global with sharing class ViberWebhookHandler {
    
    @HttpPost
    global static void handleIncomingMessage() {
        try {
            // Get the request body
            String requestBody = RestContext.request.requestBody.toString();
            System.debug('Received webhook payload: ' + requestBody);
            
            // Parse the incoming message from Messaggio
            ViberMessageWrapper messageData = parseViberMessage(requestBody);
            
            if (messageData != null) {
                // Call Interaction Service API to create the message in Salesforce
                callInteractionServiceAPI(messageData);
                
                // Return success response to Messaggio
                RestContext.response.statusCode = 200;
                RestContext.response.responseBody = Blob.valueOf('{"status": "success"}');
            } else {
                // Return error response
                RestContext.response.statusCode = 400;
                RestContext.response.responseBody = Blob.valueOf('{"error": "Invalid message format"}');
            }
            
        } catch (Exception e) {
            System.debug('Error processing webhook: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
            
            // Return error response
            RestContext.response.statusCode = 500;
            RestContext.response.responseBody = Blob.valueOf('{"error": "Internal server error"}');
        }
    }
    
    /**
     * @description Parse the incoming Viber message from Messaggio
     * @param requestBody The raw request body from webhook
     * @return ViberMessageWrapper Parsed message data
     */
    private static ViberMessageWrapper parseViberMessage(String requestBody) {
        try {
            // Parse JSON payload from Messaggio
            Map<String, Object> payload = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
            
            ViberMessageWrapper messageData = new ViberMessageWrapper();
            
            // Extract basic message details
            messageData.messageId = (String) payload.get('message_id');
            messageData.timestamp = (String) payload.get('timestamp');
            messageData.type = (String) payload.get('type');
            messageData.channelType = 'Viber';
            
            // Extract recipient response data
            if (payload.containsKey('recipient_response')) {
                Map<String, Object> recipientResponse = (Map<String, Object>) payload.get('recipient_response');
                
                // Extract sender information
                messageData.senderId = (String) recipientResponse.get('from');
                
                // Extract recipient information
                if (recipientResponse.containsKey('recipient')) {
                    Map<String, Object> recipient = (Map<String, Object>) recipientResponse.get('recipient');
                    messageData.userPhone = (String) recipient.get('phone');
                    messageData.senderId = messageData.userPhone; // Use phone as sender ID
                }
                
                // Extract content (messages)
                if (recipientResponse.containsKey('content')) {
                    List<Object> contentArray = (List<Object>) recipientResponse.get('content');
                    List<String> messageTexts = new List<String>();
                    List<String> mediaUrls = new List<String>();
                    
                    for (Object contentObj : contentArray) {
                        if (contentObj instanceof Map<String, Object>) {
                            Map<String, Object> content = (Map<String, Object>) contentObj;
                            String contentType = (String) content.get('type');
                            
                            if (contentType == 'text') {
                                String text = (String) content.get('text');
                                if (String.isNotBlank(text)) {
                                    messageTexts.add(text);
                                }
                            } else if (contentType == 'media') {
                                if (content.containsKey('media')) {
                                    Map<String, Object> media = (Map<String, Object>) content.get('media');
                                    String mediaType = (String) media.get('type');
                                    String mediaUrl = (String) media.get('url');
                                    String filename = (String) media.get('filename');
                                    
                                    if (String.isNotBlank(mediaUrl)) {
                                        mediaUrls.add(mediaUrl);
                                    }
                                    
                                    // Store media information
                                    if (messageData.mediaInfo == null) {
                                        messageData.mediaInfo = new MediaInfo();
                                    }
                                    messageData.mediaInfo.type = mediaType;
                                    messageData.mediaInfo.url = mediaUrl;
                                    messageData.mediaInfo.filename = filename;
                                }
                            } else if (contentType == 'file') {
                                // Handle file content type (same as media but different structure)
                                if (content.containsKey('file')) {
                                    Map<String, Object> file = (Map<String, Object>) content.get('file');
                                    String fileType = (String) file.get('type');
                                    String fileUrl = (String) file.get('url');
                                    String filename = (String) file.get('filename');
                                    
                                    if (String.isNotBlank(fileUrl)) {
                                        mediaUrls.add(fileUrl);
                                    }
                                    
                                    // Store media information
                                    if (messageData.mediaInfo == null) {
                                        messageData.mediaInfo = new MediaInfo();
                                    }
                                    messageData.mediaInfo.type = fileType;
                                    messageData.mediaInfo.url = fileUrl;
                                    messageData.mediaInfo.filename = filename;
                                }
                            }
                        }
                    }
                    
                    // Combine all text messages
                    if (!messageTexts.isEmpty()) {
                        messageData.messageText = String.join(messageTexts, ' ');
                    } else if (messageData.mediaInfo != null) {
                        // For media-only messages, set a default message text
                        messageData.messageText = '[File Attachment: ' + messageData.mediaInfo.filename + ']';
                    }
                    
                    // Store media URLs
                    if (!mediaUrls.isEmpty()) {
                        messageData.mediaUrls = mediaUrls;
                    }
                }
            }
            
            // Validate required fields - allow media-only messages
            if (String.isBlank(messageData.messageText) && String.isBlank(messageData.senderId) && messageData.mediaInfo == null) {
                System.debug('Missing required fields: messageText, senderId, or mediaInfo');
                return null;
            }
            
            return messageData;
            
        } catch (Exception e) {
            System.debug('Error parsing Viber message: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
            return null;
        }
    }
    
    /**
     * @description Call Interaction Service API to create message in Salesforce
     * @param messageData The parsed message data
     */
    private static void callInteractionServiceAPI(ViberMessageWrapper messageData) {
        try {
            String interactionEventId;
            
            // Check if message has attachments
            if (messageData.mediaInfo != null && String.isNotBlank(messageData.mediaInfo.url)) {
                // Handle message with attachment
                Map<String, Object> attachmentPayload = buildAttachmentPayload(messageData);
                interactionEventId = ViberInteractionServiceHelper.createInteractionEventWithAttachment(attachmentPayload, messageData.mediaInfo);
                System.debug('Processed message with attachment: ' + messageData.mediaInfo.filename);
            } else {
                // Handle text-only message
                Map<String, Object> interactionPayload = buildInteractionPayload(messageData);
                interactionEventId = ViberInteractionServiceHelper.createInteractionEvent(interactionPayload);
                System.debug('Processed text-only message');
            }
            
            // Log successful message processing
            logMessageProcessing(messageData, interactionEventId, 'SUCCESS');
            
        } catch (Exception e) {
            System.debug('Error calling Interaction Service API: ' + e.getMessage());
            logMessageProcessing(messageData, null, 'ERROR');
            throw e;
        }
    }
    
    /**
     * @description Build the payload for Interaction Service API
     * @param messageData The parsed message data
     * @return Map<String, Object> Interaction Event payload
     */
    private static Map<String, Object> buildInteractionPayload(ViberMessageWrapper messageData) {
        Map<String, Object> payload = new Map<String, Object>();
        
        // Generate unique ID for this callout
        String uniqueId = messageData.messageId + '_' + String.valueOf(System.currentTimeMillis());
        
        // Build payload structure matching working Postman request
        payload.put('to', 'd9871918-e980-4709-9719-42fea9051cd6'); // This should be dynamic based on your setup
        payload.put('from', messageData.userPhone); // Use phone number from webhook request
        
        // Build interactions array
        List<Map<String, Object>> interactions = new List<Map<String, Object>>();
        Map<String, Object> interaction = new Map<String, Object>();
        
        // Convert timestamp to milliseconds (assuming ISO format)
        Long timestampMs = System.currentTimeMillis(); // For now, use current time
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
        
        return payload;
    }
    
    /**
     * @description Build the payload for Attachment Interaction Service API
     * @param messageData The parsed message data
     * @return Map<String, Object> Attachment Interaction Event payload
     */
    private static Map<String, Object> buildAttachmentPayload(ViberMessageWrapper messageData) {
        Map<String, Object> payload = new Map<String, Object>();
        
        // Generate unique ID for this callout
        String uniqueId = messageData.messageId + '_' + String.valueOf(System.currentTimeMillis());
        
        // Build payload structure for attachments - use same format as working text messages
        payload.put('to', 'd9871918-e980-4709-9719-42fea9051cd6'); // Same as working text messages
        payload.put('from', messageData.userPhone); // Use phone number like working text messages
        
        // Build interactions array for attachment
        List<Map<String, Object>> interactions = new List<Map<String, Object>>();
        Map<String, Object> attachmentInteraction = new Map<String, Object>();
        
        // Convert timestamp to milliseconds
        Long timestampMs = System.currentTimeMillis();
        attachmentInteraction.put('timestamp', timestampMs);
        attachmentInteraction.put('interactionType', 'AttachmentInteraction');
        attachmentInteraction.put('id', uniqueId + '_attachment');
        attachmentInteraction.put('attachmentIndex', 0); // Always 0 for single file
        attachmentInteraction.put('contentLength', 0); // Will be updated with actual file size
        
        // Add optional text if present
        if (String.isNotBlank(messageData.messageText)) {
            attachmentInteraction.put('text', messageData.messageText);
        }
        
        interactions.add(attachmentInteraction);
        payload.put('interactions', interactions);
        
        return payload;
    }
    
    /**
     * @description Get MIME type based on file extension
     * @param filename The filename to determine MIME type for
     * @return String The appropriate MIME type
     */
    private static String getMimeTypeFromFilename(String filename) {
        if (String.isBlank(filename)) {
            return 'application/octet-stream';
        }
        
        String extension = filename.toLowerCase();
        if (extension.endsWith('.jpg') || extension.endsWith('.jpeg')) {
            return 'image/jpeg';
        } else if (extension.endsWith('.gif')) {
            return 'image/gif';
        } else if (extension.endsWith('.bmp')) {
            return 'image/bmp';
        } else if (extension.endsWith('.png')) {
            return 'image/png';
        } else if (extension.endsWith('.pdf')) {
            return 'application/pdf';
        } else if (extension.endsWith('.3gpp2')) {
            return 'video/3gpp2';
        } else if (extension.endsWith('.3gp')) {
            return 'video/3gpp';
        } else if (extension.endsWith('.mpeg') || extension.endsWith('.mpg')) {
            return 'video/mpeg';
        } else if (extension.endsWith('.mp4')) {
            return 'video/mp4';
        } else {
            return 'application/octet-stream';
        }
    }
    
    /**
     * @description Log message processing for debugging and monitoring
     * @param messageData The message data
     * @param interactionEventId The created Interaction Event ID
     * @param status The processing status
     */
    private static void logMessageProcessing(ViberMessageWrapper messageData, String interactionEventId, String status) {
        try {
            // Create a custom log record or use debug logs
            System.debug('Viber Message Processing Log:');
            System.debug('Sender ID: ' + messageData.senderId);
            System.debug('Message Text: ' + messageData.messageText);
            System.debug('Timestamp: ' + messageData.timestamp);
            System.debug('Interaction Event ID: ' + interactionEventId);
            System.debug('Status: ' + status);
            
            // You can also create a custom object to store these logs
            // ViberMessageLog__c log = new ViberMessageLog__c(
            //     SenderId__c = messageData.senderId,
            //     MessageText__c = messageData.messageText,
            //     Timestamp__c = messageData.timestamp,
            //     InteractionEventId__c = interactionEventId,
            //     Status__c = status
            // );
            // insert log;
            
        } catch (Exception e) {
            System.debug('Error logging message processing: ' + e.getMessage());
        }
    }
    
    /**
     * @description Wrapper class for Viber message data
     */
    public class ViberMessageWrapper {
        public String messageId;
        public String timestamp;
        public String type;
        public String senderId;
        public String messageText;
        public String userPhone;
        public String channelType;
        public List<String> mediaUrls;
        public MediaInfo mediaInfo;
        
        // Constructor
        public ViberMessageWrapper() {
            this.mediaUrls = new List<String>();
        }
    }
    
    /**
     * @description Wrapper class for media information
     */
    public class MediaInfo {
        public String type;
        public String url;
        public String filename;
        public Integer fileSize;
    }
    
    /**
     * @description Custom exception class for webhook processing
     */
    public class ViberWebhookException extends Exception {}
}