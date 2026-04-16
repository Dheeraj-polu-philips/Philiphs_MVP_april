/**
 * @Class Name  : B2C_RestrictKakaoAttachmentsHelper
 * @Description : Helper class for RestrictKakaoAttachmentsTrigger.
 *                Validates ContentDocumentLink records before insert
 *                and restricts non-image attachments for KakaoTalk
 *                MessagingSession records.
 *
 * @Author      : Gaurav Singh
 * @Created On  : 27-Feb-2026
 *
 * @History
 * --------------------------------------------------------------------
 * Date         Author          Description
 * --------------------------------------------------------------------
 * 27-Feb-2026  Gaurav Singh    Initial version
 */
public without sharing class B2C_RestrictKakaoAttachmentsHelper {

    private static final Set<String> ALLOWED_IMAGE_TYPES = new Set<String>{
        'PNG', 'JPG', 'JPEG', 'GIF'
    };

    public static void beforeInsert(List<ContentDocumentLink> newLinks) {
        if (newLinks == null || newLinks.isEmpty()) {
            return;
        }

        Set<Id> messagingSessionIds = new Set<Id>();
        Set<Id> contentDocumentIds = new Set<Id>();

        // Collect MessagingSession and ContentDocument IDs
        for (ContentDocumentLink cdl : newLinks) {
            if (cdl.LinkedEntityId != null &&
                cdl.LinkedEntityId.getSObjectType() == MessagingSession.SObjectType &&
                cdl.ContentDocumentId != null) {

                messagingSessionIds.add(cdl.LinkedEntityId);
                contentDocumentIds.add(cdl.ContentDocumentId);
            }
        }

        if (messagingSessionIds.isEmpty() || contentDocumentIds.isEmpty()) {
            return;
        }

        // Query MessagingSession channel names
        Map<Id, MessagingSession> sessionMap = new Map<Id, MessagingSession>([
            SELECT Id, ChannelName
            FROM MessagingSession
            WHERE Id IN :messagingSessionIds
        ]);

        // Query latest ContentVersion records
        Map<Id, ContentVersion> latestVersionMap = new Map<Id, ContentVersion>();
        for (ContentVersion cv : [
            SELECT ContentDocumentId, FileType
            FROM ContentVersion
            WHERE IsLatest = true
            AND ContentDocumentId IN :contentDocumentIds
        ]) {
            latestVersionMap.put(cv.ContentDocumentId, cv);
        }

        // Validation logic
        for (ContentDocumentLink cdl : newLinks) {

            if (cdl.LinkedEntityId == null ||
                cdl.LinkedEntityId.getSObjectType() != MessagingSession.SObjectType) {
                continue;
            }

            MessagingSession ms = sessionMap.get(cdl.LinkedEntityId);
            ContentVersion cv = latestVersionMap.get(cdl.ContentDocumentId);

            if (ms == null || cv == null) {
                continue;
            }

            Boolean isKakao =
                ms.ChannelName != null &&
                ms.ChannelName.trim().toLowerCase() == 'kakaotalk';

            Boolean isImage =
                cv.FileType != null &&
                ALLOWED_IMAGE_TYPES.contains(cv.FileType.toUpperCase());

            if (isKakao && !isImage) {
            	cdl.addError(System.Label.B2C_KakaoTalk_ImageOnly_Error);
            }
        }
    }
}