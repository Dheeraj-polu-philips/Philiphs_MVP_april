@isTest
global class B2C_PTP_MockHttpResJanRainUserprofile implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) {
    
    system.debug('***In Test Class B2C_PTP_MockHttpResJanRainUserprofile****');
        // Optionally, only send a mock response for a specific endpoint
        // and method.
        
                String strResBody = '{\n' +
        '  "IsActive" : false\n' +
                    '}';
        system.debug('***strResBody****' +strResBody);
        System.assertEquals('POST', req.getMethod());
        
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(strResBody);
        return res;
        }
}