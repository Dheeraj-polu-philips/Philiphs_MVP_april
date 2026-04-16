/**
 * @description Shared wrapper/model class for unified inbound channel processing
 * Used by KakaoTalk, Zalo, and future BYOC channels.
 *
 * NOTE:
 * This class no longer acts as a REST webhook handler.
 * It is retained only as a shared container for wrapper classes
 * referenced by UnifiedMessagingRestService and channel processors.
 *
 * @created by Naveen Singhal
 * @updated by Gaurav Singh
 * @date 2026
 */
public with sharing class UnifiedWebhookHandler {

    /**
     * @description Wrapper class for unified message data
     */
    public class UnifiedMessageWrapper {
        public String channelType;
        public String messageId;
        public String conversationId;
        public String userId;
        public String userDisplayName;
        public String userPhone;
        public String messageText;
        public Long timestamp;
        public String direction;
        public MediaInfo mediaInfo;
        public Map<String, Object> channelMetadata;

        public UnifiedMessageWrapper() {
            this.channelMetadata = new Map<String, Object>();
            this.direction = 'Inbound';
        }
    }

    /**
     * @description Wrapper class for media information
     */
    public class MediaInfo {
        public String type;
        public String url;
        public String fileId;
        public String filename;
        public String mimeType;
        public Integer fileSize;
        public String caption;
    }

    /**
     * @description Custom exception class for unified webhook/message processing
     */
    public class UnifiedWebhookException extends Exception {}
}