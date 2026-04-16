/*===================================================================================
* Class :           WC_SalesOrderCalloutResTest 
* Author :          Nancy Gopale
* Version :         1.0
* Description :     Test class for Mock callout response for SO
* Created Date :    16-Nov-2024
* Iteration :       1 
* Date Modified             Modified By             Description of the update
==================================================================================*/
/*
* description  Test class for WC_SalesOrderCalloutServiceClass response
*/
@isTest
public class WC_SalesOrderCalloutResTest implements HttpCalloutMock {
    // Implement this interface method
    public Boolean isSuccess;
    /*
	* description Test method for success response
	*/
    public WC_SalesOrderCalloutResTest(Boolean isSuccess) {
        this.isSuccess = isSuccess;
    }
    /*
	* description Test method for returning mock response
	*/
    public HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        if (isSuccess) {
            res.setStatusCode(200);
            res.setBody('{"message":"Success"}');
        } else {
            res.setStatusCode(400);
            res.setBody('{"error":"Bad Request"}');
        }
        return res;
    }
}