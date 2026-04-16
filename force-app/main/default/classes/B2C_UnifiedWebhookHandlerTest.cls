/**
 * @Class Name  : B2C_UnifiedWebhookHandlerTest
 * @Description : Test class for UnifiedWebhookHandler shared wrapper/model class.
 *                Covers constructor defaults, field assignments, media info population,
 *                metadata usage, and custom exception instantiation.
 *
 * @Author      : Gaurav Singh
 * @Created On  : 27-Feb-2026
 *
 * @History
 * --------------------------------------------------------------------
 * Date         Author          Description
 * --------------------------------------------------------------------
 * 27-Feb-2026  Gaurav Singh    Initial version
 * 13-Mar-2026  Gaurav Singh    Updated for wrapper-only UnifiedWebhookHandler
 */
@IsTest
private class B2C_UnifiedWebhookHandlerTest {

    /**
     * Utility method to fetch current user for System.runAs
     */
    private static User getRunAsUser() {
        return [SELECT Id FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
    }

    /**
     * Test: Validate default constructor values of UnifiedMessageWrapper
     */
    @IsTest
    static void testCreateUnifiedMessageWrapper_DefaultValues() {

        User runAsUser = getRunAsUser();

        Test.startTest();
        System.runAs(runAsUser) {

            // Arrange
            UnifiedWebhookHandler.UnifiedMessageWrapper message =
                new UnifiedWebhookHandler.UnifiedMessageWrapper();

            // Assert
            System.assertNotEquals(null, message);
            System.assertEquals('Inbound', message.direction);
            System.assertNotEquals(null, message.channelMetadata);
            System.assertEquals(0, message.channelMetadata.size());
            System.assertEquals(null, message.mediaInfo);
        }
        Test.stopTest();
    }

    /**
     * Test: Validate field assignments in UnifiedMessageWrapper
     */
    @IsTest
    static void testPopulateUnifiedMessageWrapperFields() {

        User runAsUser = getRunAsUser();

        Test.startTest();
        System.runAs(runAsUser) {

            // Arrange
            UnifiedWebhookHandler.UnifiedMessageWrapper message =
                new UnifiedWebhookHandler.UnifiedMessageWrapper();

            Long testTimestamp = System.currentTimeMillis();

            // Act
            message.channelType = 'KakaoTalk';
            message.messageId = 'kakao_123';
            message.conversationId = 'conv_001';
            message.userId = 'user_001';
            message.userDisplayName = 'Test User';
            message.userPhone = '9999999999';
            message.messageText = 'Hello Kakao';
            message.timestamp = testTimestamp;

            message.channelMetadata.put('sender_key', 'SENDER_KEY_123');
            message.channelMetadata.put('type', 'IM');

            // Assert
            System.assertEquals('KakaoTalk', message.channelType);
            System.assertEquals('kakao_123', message.messageId);
            System.assertEquals('conv_001', message.conversationId);
            System.assertEquals('user_001', message.userId);
            System.assertEquals('Test User', message.userDisplayName);
            System.assertEquals('9999999999', message.userPhone);
            System.assertEquals('Hello Kakao', message.messageText);
            System.assertEquals(testTimestamp, message.timestamp);
            System.assertEquals('SENDER_KEY_123', message.channelMetadata.get('sender_key'));
        }
        Test.stopTest();
    }

    /**
     * Test: Validate MediaInfo assignment to message wrapper
     */
    @IsTest
    static void testAttachMediaInfoToUnifiedMessage() {

        User runAsUser = getRunAsUser();

        Test.startTest();
        System.runAs(runAsUser) {

            // Arrange
            UnifiedWebhookHandler.UnifiedMessageWrapper message =
                new UnifiedWebhookHandler.UnifiedMessageWrapper();

            UnifiedWebhookHandler.MediaInfo media =
                new UnifiedWebhookHandler.MediaInfo();

            // Act
            media.type = 'image';
            media.url = 'https://example.com/test-image.jpg';
            media.fileId = 'file_001';
            media.filename = 'test-image.jpg';
            media.mimeType = 'image/jpeg';
            media.fileSize = 1024;
            media.caption = 'Sample Image';

            message.mediaInfo = media;

            // Assert
            System.assertEquals('image', message.mediaInfo.type);
            System.assertEquals('https://example.com/test-image.jpg', message.mediaInfo.url);
            System.assertEquals('file_001', message.mediaInfo.fileId);
            System.assertEquals('test-image.jpg', message.mediaInfo.filename);
            System.assertEquals('image/jpeg', message.mediaInfo.mimeType);
            System.assertEquals(1024, message.mediaInfo.fileSize);
        }
        Test.stopTest();
    }

    /**
     * Test: Validate metadata storage for Zalo channel
     */
    @IsTest
    static void testStoreZaloChannelMetadata() {

        User runAsUser = getRunAsUser();

        Test.startTest();
        System.runAs(runAsUser) {

            // Arrange
            UnifiedWebhookHandler.UnifiedMessageWrapper message =
                new UnifiedWebhookHandler.UnifiedMessageWrapper();

            // Act
            message.channelType = 'Zalo';
            message.userId = 'zalo_user_001';
            message.messageText = 'Hello Zalo';

            message.channelMetadata.put('oa_id', 'OA12345');
            message.channelMetadata.put('event_name', 'user_send_text');

            // Assert
            System.assertEquals('Zalo', message.channelType);
            System.assertEquals('zalo_user_001', message.userId);
            System.assertEquals('Hello Zalo', message.messageText);
            System.assertEquals('OA12345', message.channelMetadata.get('oa_id'));
        }
        Test.stopTest();
    }

    /**
     * Test: Validate UnifiedWebhookException creation
     */
    @IsTest
    static void testCreateUnifiedWebhookException() {

        User runAsUser = getRunAsUser();

        Test.startTest();
        System.runAs(runAsUser) {

            // Act
            UnifiedWebhookHandler.UnifiedWebhookException ex =
                new UnifiedWebhookHandler.UnifiedWebhookException('Test exception');

            // Assert
            System.assertNotEquals(null, ex);
            System.assertEquals('Test exception', ex.getMessage());
        }
        Test.stopTest();
    }
}