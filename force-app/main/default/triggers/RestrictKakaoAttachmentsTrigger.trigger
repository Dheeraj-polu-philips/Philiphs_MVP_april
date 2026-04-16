/**
 * @Trigger Name : RestrictKakaoAttachmentsTrigger
 * @Description  : Restricts non-image file attachments for KakaoTalk
 *                 MessagingSession records by validating
 *                 ContentDocumentLink before insert.
 *
 * @Author       : Gaurav Singh
 * @Created On   : 27-Feb-2026
 *
 * @History
 * --------------------------------------------------------------------
 * Date         Author          Description
 * --------------------------------------------------------------------
 * 27-Feb-2026  Gaurav Singh    Initial version
 */
trigger RestrictKakaoAttachmentsTrigger on ContentDocumentLink (before insert) {
    B2C_RestrictKakaoAttachmentsHelper.beforeInsert(Trigger.new);
}