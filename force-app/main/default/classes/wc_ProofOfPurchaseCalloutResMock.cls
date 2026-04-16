/*===================================================================================
* Class :           wc_ProofOfPurchaseCalloutResMock
* Author :          Navdeep Pundeer
* Version :         1.0
* Description :     Mock class To get the Janrain response from ITAAP
* Created Date :    22 June 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________
  			               LTIMindtree           Second version (MVP 1.0)
==================================================================================*/
@isTest                     
global class wc_ProofOfPurchaseCalloutResMock implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req){       
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        
        // Simulate token request
        if (req.getEndpoint().contains('oauth2/token')) {
            res.setBody('{"access_token":"fake_token","token_type":"Bearer","expires_in":3600}');
            res.setStatusCode(200);
        }
        // Simulate product list request
        else if (req.getEndpoint().contains('/wcms-consumer-proof-of-purchase')) {
            res.setBody('{"consumer": {"preferredLanguage": "en","address": [{"AddressId": "","streetAdressLine1": "1th Avenue","streetAdressLine2": "New Rochelle","streetAdressLine3": "","houseNo": "2695/19","region": "NY","country": "US","poBox": "702 00","city": "Texas","POBoxPostalCode": ""}],"contactpoint": [{"value": ""},{"value": ""},{"value": ""}]},"assets": {"asset": [{"contractNumber": "",   "lastSolicitDate": "","productModelNumber": "HX3806/21","productSerialNumber": "","purchaseDate": "2025-02-21","registrationDate": "2025-02-21","warrantyInMonths": 0,"documents": {"document": [{"url": "www.google.com"}]}}]}}');
            res.setStatusCode(200);
        } else {
            res.setStatusCode(404);
        }
         return res;
    }
    
}