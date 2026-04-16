/**
 * @description Message processor for KakaoTalk channel via TCK API
 * Parses KakaoTalk Business Messaging webhook payload structure
 * @date 2024
 * Created by Naveen Singhal
 */
public class KakaoTalkMessageProcessor {
    
    /**
     * @description Process KakaoTalk message and convert to unified format
     * @param payload The KakaoTalk webhook payload
     * @return UnifiedWebhookHandler.UnifiedMessageWrapper Unified message format
     */
    public static UnifiedWebhookHandler.UnifiedMessageWrapper processMessage(Map<String, Object> payload) {
        try {
            UnifiedWebhookHandler.UnifiedMessageWrapper message = new UnifiedWebhookHandler.UnifiedMessageWrapper();
            message.channelType = 'KakaoTalk';
            
            // Extract root level fields from KakaoTalk payload
            // user_key, sender_key, type, content, time, attachment (optional)
            String userKey = (String) payload.get('user_key');
            String senderKey = (String) payload.get('sender_key');
            String messageType = (String) payload.get('type');
            String content = (String) payload.get('content');
            Object timeObj = payload.get('time');
            
            // Set user information
            message.userId = userKey;
            message.conversationId = userKey; // Use user_key as conversation ID
            message.userDisplayName = userKey; // Use user_key as display name initially
            
            // Set message text
            message.messageText = content;
            
            // Parse timestamp (KakaoTalk uses milliseconds)
            Long timestampMillis = null;
            if (timeObj != null) {
                if (timeObj instanceof Integer) {
                    timestampMillis = Long.valueOf(String.valueOf((Integer) timeObj));
                } else if (timeObj instanceof Long) {
                    timestampMillis = (Long) timeObj;
                } else if (timeObj instanceof String) {
                    timestampMillis = Long.valueOf((String) timeObj);
                }
            }
            message.timestamp = timestampMillis != null ? timestampMillis : System.currentTimeMillis();
            
            // Generate message ID from timestamp and user_key
            message.messageId = 'kakao_' + timestampMillis + '_' + userKey.substring(0, Math.min(8, userKey.length()));
            
            // Process attachment if present (for IM, VD, AD, FI, or file types)
            if (payload.containsKey('attachment') && shouldHaveAttachment(messageType)) {
                Map<String, Object> attachmentObj = (Map<String, Object>) payload.get('attachment');
                if (attachmentObj != null) {
                    processKakaoTalkAttachment(attachmentObj, message, messageType);
                }
            }
            
            // If no text but has attachment, set default text
            if (String.isBlank(message.messageText) && message.mediaInfo != null) {
                message.messageText = '[File Attachment: ' + (String.isNotBlank(message.mediaInfo.filename) ? message.mediaInfo.filename : message.mediaInfo.type) + ']';
            }
            
            // Add channel-specific metadata
            message.channelMetadata.put('sender_key', senderKey);
            message.channelMetadata.put('type', messageType);
            if (payload.containsKey('origin')) {
                message.channelMetadata.put('origin', payload.get('origin'));
            }
            if (payload.containsKey('working_hour')) {
                message.channelMetadata.put('working_hour', payload.get('working_hour'));
            }
            // Don't store originalPayload if it contains attachment (to avoid serialization issues with long URLs)
            // Attachment data is already stored in mediaInfo, so originalPayload is not needed
            Boolean hasAttachment = payload.containsKey('attachment');
            if (!hasAttachment) {
                message.channelMetadata.put('originalPayload', payload);
            } else {
                // Store a simplified version without attachment to avoid serialization limits
                Map<String, Object> simplifiedPayload = new Map<String, Object>(payload);
                simplifiedPayload.remove('attachment');
                message.channelMetadata.put('originalPayload', simplifiedPayload);
            }
            
            return message;
            
        } catch (Exception e) {
            System.debug('Error processing KakaoTalk message: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
            return null;
        }
    }
    
    /**
     * @description Check if message type should have an attachment
     * @param messageType The KakaoTalk message type
     * @return Boolean True if type supports attachments
     */
    private static Boolean shouldHaveAttachment(String messageType) {
        if (String.isBlank(messageType)) {
            return false;
        }
        
        // Check attachment types (case-insensitive)
        // Can be extended with additional types as needed
        Set<String> attachmentTypes = new Set<String>{'IM', 'VD', 'AD', 'FI', 'FILE'};
        return attachmentTypes.contains(messageType.toUpperCase());
    }
    
    /**
     * @description Process KakaoTalk attachment
     * @param attachmentObj The attachment object
     * @param message The unified message wrapper to populate
     * @param messageType The KakaoTalk message type
     */
    private static void processKakaoTalkAttachment(Map<String, Object> attachmentObj, UnifiedWebhookHandler.UnifiedMessageWrapper message, String messageType) {
        message.mediaInfo = new UnifiedWebhookHandler.MediaInfo();
        
        // Extract attachment URL
        String url = (String) attachmentObj.get('url');
        message.mediaInfo.url = url;
        
        // Determine media type based on message type
        String mediaType = getMediaTypeFromMessageType(messageType);
        message.mediaInfo.type = mediaType;
        
        // Extract filename from URL or generate one
        if (String.isNotBlank(url)) {
            String filenameFromUrl = MessagingChannelUtil.extractFilenameFromUrl(url);
            if (String.isNotBlank(filenameFromUrl)) {
                message.mediaInfo.filename = filenameFromUrl;
            } else {
                // Generate filename based on message type and ID
                String extension = getExtensionFromMessageType(messageType);
                message.mediaInfo.filename = 'kakao_' + mediaType + '_' + message.messageId + extension;
            }
        }
        
        // Determine MIME type based on filename or message type
        if (String.isNotBlank(message.mediaInfo.filename)) {
            message.mediaInfo.mimeType = MessagingChannelUtil.getMimeTypeFromFilename(message.mediaInfo.filename);
        } else {
            message.mediaInfo.mimeType = getMimeTypeFromMessageType(messageType);
        }
    }
    
    /**
     * @description Get media type from KakaoTalk message type
     * @param messageType The KakaoTalk message type (TX, LI, IM, VD, AD, FI, or file)
     * @return String The media type
     */
    private static String getMediaTypeFromMessageType(String messageType) {
        if (String.isBlank(messageType)) {
            return 'file';
        }
        
        String type = messageType.toUpperCase();
        if (type == 'IM') {
            return 'image';
        } else if (type == 'VD') {
            return 'video';
        } else if (type == 'AD') {
            return 'audio';
        } else if (type == 'FI' || type == 'FILE') {
            return 'file';
        } else if (type == 'LI') {
            return 'link';
        } else {
            return 'text';
        }
    }
    
    /**
     * @description Get file extension from KakaoTalk message type
     * @param messageType The KakaoTalk message type
     * @return String The file extension with dot prefix
     */
    private static String getExtensionFromMessageType(String messageType) {
        if (String.isBlank(messageType)) {
            return '';
        }
        
        String type = messageType.toUpperCase();
        if (type == 'IM') {
            return '.jpg';
        } else if (type == 'VD') {
            return '.mp4';
        } else if (type == 'AD') {
            return '.mp3';
        } else if (type == 'FI' || type == 'FILE') {
            return '.pdf';
        } else {
            return '';
        }
    }
    
    /**
     * @description Get MIME type based on KakaoTalk message type
     * @param messageType The KakaoTalk message type
     * @return String The appropriate MIME type
     */
    private static String getMimeTypeFromMessageType(String messageType) {
        if (String.isBlank(messageType)) {
            return 'application/octet-stream';
        }
        
        String type = messageType.toUpperCase();
        if (type == 'IM') {
            return 'image/jpeg';
        } else if (type == 'VD') {
            return 'video/mp4';
        } else if (type == 'AD') {
            return 'audio/mpeg';
        } else {
            return 'application/octet-stream';
        }
    }
}