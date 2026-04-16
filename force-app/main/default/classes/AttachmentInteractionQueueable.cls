/**
 * @description Queueable class for processing large file attachments (>3MB) asynchronously
 * @author System Generated
 * @date 2025
 */
public class AttachmentInteractionQueueable implements Queueable, Database.AllowsCallouts {
    
    private Map<String, Object> interactionData;
    private ViberWebhookHandler.MediaInfo mediaInfo;
    private String authorizationContext;
    
    /**
     * @description Constructor for async attachment processing
     * @param interactionData The interaction data payload
     * @param mediaInfo Media information for file attachment
     * @param authorizationContext The channel name for AuthorizationContext header
     */
    public AttachmentInteractionQueueable(Map<String, Object> interactionData, ViberWebhookHandler.MediaInfo mediaInfo, String authorizationContext) {
        this.interactionData = interactionData;
        this.mediaInfo = mediaInfo;
        this.authorizationContext = authorizationContext;
    }
    
    /**
     * @description Execute the async attachment processing
     * @param context QueueableContext
     */
    public void execute(QueueableContext context) {
        try {
            System.debug('AttachmentInteractionQueueable: Processing large file attachment asynchronously: ' + (mediaInfo != null ? mediaInfo.filename : 'unknown'));
            
            // Call the internal method that performs the actual API call
            String interactionEventId = ViberInteractionServiceHelper.createInteractionEventWithAttachmentInternal(
                interactionData, 
                mediaInfo, 
                authorizationContext
            );
            
            System.debug('AttachmentInteractionQueueable: Successfully processed attachment. Interaction Event ID: ' + interactionEventId);
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'AttachmentInteractionQueueable: Error processing attachment: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'AttachmentInteractionQueueable: Stack trace: ' + e.getStackTraceString());
            // Note: In async context, we can't throw exceptions that affect the caller
        }
    }
}