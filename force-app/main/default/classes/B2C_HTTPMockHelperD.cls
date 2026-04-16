@isTest
public class B2C_HTTPMockHelperD implements HttpCalloutMock {
    
    public HTTPResponse respond(HTTPRequest request) {
        HttpResponse response = new HttpResponse();
        response.setBody('[{"token":"access_token","domain": "domain","name":"Contact","fieldList":[{"name":"LastName","tokenized":true,"id":"xyzxyz"}]}]');
        response.setStatusCode(200);
        return response;
    }
}