/*
* Description : Hybris(B2C_PTP_HybrisBatch,B2C_PTP_OfferLinkRegistration)
* Modified By : Nitesh Mishra
*/
global class B2C_PTP_MockHttpResponseGeneratorHybris implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) {
        string strEndPoint = req.getEndpoint(); 
        if (strEndPoint.contains('getAuthorizationCode')){
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"authorizationCode":"59tw64vj2khd6u","stat":"ok"}');
            res.setStatusCode(200);
            res.setStatus('OK');
            return res;
            
        }
        else if  (strEndPoint.contains('oauth/token?redirect_uri')){
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"expires_in":3600,"access_token":"ddafpskpscah5cxk","refresh_token":"astwrmahgwnwrywgv9kc","stat":"ok"}');
            res.setStatusCode(200);
            res.setStatus('OK');
            return res;
            
        }
        else if  (strEndPoint.contains('oauth/token?janrain')){
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"access_token":"53817a75-8bfd-4d07-8ee1-16dd0793c8a5","token_type":"bearer","refresh_token":"bb8b470f-d3a6-4b20-b0f6-c5c1544cb469","expires_in":11252,"scope":"basic openid"}');
            res.setStatusCode(200);
            res.setStatus('OK');
            return res;
            
        }
        else if  (strEndPoint.contains('createOfferLinkForPTP')){
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            //  res.setBody('{"authorizationCode":"59tw64vj2khd6u","stat":"ok"}');
            res.setStatusCode(200);
            res.setStatus('OK');
            return res;
            
        }
        else if  (strEndPoint.contains('stock')){
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"boundEastLongitude" : 0.0,"boundNorthLatitude" : 0.0,"boundSouthLatitude" : 0.0,"boundWestLongitude" : 0.0,"pagination" : {"currentPage" : 0,"pageSize" : 20,"totalPages" : 0,"totalResults" : 0},"product" : {"code" : "QP2630/70","configurable" : false,"deliveryTime" : "3-9 business days","isTaxExemptionApplicable" : false,"name" : "QP2630/70","price" : {"currencyIso" : "USD","formattedValue" : "$ 49.95","priceType" : "BUY","value" : 49.95},"productType" : "Key","purchasable" : true,"stock" : {"stockLevel" : 104,"stockLevelStatus" : "inStock"},"url" : "/US_Pub/products/QP2630%2F70"},"sourceLatitude" : 0.0,"sourceLongitude" : 0.0}');
            res.setStatusCode(200);
            res.setStatus('OK');
            return res;
            
        }
        return null;
        
        
        // Create a fake response
        
    }
}