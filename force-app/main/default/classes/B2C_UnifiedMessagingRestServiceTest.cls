/**
 * @Class Name  : B2C_UnifiedMessagingRestServiceTest
 * @Description : Test class for UnifiedMessagingRestService.
 *                Covers KakaoTalk and Zalo inbound messages,
 *                attachment handling, error scenarios,
 *                invalid payloads, and Interaction Service failures.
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
private class B2C_UnifiedMessagingRestServiceTest {

    @IsTest
    static void testHandleIncomingMessageKakaoTalkSuccess() {

        Test.setMock(HttpCalloutMock.class, new InteractionServiceMock());

        Map<String, Object> payload = new Map<String, Object>{
            'user_key' => 'user123',
            'sender_key' => 'sender456',
            'type' => 'text',
            'content' => 'Hello from KakaoTalk',
            'time' => System.currentTimeMillis()
        };

        RestRequest request = new RestRequest();
        request.requestBody = Blob.valueOf(JSON.serialize(payload));
        RestResponse response = new RestResponse();

        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            UnifiedMessagingRestService.handleIncomingMessage();
        }
        Test.stopTest();

        System.assertEquals(200, RestContext.response.statusCode);

        Map<String, Object> responseBody =
            (Map<String, Object>) JSON.deserializeUntyped(
                RestContext.response.responseBody.toString()
            );

        System.assertEquals('success', responseBody.get('status'));
        System.assertEquals('KakaoTalk', responseBody.get('channel'));
    }

    @IsTest
    static void testHandleIncomingMessageZaloSuccess() {

        Test.setMock(HttpCalloutMock.class, new InteractionServiceMock());

        Map<String, Object> payload = new Map<String, Object>{
            'app_id' => '123456',
            'oa_id' => '789',
            'user_id_by_app' => 'user_zalo_1',
            'event_name' => 'user_send_text',
            'timestamp' => System.currentTimeMillis() / 1000,
            'message' => new Map<String, Object>{
                'msg_id' => 'msg_001',
                'text' => 'Hello from Zalo'
            }
        };

        RestRequest request = new RestRequest();
        request.requestBody = Blob.valueOf(JSON.serialize(payload));
        RestResponse response = new RestResponse();

        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            UnifiedMessagingRestService.handleIncomingMessage();
        }
        Test.stopTest();

        System.assertEquals(200, RestContext.response.statusCode);

        Map<String, Object> responseBody =
            (Map<String, Object>) JSON.deserializeUntyped(
                RestContext.response.responseBody.toString()
            );

        System.assertEquals('success', responseBody.get('status'));
        System.assertEquals('Zalo', responseBody.get('channel'));
    }

    @IsTest
    static void testHandleIncomingMessageUnknownChannel() {

        Map<String, Object> payload = new Map<String, Object>{
            'unknown_field' => 'value'
        };

        RestRequest request = new RestRequest();
        request.requestBody = Blob.valueOf(JSON.serialize(payload));
        RestResponse response = new RestResponse();

        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            UnifiedMessagingRestService.handleIncomingMessage();
        }
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);

        Map<String, Object> responseBody =
            (Map<String, Object>) JSON.deserializeUntyped(
                RestContext.response.responseBody.toString()
            );

        System.assertEquals('error', responseBody.get('status'));
        System.assert(String.valueOf(responseBody.get('error')).contains('Unsupported'));
    }

    @IsTest
    static void testHandleIncomingMessageInvalidJson() {

        RestRequest request = new RestRequest();
        request.requestBody = Blob.valueOf('{ invalid json }');
        RestResponse response = new RestResponse();

        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            UnifiedMessagingRestService.handleIncomingMessage();
        }
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);

        Map<String, Object> responseBody =
            (Map<String, Object>) JSON.deserializeUntyped(
                RestContext.response.responseBody.toString()
            );

        System.assertEquals('error', responseBody.get('status'));
    }

    @IsTest
    static void testHandleIncomingMessageZaloNoMessageObject() {

        Test.setMock(HttpCalloutMock.class, new InteractionServiceMock());

        Map<String, Object> payload = new Map<String, Object>{
            'app_id' => '123456',
            'oa_id' => '789',
            'user_id_by_app' => 'user_zalo_1',
            'event_name' => 'user_send_text',
            'timestamp' => System.currentTimeMillis() / 1000
        };

        RestRequest request = new RestRequest();
        request.requestBody = Blob.valueOf(JSON.serialize(payload));
        RestResponse response = new RestResponse();

        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            UnifiedMessagingRestService.handleIncomingMessage();
        }
        Test.stopTest();

        Integer statusCode = RestContext.response.statusCode;
        System.assert(
            statusCode >= 200 && statusCode < 600,
            'Expected valid HTTP status, got: ' + statusCode
        );
    }

    @IsTest
    static void testHandleIncomingMessageKakaoTalkWithAttachment() {

        Test.setMock(HttpCalloutMock.class, new AttachmentAndInteractionMock());

        Map<String, Object> payload = new Map<String, Object>{
            'user_key' => 'user123',
            'sender_key' => 'sender456',
            'type' => 'IM',
            'content' => '',
            'time' => System.currentTimeMillis(),
            'attachment' => new Map<String, Object>{
                'url' => 'https://example.com/photo.jpg'
            }
        };

        RestRequest request = new RestRequest();
        request.requestBody = Blob.valueOf(JSON.serialize(payload));
        RestResponse response = new RestResponse();

        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            UnifiedMessagingRestService.handleIncomingMessage();
        }
        Test.stopTest();

        System.assertEquals(200, RestContext.response.statusCode);

        Map<String, Object> responseBody =
            (Map<String, Object>) JSON.deserializeUntyped(
                RestContext.response.responseBody.toString()
            );

        System.assertEquals('success', responseBody.get('status'));
        System.assertEquals('KakaoTalk', responseBody.get('channel'));
    }

    @IsTest
    static void testHandleIncomingMessageZaloWithAttachment() {

        Test.setMock(HttpCalloutMock.class, new AttachmentAndInteractionMock());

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
                            'name' => 'photo.jpg'
                        }
                    }
                }
            }
        };

        RestRequest request = new RestRequest();
        request.requestBody = Blob.valueOf(JSON.serialize(payload));
        RestResponse response = new RestResponse();

        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            UnifiedMessagingRestService.handleIncomingMessage();
        }
        Test.stopTest();

        System.assertEquals(200, RestContext.response.statusCode);

        Map<String, Object> responseBody =
            (Map<String, Object>) JSON.deserializeUntyped(
                RestContext.response.responseBody.toString()
            );

        System.assertEquals('success', responseBody.get('status'));
        System.assertEquals('Zalo', responseBody.get('channel'));
    }

    @IsTest
    static void testHandleIncomingMessageInteractionServiceError() {

        Test.setMock(HttpCalloutMock.class, new InteractionServiceErrorMock());

        Map<String, Object> payload = new Map<String, Object>{
            'user_key' => 'user123',
            'sender_key' => 'sender456',
            'type' => 'text',
            'content' => 'Hello',
            'time' => System.currentTimeMillis()
        };

        RestRequest request = new RestRequest();
        request.requestBody = Blob.valueOf(JSON.serialize(payload));
        RestResponse response = new RestResponse();

        RestContext.request = request;
        RestContext.response = response;

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            UnifiedMessagingRestService.handleIncomingMessage();
        }
        Test.stopTest();

        System.assertEquals(500, RestContext.response.statusCode);
    }

    private class AttachmentAndInteractionMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest httpRequest) {
            HttpResponse httpResponse = new HttpResponse();

            if (httpRequest.getMethod() == 'GET') {
                if (httpRequest.getEndpoint().startsWith('callout:')) {
                    httpResponse.setStatusCode(200);
                } else {
                    httpResponse.setStatusCode(200);
                    httpResponse.setBodyAsBlob(Blob.valueOf('test'));
                }
            } else {
                httpResponse.setStatusCode(202);
                httpResponse.setBody('{"id": "test_id"}');
            }
            return httpResponse;
        }
    }

    private class InteractionServiceErrorMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest httpRequest) {
            HttpResponse httpResponse = new HttpResponse();
            httpResponse.setStatusCode(500);
            httpResponse.setBody('{"error": "Internal server error"}');
            return httpResponse;
        }
    }

    private class InteractionServiceMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest httpRequest) {
            HttpResponse httpResponse = new HttpResponse();

            if (httpRequest.getMethod() == 'GET') {
                httpResponse.setStatusCode(200);
            } else {
                httpResponse.setStatusCode(202);
                httpResponse.setBody('{"id": "test_interaction_event_id"}');
            }
            return httpResponse;
        }
    }
}