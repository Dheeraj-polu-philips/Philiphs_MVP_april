@isTest
public class BazaarvoiceServicePhilipsMock {
    
    public class InteractionMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest request) {
            // Create a fake response
            String strBody = '{"Includes":{},"Locale":"en_US","Errors":[],"Results":[{"LastModificationTime":"2021-04-10T20:03:26.000+00:00","ModerationStatus":"APPROVED","Id":"1071386716"}],"TotalResults":3,"Limit":50,"HasErrors":false,"Offset":0}';
            HttpResponse response = new HttpResponse();
            response.setHeader('Content-Type', 'application/json');
            response.setBody(strBody);
            response.setStatusCode(200);
            return response; 
        }
    }
    
    public class NoInteractionMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest request) {
            // Create a fake response
            String strBody = '{"Includes":{},"Locale":"en_US","Errors":[],"Results":[{"LastModificationTime":"2021-04-10T20:03:26.000+00:00","ModerationStatus":"APPROVED","Id":"1071386716"}],"TotalResults":3,"Limit":50,"HasErrors":false,"Offset":0}';
            HttpResponse response = new HttpResponse();
            response.setHeader('Content-Type', 'application/json');
            response.setBody(strBody);
            response.setStatusCode(203);
            return response; 
        }
    }
}