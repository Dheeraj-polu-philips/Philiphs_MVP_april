/**
@Classname :       B2B2C_HttpCallout
@Description :     This class is written to return response.
@Author:           Preeti Khond
@Last Modified:    09/05/2017
**/


public class B2B2C_HttpCallout {

   // Pass in the endpoint to be used using the string url
   public HttpResponse getResponse(String url) {

    // Instantiate a new http object
    Http h = new Http();

    // Instantiate a new HTTP request, specify the method (POST) as well as the endpoint
    HttpRequest req = new HttpRequest();
    req.setEndpoint(url);
    //req.setStatus('Bad Request');
    //req.setStatusCode(200);
    req.setBody('{"message":"License Limit Exceeded","errorCode":"LICENSE_LIMIT_EXCEEDED","fields":[]}');
    req.setMethod('POST');
    req.setTimeout(50000);

    // Send the request, and return a response

    HttpResponse res = h.send(req);
    res.setStatus('Fail');
    res.setStatusCode(200);
    res.setBody('{"message":"License Limit Exceeded","errorCode":"LICENSE_LIMIT_EXCEEDED","fields":[]}');
    return res;
  }
}