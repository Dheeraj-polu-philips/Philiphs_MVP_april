/**
 * @description Message processor for Zalo channel
 * Parses Zalo Official Account webhook payload structure
 * Reference: https://developers.zalo.me/docs/official-account/webhook/tin-nhan/su-kien-nguoi-dung-gui-tin-nhan
 * @date 2024
 * created by Naveen Singhal
 */
public class ZaloMessageProcessor {
    
    /**
     * @description Process Zalo message and convert to unified format
     * @param payload The Zalo webhook payload
     * @return UnifiedWebhookHandler.UnifiedMessageWrapper Unified message format
     */
    public static UnifiedWebhookHandler.UnifiedMessageWrapper processMessage(Map<String, Object> payload) {
        try {
            UnifiedWebhookHandler.UnifiedMessageWrapper message = new UnifiedWebhookHandler.UnifiedMessageWrapper();
            message.channelType = 'Zalo';
            
            // Extract root level fields from Zalo payload
            // app_id, oa_id, user_id_by_app, event_name, timestamp
            String appId = (String) payload.get('app_id');
            String oaId = (String) payload.get('oa_id');
            
            // Fallback: If oa_id is not present, try to get it from recipient.id
            if (String.isBlank(oaId) && payload.containsKey('recipient')) {
                Map<String, Object> recipient = (Map<String, Object>) payload.get('recipient');
                if (recipient != null && recipient.containsKey('id')) {
                    oaId = String.valueOf(recipient.get('id'));
                }
            }
            
            // Final fallback: Use app_id if oa_id is still blank
            if (String.isBlank(oaId)) {
                oaId = appId;
            }
            
            // Extract user ID - primary: user_id_by_app, fallback: sender.id (ITAAP/alternate Zalo payload structure)
            String userId = (String) payload.get('user_id_by_app');
            if (String.isBlank(userId) && payload.containsKey('sender')) {
                Map<String, Object> sender = (Map<String, Object>) payload.get('sender');
                if (sender != null && sender.containsKey('id')) {
                    userId = String.valueOf(sender.get('id'));
                }
            }
            
            String event = (String) payload.get('event_name');
            Object timestampObj = payload.get('timestamp');
            
            // Set user information
            message.userId = userId;
            message.conversationId = userId; // Use user_id as conversation ID
            message.userDisplayName = userId; // Use user_id as display name initially
            
            // Parse timestamp (Zalo uses Unix timestamp in seconds)
            Long timestampSeconds = null;
            if (timestampObj != null) {
                if (timestampObj instanceof Integer) {
                    timestampSeconds = Long.valueOf(String.valueOf((Integer) timestampObj));
                } else if (timestampObj instanceof Long) {
                    timestampSeconds = (Long) timestampObj;
                } else if (timestampObj instanceof String) {
                    timestampSeconds = Long.valueOf((String) timestampObj);
                }
            }
            message.timestamp = parseTimestamp(timestampSeconds);
            
            // Extract message object
            if (payload.containsKey('message')) {
                Map<String, Object> messageObj = (Map<String, Object>) payload.get('message');
                processZaloMessage(messageObj, message, event);
            }
            
            // Add channel-specific metadata
            message.channelMetadata.put('app_id', appId);
            message.channelMetadata.put('oa_id', oaId);
            message.channelMetadata.put('event', event);
            message.channelMetadata.put('originalPayload', payload);
            
            return message;
            
        } catch (Exception e) {
            System.debug('Error processing Zalo message: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
            return null;
        }
    }
    
    /**
     * @description Process Zalo message object
     * @param messageObj The Zalo message object
     * @param message The unified message wrapper to populate
     * @param event The Zalo event type
     */
    private static void processZaloMessage(Map<String, Object> messageObj, UnifiedWebhookHandler.UnifiedMessageWrapper message, String event) {
        // Extract message ID
        message.messageId = (String) messageObj.get('msg_id');
        
        // Extract text content
        if (messageObj.containsKey('text')) {
            message.messageText = (String) messageObj.get('text');
        }
        
        // Extract attachments based on event type
        if (event == 'user_send_image' || event == 'user_send_file' || event == 'user_send_video') {
            processZaloAttachments(messageObj, message, event);
        }
        
        // If no text but has attachment, set default text
        if (String.isBlank(message.messageText) && message.mediaInfo != null) {
            message.messageText = '[File Attachment: ' + (String.isNotBlank(message.mediaInfo.filename) ? message.mediaInfo.filename : message.mediaInfo.type) + ']';
        }
    }
    
    /**
     * @description Process Zalo attachments
     * @param messageObj The Zalo message object
     * @param message The unified message wrapper to populate
     * @param event The Zalo event type
     */
    private static void processZaloAttachments(Map<String, Object> messageObj, UnifiedWebhookHandler.UnifiedMessageWrapper message, String event) {
        // Check for attachments array
        if (messageObj.containsKey('attachments')) {
            List<Object> attachments = (List<Object>) messageObj.get('attachments');
            if (attachments != null && !attachments.isEmpty()) {
                // Process first attachment (Zalo typically sends one at a time)
                Map<String, Object> attachment = (Map<String, Object>) attachments[0];
                processZaloAttachment(attachment, message, event);
            }
        }
        // Alternative: Check for direct image object (some Zalo payloads may have this)
        else if (messageObj.containsKey('image') && event == 'user_send_image') {
            Map<String, Object> imageObj = (Map<String, Object>) messageObj.get('image');
            if (imageObj != null) {
                message.mediaInfo = new UnifiedWebhookHandler.MediaInfo();
                message.mediaInfo.type = 'image';
                message.mediaInfo.url = (String) imageObj.get('url');
                message.mediaInfo.mimeType = 'image/jpeg';
                
                // Extract thumbnail if available
                if (imageObj.containsKey('thumb')) {
                    message.mediaInfo.caption = 'Thumbnail: ' + (String) imageObj.get('thumb');
                }
            }
        }
    }
    
    /**
     * @description Process individual Zalo attachment
     * @param attachment The attachment object
     * @param message The unified message wrapper to populate
     * @param event The Zalo event type
     */
    private static void processZaloAttachment(Map<String, Object> attachment, UnifiedWebhookHandler.UnifiedMessageWrapper message, String event) {
        message.mediaInfo = new UnifiedWebhookHandler.MediaInfo();
        
        // Extract attachment type
        String attachmentType = (String) attachment.get('type');
        if (String.isBlank(attachmentType)) {
            // Infer type from event if not provided
            if (event == 'user_send_image') {
                attachmentType = 'image';
            } else if (event == 'user_send_video') {
                attachmentType = 'video';
            } else if (event == 'user_send_file') {
                attachmentType = 'file';
            } else {
                attachmentType = 'file';
            }
        }
        message.mediaInfo.type = attachmentType;
        
        // Extract payload with URL
        if (attachment.containsKey('payload')) {
            Map<String, Object> payload = (Map<String, Object>) attachment.get('payload');
            if (payload != null) {
                message.mediaInfo.url = (String) payload.get('url');
                
                // Extract filename if available
                if (payload.containsKey('name')) {
                    message.mediaInfo.filename = (String) payload.get('name');
                }
                
                // Extract file size if available
                if (payload.containsKey('size')) {
                    Object sizeObj = payload.get('size');
                    if (sizeObj instanceof Integer) {
                        message.mediaInfo.fileSize = (Integer) sizeObj;
                    } else if (sizeObj instanceof Long) {
                        message.mediaInfo.fileSize = ((Long) sizeObj).intValue();
                    }
                }
            }
        }
        
        // Determine MIME type based on attachment type and filename
        if (String.isNotBlank(message.mediaInfo.filename)) {
            message.mediaInfo.mimeType = MessagingChannelUtil.getMimeTypeFromFilename(message.mediaInfo.filename);
        } else {
            message.mediaInfo.mimeType = getMimeTypeFromAttachmentType(attachmentType);
        }
        
        // Generate filename if not provided
        if (String.isBlank(message.mediaInfo.filename)) {
            String extension = MessagingChannelUtil.getExtensionFromMimeType(message.mediaInfo.mimeType);
            message.mediaInfo.filename = 'zalo_' + message.messageId + extension;
        }
    }
    
    /**
     * @description Parse timestamp from Unix timestamp (seconds or milliseconds) to milliseconds
     * @param timestampValue The Unix timestamp (seconds if < 1e12, milliseconds if >= 1e12)
     * @return Long The timestamp in milliseconds
     */
    private static Long parseTimestamp(Long timestampValue) {
        if (timestampValue == null) {
            return System.currentTimeMillis();
        }
        
        // If already in milliseconds (13+ digits), use as-is; otherwise convert from seconds
        if (timestampValue >= 1000000000000L) {
            return timestampValue;
        }
        return timestampValue * 1000L;
    }
    
    /**
     * @description Get MIME type based on attachment type
     * @param attachmentType The attachment type (image, video, file)
     * @return String The appropriate MIME type
     */
    private static String getMimeTypeFromAttachmentType(String attachmentType) {
        if (String.isBlank(attachmentType)) {
            return 'application/octet-stream';
        }
        
        String type = attachmentType.toLowerCase();
        if (type == 'image') {
            return 'image/jpeg';
        } else if (type == 'video') {
            return 'video/mp4';
        } else {
            return 'application/octet-stream';
        }
    }
}