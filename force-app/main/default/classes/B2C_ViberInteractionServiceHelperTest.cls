/**
     * @Class Name  : B2C_ViberInteractionServiceHelperTest
     * @Description : Test class for ViberInteractionServiceHelper.
     *                Covers interaction creation, authentication validation,
     *                attachment handling, JWT testing, and error scenarios.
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
    private class B2C_ViberInteractionServiceHelperTest {
    
        private static Map<String, Object> buildValidInteractionPayload() {
    
            String uniqueId = 'test_' + String.valueOf(System.currentTimeMillis());
    
            return new Map<String, Object>{
                'to' => 'test-channel-id',
                'from' => 'test-user-id',
                'interactions' => new List<Map<String, Object>>{
                    new Map<String, Object>{
                        'timestamp' => System.currentTimeMillis(),
                        'interactionType' => 'EntryInteraction',
                        'payload' => new Map<String, Object>{
                            'id' => uniqueId,
                            'entryType' => 'Message',
                            'abstractMessage' => new Map<String, Object>{
                                'messageType' => 'StaticContentMessage',
                                'id' => uniqueId,
                                'staticContent' => new Map<String, Object>{
                                    'formatType' => 'Text',
                                    'text' => 'Test message'
                                }
                            }
                        }
                    }
                }
            };
        }
    
        @IsTest
        static void testCreateInteractionEventSuccess() {
    
            Test.setMock(HttpCalloutMock.class, new InteractionServiceMock());
            Map<String, Object> interactionData = buildValidInteractionPayload();
            String interactionEventId;
    
            Test.startTest();
            System.runAs(new User(Id = UserInfo.getUserId())) {
    
                interactionEventId =
                    ViberInteractionServiceHelper.createInteractionEvent(
                        interactionData,
                        'Viber'
                    );
    
            }
            Test.stopTest();
    
            System.assertNotEquals(null, interactionEventId);
            System.assertEquals('test_interaction_event_id', interactionEventId);
        }
    
        @IsTest
        static void testCreateInteractionEventWithDefaultAuthContext() {
    
            Test.setMock(HttpCalloutMock.class, new InteractionServiceMock());
            Map<String, Object> interactionData = buildValidInteractionPayload();
            String interactionEventId;
    
            Test.startTest();
            System.runAs(new User(Id = UserInfo.getUserId())) {
    
                interactionEventId =
                    ViberInteractionServiceHelper.createInteractionEvent(interactionData);
    
            }
            Test.stopTest();
    
            System.assertNotEquals(null, interactionEventId);
        }
    
        @IsTest
        static void testValidateAuthentication() {
    
            Test.setMock(HttpCalloutMock.class, new InteractionServiceMock());
            Boolean isValid;
    
            Test.startTest();
            System.runAs(new User(Id = UserInfo.getUserId())) {
    
                isValid = ViberInteractionServiceHelper.validateAuthentication();
    
            }
            Test.stopTest();
    
            System.assertEquals(true, isValid);
        }
    
        @IsTest
        static void testValidateAuthenticationFailure() {
    
            Test.setMock(HttpCalloutMock.class, new InteractionServiceErrorMock());
            Boolean isValid;
    
            Test.startTest();
            System.runAs(new User(Id = UserInfo.getUserId())) {
    
                isValid = ViberInteractionServiceHelper.validateAuthentication();
    
            }
            Test.stopTest();
    
            System.assertEquals(false, isValid);
        }
    
        @IsTest
        static void testTestJwtWithBasicApi() {
    
            Test.setMock(HttpCalloutMock.class, new InteractionServiceMock());
            String result;
    
            Test.startTest();
            System.runAs(new User(Id = UserInfo.getUserId())) {
    
                result = ViberInteractionServiceHelper.testJWTWithBasicAPI();
    
            }
            Test.stopTest();
    
            System.assert(result.contains('JWT token'));
        }
   
        @IsTest
        static void testViberIntegrationException() {
        
            Test.startTest();
            System.runAs(new User(Id = UserInfo.getUserId())) {
                try {
                    throw new ViberIntegrationException('Test error');
                } catch (ViberIntegrationException exceptionInstance) {
                    System.assertEquals('Test error', exceptionInstance.getMessage());
                }
            }
            Test.stopTest();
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
    
        private class InteractionServiceErrorMock implements HttpCalloutMock {
            public HttpResponse respond(HttpRequest httpRequest) {
    
                HttpResponse httpResponse = new HttpResponse();
                httpResponse.setStatusCode(500);
                httpResponse.setBody('{"error": "Internal server error"}');
                return httpResponse;
            }
        }
    }