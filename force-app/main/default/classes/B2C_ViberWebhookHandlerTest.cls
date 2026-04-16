@IsTest
private class B2C_ViberWebhookHandlerTest {

    private static final String TEST_TIMESTAMP = '2024-01-01T00:00:00Z';
    private static final String TEST_MESSAGE_TYPE = 'message';
    private static final String TEST_SENDER_FROM = 'sender-from-field';
    private static final String TEST_UNEXPECTED_CALLOUT_RESPONSE = '{"error":"Unexpected callout"}';
    private static final String TEST_INTERACTION_RESPONSE = '{"id":"IE-TEST-001"}';

    /*
     * Test setup creates one Standard user used for all System.runAs() blocks.
     * This avoids inserting a new User in every test method.
     */
    @testSetup
    static void setupData() {
        Profile p = [SELECT Id FROM Profile WHERE UserType = 'Standard' LIMIT 1];

        User u = new User(
            Alias = 'tusr',
            Email = 'tusr' + System.currentTimeMillis() + '@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'WebhookTest',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'Asia/Kolkata',
            Username = 'tusr' + System.currentTimeMillis() + '@test.com'
        );
        insert u;
    }

    private static User getRunAsUser() {
        return [SELECT Id FROM User WHERE Alias = 'tusr' LIMIT 1];
    }

    /*
     * Mock callout to support ViberInteractionServiceHelper:
     * - POST callout:Viber/api/v1/interactions should return 201/202 with {"id": "..."}
     * - GET https://... returns a blob (downloadFileFromUrl)
     */
    private class MultiCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String endpoint = req.getEndpoint();
            String method = req.getMethod();

            // File download simulation (used by ViberInteractionServiceHelper.downloadFileFromUrl)
            if (method == 'GET' && endpoint != null && endpoint.startsWith('https://')) {
                res.setStatusCode(200);
                res.setBodyAsBlob(Blob.valueOf('dummy file bytes'));
                return res;
            }

            // Interaction Service API simulation via Named Credential
            if (endpoint != null && endpoint.startsWith('callout:Viber/api/v1/interactions')) {
                res.setStatusCode(201);
                res.setHeader('Content-Type', 'application/json');
                res.setBody(TEST_INTERACTION_RESPONSE);
                return res;
            }

            res.setStatusCode(500);
            res.setBody(TEST_UNEXPECTED_CALLOUT_RESPONSE);
            return res;
        }
    }

    /*
     * Utility method to setup REST context for the webhook.
     */
    private static void setupRestContext(String body) {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/viber/webhook/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(body);

        RestResponse res = new RestResponse();

        RestContext.request = req;
        RestContext.response = res;
    }

    /*
     * Covers: parseViberMessage() exception path -> returns null -> handler returns 400.
     */
    @IsTest
    static void testInvalidJsonReturns400() {
        System.runAs(getRunAsUser()) {
            setupRestContext('{ invalid json }');

            Test.startTest();
            ViberWebhookHandler.handleIncomingMessage();
            Test.stopTest();

            System.assertEquals(400, RestContext.response.statusCode);
        }
    }

    /*
     * Covers: valid JSON but missing required fields:
     * messageText blank AND senderId blank AND mediaInfo null -> parse returns null -> handler returns 400.
     */
    @IsTest
    static void testMissingRequiredFieldsReturns400() {
        System.runAs(getRunAsUser()) {
            Map<String, Object> payload = new Map<String, Object>{
                'message_id' => 'm-missing-001',
                'timestamp'  => TEST_TIMESTAMP,
                'type'       => TEST_MESSAGE_TYPE,
                'recipient_response' => new Map<String, Object>()
            };

            setupRestContext(JSON.serialize(payload));

            Test.startTest();
            ViberWebhookHandler.handleIncomingMessage();
            Test.stopTest();

            System.assertEquals(400, RestContext.response.statusCode);
        }
    }

    /*
     * Covers: text-only message path -> buildInteractionPayload() and createInteractionEvent().
     * Also covers joining of multiple text messages using String.join().
     */
    @IsTest
    static void testTextOnlyMultipleTextsReturns200() {
        System.runAs(getRunAsUser()) {
            Test.setMock(HttpCalloutMock.class, new MultiCalloutMock());

            Map<String, Object> payload = new Map<String, Object>{
                'message_id' => 'm-text-001',
                'timestamp'  => TEST_TIMESTAMP,
                'type'       => TEST_MESSAGE_TYPE,
                'recipient_response' => new Map<String, Object>{
                    'from' => TEST_SENDER_FROM,
                    'recipient' => new Map<String, Object>{
                        'phone' => '+911234567890'
                    },
                    'content' => new List<Object>{
                        new Map<String, Object>{
                            'type' => 'text',
                            'text' => 'Hello'
                        },
                        new Map<String, Object>{
                            'type' => 'text',
                            'text' => 'World'
                        }
                    }
                }
            };

            setupRestContext(JSON.serialize(payload));

            Test.startTest();
            ViberWebhookHandler.handleIncomingMessage();
            Test.stopTest();

            System.assertEquals(200, RestContext.response.statusCode);
        }
    }

    /*
     * Covers: attachment message path using content type "media" -> buildAttachmentPayload()
     * and createInteractionEventWithAttachment(). Also exercises mediaUrls collection.
     */
    @IsTest
    static void testMediaAttachmentReturns200() {
        System.runAs(getRunAsUser()) {
            Test.setMock(HttpCalloutMock.class, new MultiCalloutMock());

            Map<String, Object> payload = new Map<String, Object>{
                'message_id' => 'm-media-001',
                'timestamp'  => TEST_TIMESTAMP,
                'type'       => TEST_MESSAGE_TYPE,
                'recipient_response' => new Map<String, Object>{
                    'from' => TEST_SENDER_FROM,
                    'recipient' => new Map<String, Object>{
                        'phone' => '+919999999999'
                    },
                    'content' => new List<Object>{
                        new Map<String, Object>{
                            'type' => 'media',
                            'media' => new Map<String, Object>{
                                'type' => 'document',
                                'url' => 'https://example.com/test.pdf',
                                'filename' => 'test.pdf'
                            }
                        }
                    }
                }
            };

            setupRestContext(JSON.serialize(payload));

            Test.startTest();
            ViberWebhookHandler.handleIncomingMessage();
            Test.stopTest();

            System.assertEquals(200, RestContext.response.statusCode);
        }
    }

    /*
     * Covers: attachment message path using content type "file" -> buildAttachmentPayload()
     * and createInteractionEventWithAttachment().
     */
    @IsTest
    static void testFileAttachmentReturns200() {
        System.runAs(getRunAsUser()) {
            Test.setMock(HttpCalloutMock.class, new MultiCalloutMock());

            Map<String, Object> payload = new Map<String, Object>{
                'message_id' => 'm-file-001',
                'timestamp'  => TEST_TIMESTAMP,
                'type'       => TEST_MESSAGE_TYPE,
                'recipient_response' => new Map<String, Object>{
                    'from' => TEST_SENDER_FROM,
                    'recipient' => new Map<String, Object>{
                        'phone' => '+918888888888'
                    },
                    'content' => new List<Object>{
                        new Map<String, Object>{
                            'type' => 'file',
                            'file' => new Map<String, Object>{
                                'type' => 'document',
                                'url' => 'https://example.com/test2.pdf',
                                'filename' => 'test2.pdf'
                            }
                        }
                    }
                }
            };

            setupRestContext(JSON.serialize(payload));

            Test.startTest();
            ViberWebhookHandler.handleIncomingMessage();
            Test.stopTest();

            System.assertEquals(200, RestContext.response.statusCode);
        }
    }

    /*
     * Covers: "media-only" message branch in parseViberMessage():
     * - No text entries present
     * - mediaInfo is present
     * - messageText is auto-set to "[File Attachment: <filename>]"
     * This ensures the default messageText logic is covered.
     */
    @IsTest
    static void testMediaOnlySetsDefaultMessageTextAndReturns200() {
        System.runAs(getRunAsUser()) {
            Test.setMock(HttpCalloutMock.class, new MultiCalloutMock());

            Map<String, Object> payload = new Map<String, Object>{
                'message_id' => 'm-mediaonly-001',
                'timestamp'  => TEST_TIMESTAMP,
                'type'       => TEST_MESSAGE_TYPE,
                'recipient_response' => new Map<String, Object>{
                    'from' => TEST_SENDER_FROM,
                    'recipient' => new Map<String, Object>{
                        'phone' => '+917777777777'
                    },
                    'content' => new List<Object>{
                        new Map<String, Object>{
                            'type' => 'media',
                            'media' => new Map<String, Object>{
                                'type' => 'image',
                                'url' => 'https://example.com/photo.jpg',
                                'filename' => 'photo.jpg'
                            }
                        }
                    }
                }
            };

            setupRestContext(JSON.serialize(payload));

            Test.startTest();
            ViberWebhookHandler.handleIncomingMessage();
            Test.stopTest();

            System.assertEquals(200, RestContext.response.statusCode);
        }
    }

    /*
     * Covers: Mixed content types in parseViberMessage() loop:
     * - text + media in same content array
     * Ensures text join logic runs and mediaInfo is also populated.
     */
    @IsTest
    static void testTextPlusMediaCombinedReturns200() {
        System.runAs(getRunAsUser()) {
            Test.setMock(HttpCalloutMock.class, new MultiCalloutMock());

            Map<String, Object> payload = new Map<String, Object>{
                'message_id' => 'm-mixed-001',
                'timestamp'  => TEST_TIMESTAMP,
                'type'       => TEST_MESSAGE_TYPE,
                'recipient_response' => new Map<String, Object>{
                    'from' => TEST_SENDER_FROM,
                    'recipient' => new Map<String, Object>{
                        'phone' => '+916666666666'
                    },
                    'content' => new List<Object>{
                        new Map<String, Object>{
                            'type' => 'text',
                            'text' => 'Please see attachment'
                        },
                        new Map<String, Object>{
                            'type' => 'media',
                            'media' => new Map<String, Object>{
                                'type' => 'document',
                                'url' => 'https://example.com/doc.pdf',
                                'filename' => 'doc.pdf'
                            }
                        }
                    }
                }
            };

            setupRestContext(JSON.serialize(payload));

            Test.startTest();
            ViberWebhookHandler.handleIncomingMessage();
            Test.stopTest();

            System.assertEquals(200, RestContext.response.statusCode);
        }
    }

    /*
     * Covers: senderId extracted from recipient_response.from when recipient.phone is not provided.
     * This exercises the "from" extraction path without overwriting senderId using phone.
     */
    @IsTest
    static void testSenderFromWithoutPhoneReturns200() {
        System.runAs(getRunAsUser()) {
            Test.setMock(HttpCalloutMock.class, new MultiCalloutMock());

            Map<String, Object> payload = new Map<String, Object>{
                'message_id' => 'm-fromonly-001',
                'timestamp'  => TEST_TIMESTAMP,
                'type'       => TEST_MESSAGE_TYPE,
                'recipient_response' => new Map<String, Object>{
                    'from' => 'FROM_ONLY_SENDER_ID',
                    'content' => new List<Object>{
                        new Map<String, Object>{
                            'type' => 'text',
                            'text' => 'Hello without phone'
                        }
                    }
                }
            };

            setupRestContext(JSON.serialize(payload));

            Test.startTest();
            ViberWebhookHandler.handleIncomingMessage();
            Test.stopTest();

            System.assertEquals(200, RestContext.response.statusCode);
        }
    }

    /*
     * Covers: outer try/catch in handleIncomingMessage() -> returns 500 when request is null.
     */
    @IsTest
    static void testNullRequestReturns500() {
        System.runAs(getRunAsUser()) {
            RestContext.request = null;
            RestContext.response = new RestResponse();

            Test.startTest();
            ViberWebhookHandler.handleIncomingMessage();
            Test.stopTest();

            System.assertEquals(500, RestContext.response.statusCode);
        }
    }
}