@isTest
global class B2C_PTP_MockHttpResJanRainUserInfo implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) {
        // Optionally, only send a mock response for a specific endpoint
        // and method.
        B2C_PTP_ProductTestController.primaryAddress primaryAddress = 
            new B2C_PTP_ProductTestController.primaryAddress('test', '1234567890', '12345', 'US');
        B2C_PTP_ProductTestController.results results = new B2C_PTP_ProductTestController.results('test', 'test', 'test@test.com', primaryAddress);
        String strResBody = '{\n' +
        '  "results" : [{\n' +
        '     "familyName" : "test", \n'+
        '     "givenName" : "test", \n'+
        '     "email" : "test@test.com", \n'+
        '     "primaryAddress" : {\n' +
        '     "address1" : "test", \n'+
        '     "mobile" : "test", \n'+
        '     "zip" : "1234" ,\n'+
        '     "country" : "US" \n'+
              '  }\n' +
        '  }],\n' +        
        '  "stat" : "ok"\n' +
        '}';
        
         String JSONString = JSON.serialize(results);
         System.assertEquals('GET', req.getMethod());
        
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(strResBody);
        return res;
    }
}