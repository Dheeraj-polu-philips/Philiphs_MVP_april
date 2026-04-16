/**
@Classname :       B2C_HttpCallout
@Description :     This class is written for REST API CALL.
@Author:           Mayank Jain
@Last Modified:    07/17/2014
**/


public class B2C_HttpCallout {

// Pass in the endpoint to be used using the string url
  public  String getContent(String url) {

// Instantiate a new http object
    Http h = new Http();

// Instantiate a new HTTP request, specify the method (POST) as well as the endpoint
    HttpRequest req = new HttpRequest();
    req.setEndpoint(url);
    req.setMethod('POST');
    req.setTimeout(50000);

// Send the request, and return a response

    HttpResponse res = h.send(req);
    return res.getBody();
    
  }
}