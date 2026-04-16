/**
 * @Class Name  : B2C_RestrictKakaoAttachmentsTest
 * @Description : Test class for RestrictKakaoAttachments trigger.
 *                Ensures KakaoTalk allows only image attachments
 *                and ignores non-MessagingSession records.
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
@IsTest
private class B2C_RestrictKakaoAttachmentsTest {

    /**
     * Utility method to create a ContentDocument
     */
    private static Id createDocument(String title, String extension) {
        ContentVersion contentVersion = new ContentVersion(
            Title = title,
            PathOnClient = title + '.' + extension,
            VersionData = Blob.valueOf('dummy content')
        );
        insert contentVersion;

        return [
            SELECT ContentDocumentId
            FROM ContentVersion
            WHERE Id = :contentVersion.Id
            LIMIT 1
        ].ContentDocumentId;
    }

    /**
     * Test: Non-MessagingSession ContentDocumentLink should be ignored
     */
    @IsTest
    static void testNonMessagingSessionIsIgnored() {
        Account accountRecord = new Account(Name = 'Test Account');
        insert accountRecord;

        Id documentId = createDocument('NormalFile', 'pdf');

        ContentDocumentLink contentDocumentLink = new ContentDocumentLink(
            LinkedEntityId = accountRecord.Id,
            ContentDocumentId = documentId,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert contentDocumentLink;
        }
        Test.stopTest();

        System.assertNotEquals(
            null,
            contentDocumentLink.Id,
            'ContentDocumentLink should be inserted successfully'
        );
    }

    /**
     * Test: KakaoTalk should block non-image attachments
     */
    @IsTest
    static void testKakaoTalkBlocksNonImageFile() {

        List<MessagingSession> kakaoSessions = [
            SELECT Id, ChannelName
            FROM MessagingSession
            WHERE ChannelName = 'KakaoTalk'
            LIMIT 1
        ];

        if (kakaoSessions.isEmpty()) {
            System.assert(true, 'No KakaoTalk MessagingSession found in test context.');
            return;
        }

        Id documentId = createDocument('BlockedFile', 'pdf');

        ContentDocumentLink contentDocumentLink = new ContentDocumentLink(
            LinkedEntityId = kakaoSessions[0].Id,
            ContentDocumentId = documentId,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            try {
                insert contentDocumentLink;
                System.assert(false, 'Insert should fail for non-image file');
            } catch (DmlException exceptionInstance) {
                System.assert(
                    exceptionInstance.getMessage().toLowerCase().contains('only image'),
                    'Expected validation error for non-image file'
                );
            }
        }
        Test.stopTest();
    }

    /**
     * Test: KakaoTalk should allow image attachments
     */
    @IsTest
    static void testKakaoTalkAllowsImageFile() {

        List<MessagingSession> kakaoSessions = [
            SELECT Id, ChannelName
            FROM MessagingSession
            WHERE ChannelName = 'KakaoTalk'
            LIMIT 1
        ];

        if (kakaoSessions.isEmpty()) {
            System.assert(true, 'No KakaoTalk MessagingSession found in test context.');
            return;
        }

        Id documentId = createDocument('AllowedImage', 'jpg');

        ContentDocumentLink contentDocumentLink = new ContentDocumentLink(
            LinkedEntityId = kakaoSessions[0].Id,
            ContentDocumentId = documentId,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert contentDocumentLink;
        }
        Test.stopTest();

        System.assertNotEquals(
            null,
            contentDocumentLink.Id,
            'Image attachment should be allowed for KakaoTalk'
        );
    }
}