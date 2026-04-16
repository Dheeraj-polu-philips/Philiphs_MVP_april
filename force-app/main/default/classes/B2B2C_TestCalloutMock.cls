/**
@Classname :       B2B2C_TestCalloutMock 
@Description :     US-255897 This class is written to set MockCallout for test method
@Author:           Preeti Khond
@Last Modified:    09/05/2017
**/
@isTest
global class B2B2C_TestCalloutMock implements HttpCalloutMock{  
    global HttpResponse respond(HTTPRequest req){
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"message":"response from testCallOut"}');
        res.setStatusCode(200);
        System.debug('***res in B2B2C_TestCalloutMock ::'+res);
        
        return res;
    } 

}