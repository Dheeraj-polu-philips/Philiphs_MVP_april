@isTest
global class B2C_PTP_MockHttpWidgetResponse implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) {
        // Optionally, only send a mock response for a specific endpoint
        // and method.
       String strResBodyResults = '{\n' +
        '  "userData" : {\n' +
        '     "familyName":"Batra",\n'+
        '     "givenName":"Diksha  a",\n'+
        '     "email":"diksha19july2222@gmail.com",\n'+
        '     "gender":"Female",\n'+
        '     "uuid":"1c4d6af7-4438-42d6-8367-dfce2096f709",\n'+
        '     "receiveMarketingEmail":true,\n'+
        '     "status":"success",\n'+
        '     "primaryAddress":{\n' + 
        '        "city":"Delhi",\n' +
        '        "state":"New Delhi",\n' +
        '        "address1":"Green Park",\n' +
        '        "houseNumber":"32",\n' +
        '        "phone":"9876543210",\n' +
        '        "zip":"654323",\n' +
        '        "mobile":"98765444578",\n'+
        '        "country":"IN"\n' +
        '      }\n' +        
        '  },\n' +
        '  "status" : "success"\n' +
        '}';
        system.debug('---> strResBodyResults'+strResBodyResults);
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(strResBodyResults);
        return res;
    }
}