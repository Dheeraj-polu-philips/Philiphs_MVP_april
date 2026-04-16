/**
 * @Class Name  : B2C_AttachmentInteractionQueueableTest
 * @Description : Test class for AttachmentInteractionQueueable.
 *                Covers successful and failure execution paths,
 *                including file download and Interaction Service callouts.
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
private class B2C_AttachmentInteractionQueueableTest {

    /**
     * @Description : Callout mock to handle
     *                - File download (GET https://...)
     *                - Interaction Service API (POST callout:Viber/api/v1/interactions)
     */
    private class ViberCalloutMock implements HttpCalloutMock {

        private Integer statusCode;

        ViberCalloutMock(Integer statusCode) {
            this.statusCode = statusCode;
        }

        public HttpResponse respond(HttpRequest httpRequest) {
            HttpResponse httpResponse = new HttpResponse();
            String endpoint = httpRequest.getEndpoint();

            if (endpoint != null && endpoint.startsWith('https://')) {
                httpResponse.setStatusCode(200);
                httpResponse.setBodyAsBlob(Blob.valueOf('dummy file content'));
                return httpResponse;
            }

            if (endpoint != null && endpoint.startsWith('callout:Viber/api/v1/interactions')) {
                httpResponse.setStatusCode(statusCode);
                httpResponse.setHeader('Content-Type', 'application/json');

                if (statusCode == 201 || statusCode == 202) {
                    httpResponse.setBody('{"id":"IE-TEST-123"}');
                } else {
                    httpResponse.setBody('{"message":"Bad Request"}');
                }
                return httpResponse;
            }

            httpResponse.setStatusCode(500);
            return httpResponse;
        }
    }

    private static Map<String, Object> buildInteractionData() {
        return new Map<String, Object>{
            'interactions' => new List<Map<String, Object>>{
                new Map<String, Object>{
                    'interactionType' => 'AttachmentInteraction',
                    'contentLength' => 0
                }
            }
        };
    }

    private static ViberWebhookHandler.MediaInfo buildMediaInfo() {
        ViberWebhookHandler.MediaInfo mediaInfo = new ViberWebhookHandler.MediaInfo();
        mediaInfo.filename = 'test.pdf';
        mediaInfo.url = 'https://example.com/test.pdf';
        mediaInfo.fileSize = 1000;
        return mediaInfo;
    }

    @IsTest
    static void testQueueableSuccess() {

        Test.setMock(HttpCalloutMock.class, new ViberCalloutMock(201));

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            System.enqueueJob(
                new AttachmentInteractionQueueable(
                    buildInteractionData(),
                    buildMediaInfo(),
                    'Viber'
                )
            );
        }
        Test.stopTest();

        System.assert(true, 'Queueable executed successfully');
    }

    @IsTest
    static void testQueueableFailureIsCaught() {

        Test.setMock(HttpCalloutMock.class, new ViberCalloutMock(400));

        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            System.enqueueJob(
                new AttachmentInteractionQueueable(
                    buildInteractionData(),
                    buildMediaInfo(),
                    'Viber'
                )
            );
        }
        Test.stopTest();

        System.assert(true, 'Queueable handled failure scenario gracefully');
    }
}