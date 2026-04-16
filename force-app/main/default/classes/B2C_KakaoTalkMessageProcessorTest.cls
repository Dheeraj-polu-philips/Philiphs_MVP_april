/**
 * @Class Name  : B2C_KakaoTalkMessageProcessorTest
 * @Description : Test class for KakaoTalkMessageProcessor.
 *                Covers text messages, all attachment types,
 *                timestamp variations, metadata handling,
 *                and invalid payload scenarios.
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
private class B2C_KakaoTalkMessageProcessorTest {

    @IsTest
    static void testProcessMessageTextMessage() {

        Map<String, Object> payload = new Map<String, Object>{
            'user_key' => 'user123',
            'sender_key' => 'sender456',
            'type' => 'text',
            'content' => 'Hello KakaoTalk',
            'time' => 1700000000000L
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = KakaoTalkMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('KakaoTalk', result.channelType);
        System.assertEquals('user123', result.userId);
        System.assertEquals('Hello KakaoTalk', result.messageText);
        System.assertEquals(1700000000000L, result.timestamp);
        System.assert(result.messageId.startsWith('kakao_'));
        System.assertEquals('sender456', result.channelMetadata.get('sender_key'));
        System.assertEquals('text', result.channelMetadata.get('type'));
    }

    @IsTest
    static void testProcessMessageImageAttachment() {

        Map<String, Object> payload = new Map<String, Object>{
            'user_key' => 'user123',
            'sender_key' => 'sender456',
            'type' => 'IM',
            'content' => '',
            'time' => 1700000000000L,
            'attachment' => new Map<String, Object>{
                'url' => 'https://example.com/image.jpg'
            }
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = KakaoTalkMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('KakaoTalk', result.channelType);
        System.assertNotEquals(null, result.mediaInfo);
        System.assertEquals('https://example.com/image.jpg', result.mediaInfo.url);
        System.assertEquals('image', result.mediaInfo.type);
        System.assertEquals('image.jpg', result.mediaInfo.filename);
        System.assertEquals('image/jpeg', result.mediaInfo.mimeType);
    }

    @IsTest
    static void testProcessMessageFileAttachment() {

        Map<String, Object> payload = new Map<String, Object>{
            'user_key' => 'user123',
            'sender_key' => 'sender456',
            'type' => 'FI',
            'content' => null,
            'time' => 1700000000000L,
            'attachment' => new Map<String, Object>{
                'url' => 'https://example.com/doc.pdf'
            }
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = KakaoTalkMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertNotEquals(null, result.mediaInfo);
        System.assertEquals('file', result.mediaInfo.type);
        System.assertEquals('doc.pdf', result.mediaInfo.filename);
        System.assertEquals('application/pdf', result.mediaInfo.mimeType);
    }

    @IsTest
    static void testProcessMessageInvalidPayloadReturnsNull() {

        Map<String, Object> payload = new Map<String, Object>{
            'user_key' => null,
            'sender_key' => 'sender456',
            'type' => 'text',
            'content' => 'test',
            'time' => 1700000000000L
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = KakaoTalkMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertEquals(null, result);
    }

    @IsTest
    static void testProcessMessageEmptyPayloadReturnsNull() {

        Map<String, Object> payload = new Map<String, Object>();
        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = KakaoTalkMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertEquals(null, result);
    }

    @IsTest
    static void testProcessMessageVideoAttachment() {

        Map<String, Object> payload = new Map<String, Object>{
            'user_key' => 'user123',
            'sender_key' => 'sender456',
            'type' => 'VD',
            'content' => '',
            'time' => 1700000000000L,
            'attachment' => new Map<String, Object>{
                'url' => 'https://example.com/video.mp4'
            }
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = KakaoTalkMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('video', result.mediaInfo.type);
        System.assertEquals('video.mp4', result.mediaInfo.filename);
        System.assertEquals('video/mp4', result.mediaInfo.mimeType);
    }

    @IsTest
    static void testProcessMessageAudioAttachment() {

        Map<String, Object> payload = new Map<String, Object>{
            'user_key' => 'user123',
            'sender_key' => 'sender456',
            'type' => 'AD',
            'content' => '',
            'time' => 1700000000000L,
            'attachment' => new Map<String, Object>{
                'url' => 'https://cdn.example.com/path/audio.mp3'
            }
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = KakaoTalkMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('audio', result.mediaInfo.type);
        System.assertEquals('audio.mp3', result.mediaInfo.filename);
    }

    @IsTest
    static void testProcessMessageWithOriginAndWorkingHour() {

        Map<String, Object> payload = new Map<String, Object>{
            'user_key' => 'user123',
            'sender_key' => 'sender456',
            'type' => 'text',
            'content' => 'Test',
            'time' => 1700000000000L,
            'origin' => 'kakao',
            'working_hour' => true
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = KakaoTalkMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('kakao', result.channelMetadata.get('origin'));
        System.assertEquals(true, result.channelMetadata.get('working_hour'));
    }

    @IsTest
    static void testProcessMessageAttachmentUrlWithoutFilename() {

        Map<String, Object> payload = new Map<String, Object>{
            'user_key' => 'user123',
            'sender_key' => 'sender456',
            'type' => 'IM',
            'content' => '',
            'time' => 1700000000000L,
            'attachment' => new Map<String, Object>{
                'url' => 'https://example.com/api/file/12345'
            }
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = KakaoTalkMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertNotEquals(null, result.mediaInfo.filename);
        System.assert(result.mediaInfo.filename.startsWith('kakao_'));
    }

    @IsTest
    static void testProcessMessageTimestampAsInteger() {

        Map<String, Object> payload = new Map<String, Object>{
            'user_key' => 'user123',
            'sender_key' => 'sender456',
            'type' => 'text',
            'content' => 'Test',
            'time' => 1700000000
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = KakaoTalkMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(1700000000L, result.timestamp);
    }

    @IsTest
    static void testProcessMessageTimestampAsString() {

        Map<String, Object> payload = new Map<String, Object>{
            'user_key' => 'user123',
            'sender_key' => 'sender456',
            'type' => 'text',
            'content' => 'Test',
            'time' => '1700000000000'
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = KakaoTalkMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
    }

    @IsTest
    static void testProcessMessageAttachmentTypeFile() {

        Map<String, Object> payload = new Map<String, Object>{
            'user_key' => 'user123',
            'sender_key' => 'sender456',
            'type' => 'FILE',
            'content' => '',
            'time' => 1700000000000L,
            'attachment' => new Map<String, Object>{
                'url' => 'https://example.com/document.pdf'
            }
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = KakaoTalkMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('file', result.mediaInfo.type);
        System.assertEquals('application/pdf', result.mediaInfo.mimeType);
    }

    @IsTest
    static void testProcessMessageAttachmentWithoutUrl() {

        Map<String, Object> payload = new Map<String, Object>{
            'user_key' => 'user123',
            'sender_key' => 'sender456',
            'type' => 'IM',
            'content' => '',
            'time' => 1700000000000L,
            'attachment' => new Map<String, Object>()
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = KakaoTalkMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertNotEquals(null, result.mediaInfo);
    }
}