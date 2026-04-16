/**
 * @Class Name  : B2C_ZaloMessageProcessorTest
 * @Description : Test class for ZaloMessageProcessor.
 *                Covers text messages, image and file attachments,
 *                sender/recipient fallbacks, timestamp handling,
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
private class B2C_ZaloMessageProcessorTest {

    @IsTest
    static void testProcessMessageTextMessage() {

        Map<String, Object> payload = new Map<String, Object>{
            'app_id' => '123456',
            'oa_id' => '789',
            'user_id_by_app' => 'user_zalo_1',
            'event_name' => 'user_send_text',
            'timestamp' => 1700000000L,
            'message' => new Map<String, Object>{
                'msg_id' => 'msg_001',
                'text' => 'Hello from Zalo'
            }
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = ZaloMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('Zalo', result.channelType);
        System.assertEquals('user_zalo_1', result.userId);
        System.assertEquals('msg_001', result.messageId);
        System.assertEquals('Hello from Zalo', result.messageText);
        System.assertEquals('789', result.channelMetadata.get('oa_id'));
        System.assertEquals('user_send_text', result.channelMetadata.get('event'));
    }

    @IsTest
    static void testProcessMessageImageAttachment() {

        Map<String, Object> payload = new Map<String, Object>{
            'app_id' => '123456',
            'oa_id' => '789',
            'user_id_by_app' => 'user_zalo_1',
            'event_name' => 'user_send_image',
            'timestamp' => 1700000000L,
            'message' => new Map<String, Object>{
                'msg_id' => 'msg_002',
                'attachments' => new List<Object>{
                    new Map<String, Object>{
                        'type' => 'image',
                        'payload' => new Map<String, Object>{
                            'url' => 'https://example.com/photo.jpg',
                            'name' => 'photo.jpg',
                            'size' => 1024
                        }
                    }
                }
            }
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = ZaloMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertNotEquals(null, result.mediaInfo);
        System.assertEquals('image', result.mediaInfo.type);
        System.assertEquals('https://example.com/photo.jpg', result.mediaInfo.url);
        System.assertEquals('photo.jpg', result.mediaInfo.filename);
        System.assertEquals(1024, result.mediaInfo.fileSize);
    }

    @IsTest
    static void testProcessMessageOaIdFromRecipient() {

        Map<String, Object> payload = new Map<String, Object>{
            'app_id' => '123456',
            'user_id_by_app' => 'user_zalo_1',
            'event_name' => 'user_send_text',
            'timestamp' => 1700000000L,
            'recipient' => new Map<String, Object>{ 'id' => 'recipient_oa_123' },
            'message' => new Map<String, Object>{
                'msg_id' => 'msg_003',
                'text' => 'Test'
            }
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = ZaloMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('recipient_oa_123', result.channelMetadata.get('oa_id'));
    }

    @IsTest
    static void testProcessMessageUserIdFromSender() {

        Map<String, Object> payload = new Map<String, Object>{
            'app_id' => '123456',
            'oa_id' => '789',
            'event_name' => 'user_send_text',
            'timestamp' => 1700000000L,
            'sender' => new Map<String, Object>{ 'id' => 'sender_user_456' },
            'message' => new Map<String, Object>{
                'msg_id' => 'msg_004',
                'text' => 'Test'
            }
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = ZaloMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('sender_user_456', result.userId);
    }

    @IsTest
    static void testProcessMessageInvalidMessageTypeReturnsNull() {

        Map<String, Object> payload = new Map<String, Object>{
            'app_id' => '123456',
            'oa_id' => '789',
            'user_id_by_app' => 'user1',
            'event_name' => 'user_send_text',
            'timestamp' => 1700000000L,
            'message' => 'invalid_string_not_map'
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = ZaloMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertEquals(null, result);
    }

    @IsTest
    static void testProcessMessageImageObjectDirect() {

        Map<String, Object> payload = new Map<String, Object>{
            'app_id' => '123456',
            'oa_id' => '789',
            'user_id_by_app' => 'user_zalo_1',
            'event_name' => 'user_send_image',
            'timestamp' => 1700000000L,
            'message' => new Map<String, Object>{
                'msg_id' => 'msg_img',
                'image' => new Map<String, Object>{
                    'url' => 'https://example.com/direct.jpg',
                    'thumb' => 'https://example.com/thumb.jpg'
                }
            }
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = ZaloMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertNotEquals(null, result.mediaInfo);
        System.assertEquals('image', result.mediaInfo.type);
        System.assertEquals('https://example.com/direct.jpg', result.mediaInfo.url);
        System.assert(String.valueOf(result.mediaInfo.caption).contains('Thumbnail'));
    }

    @IsTest
    static void testProcessMessageTimestampMilliseconds() {

        Map<String, Object> payload = new Map<String, Object>{
            'app_id' => '123456',
            'oa_id' => '789',
            'user_id_by_app' => 'user1',
            'event_name' => 'user_send_text',
            'timestamp' => 1700000000000L,
            'message' => new Map<String, Object>{
                'msg_id' => 'msg_ts',
                'text' => 'Test'
            }
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = ZaloMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(1700000000000L, result.timestamp);
    }

    @IsTest
    static void testProcessMessageFileAttachmentWithLongSize() {

        Map<String, Object> payload = new Map<String, Object>{
            'app_id' => '123456',
            'oa_id' => '789',
            'user_id_by_app' => 'user_zalo_1',
            'event_name' => 'user_send_file',
            'timestamp' => 1700000000L,
            'message' => new Map<String, Object>{
                'msg_id' => 'msg_file',
                'attachments' => new List<Object>{
                    new Map<String, Object>{
                        'type' => 'file',
                        'payload' => new Map<String, Object>{
                            'url' => 'https://example.com/doc.pdf',
                            'name' => 'document.pdf',
                            'size' => 2048L
                        }
                    }
                }
            }
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = ZaloMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(2048, result.mediaInfo.fileSize);
    }

    @IsTest
    static void testProcessMessageOaIdFallbackToAppId() {

        Map<String, Object> payload = new Map<String, Object>{
            'app_id' => '123456',
            'user_id_by_app' => 'user1',
            'event_name' => 'user_send_text',
            'timestamp' => 1700000000L,
            'message' => new Map<String, Object>{
                'msg_id' => 'msg_fallback',
                'text' => 'Test'
            }
        };

        UnifiedWebhookHandler.UnifiedMessageWrapper result;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            result = ZaloMessageProcessor.processMessage(payload);
        }
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('123456', result.channelMetadata.get('oa_id'));
    }
}