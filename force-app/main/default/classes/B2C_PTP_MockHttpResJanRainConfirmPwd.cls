@isTest
global class B2C_PTP_MockHttpResJanRainConfirmPwd implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) {
        // Optionally, only send a mock response for a specific endpoint
        // and method.
        String strResBody = '{\n' +
        '  "accessToken":"kja7d4suc4kheyqt",\n' +
        '  "stat" : "ok"\n' +
        '}';
        System.assertEquals('GET', req.getMethod());
        System.debug('****strResBody****' +strResBody);
        
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(strResBody);
        return res;
    }
}