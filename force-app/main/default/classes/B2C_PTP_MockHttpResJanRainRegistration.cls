@isTest
global class B2C_PTP_MockHttpResJanRainRegistration implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) {
        // Optionally, only send a mock response for a specific endpoint
        // and method.
        String strResBody = '{\n' +
        '  "capture_user" : {\n' +
        '     "uuid" : "e0977f59-2d22-4493-97dc-2fc5ae054ab6" \n'+
        '  },\n' +
        '  "sso_code" : "7v2q4peqbzs5rj",\n' +
        '  "stat" : "ok",\n' +
        '  "authorization_code" : "ugdvpqf3jg7e9e"\n' +
        '}';
        System.assertEquals('POST', req.getMethod());
        
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(strResBody);
        return res;
    }
}