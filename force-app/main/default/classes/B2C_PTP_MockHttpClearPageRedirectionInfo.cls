@isTest
global class B2C_PTP_MockHttpClearPageRedirectionInfo implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) {
    
    system.debug('***In Test Class B2C_PTP_MockHttpResJanRainUserprofile****');
        // Optionally, only send a mock response for a specific endpoint
        // and method.
        String strResBody = '{\n' +
        '  "B2C_PTP_PageName__c" : "" ,\n' +
        '  "B2C_PTP_ProductTestId__c" : ""\n' +
        '}';
        system.debug('***strResBody****' +strResBody);        
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(strResBody);
        return res;
    }
}