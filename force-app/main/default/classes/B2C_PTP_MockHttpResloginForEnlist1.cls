@isTest
global class B2C_PTP_MockHttpResloginForEnlist1 implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) {
    
    system.debug('***In Test Class B2C_PTP_MockHttpResJanRainForgotPassword****');
        // Optionally, only send a mock response for a specific endpoint
        // and method.
        String strResBody = '{\n' +
        '  "capture_user":{\n' +
        '     "familyName":"dewangan",\n'+
        '     "givenName":"nidhi",\n'+
        '     "email":"partner.nidhi.dewangan@philips.com",\n'+
        '     "uuid":"9a1dfc46-12dc-4261-a295-adc2df99e7af",\n'+
        '     "receiveMarketingEmail":true,\n'+
        '     "primaryAddress":{\n' + 
        '        "city":null,\n' +
        '        "state":null,\n' +
        '        "address1":null,\n' +
        '        "houseNumber":null,\n' +
        '        "phone":null,\n' +
        '        "zip":null,\n' +
        '        "mobile":null,\n'+
        '        "country":"null"\n' +
        '      }\n' +        
        '  },\n' +
        '  "sso_code" : "856155e793e4fbdf",\n' +
        '  "stat" : "ok",\n' +
        '  "access_token":"s2c9fdb9xsdk2vhq"\n' +
        '}';
        system.debug('***strResBody****' +strResBody);
    //    System.assertEquals('POST', req.getMethod());
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(strResBody);
        return res;
    }
}