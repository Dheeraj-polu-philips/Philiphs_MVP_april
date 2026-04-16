@isTest
global class B2C_PTP_MockJanRainUserDetails implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) {
    
    system.debug('***In Test Class B2C_PTP_MockJanRainUserDetails****');
        // Optionally, only send a mock response for a specific endpoint
        // and method.
        String strResBody = '{\n' +
        '  "results" : [{\n' +
        '     "familyName":"Batra",\n'+
        '     "givenName":"Diksha  a",\n'+
        '     "email":"diksha19july@gmail.com",\n'+
        '     "gender":"Female",\n'+
        '     "uuid":"818c5902-1fba-4531-952b-62574e4f77ac",\n'+
        '     "receiveMarketingEmail":true,\n'+
        '     "primaryAddress":{\n' + 
        '        "city":null,\n' +
        '        "state":null,\n' +
        '        "address1":null,\n' +
        '        "houseNumber":null,\n' +
        '        "phone":null,\n' +
        '        "zip":null,\n' +
        '        "country":"US"\n' +
        '      }\n' +        
        '  }],\n' +
        '  "stat" : "ok"\n' +
        '}';
       
  //  }
  system.debug('***strResBody****' +strResBody);
      //  System.assertEquals('GET', req.getMethod());
        
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(strResBody);
         system.debug('-----res' +res);
        return res;
        
    }
}