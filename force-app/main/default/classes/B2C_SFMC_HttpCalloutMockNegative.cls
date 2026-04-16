@isTest
public class B2C_SFMC_HttpCalloutMockNegative implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest request) {     
        HttpResponse response = new HttpResponse();
        if(request.getEndpoint().endsWith('oauth2/token')){
            response.setHeader('Content-Type', 'application/json');
            String body='{"access_token":"access_token"}';
            response.setStatusCode(400);
            response.setStatus('Unsuccessful');
        }
        if(request.getEndpoint().endsWith(System.Label.B2C_SFMC_CustomerRegistrationUrl)){
            response.setHeader('Content-Type', 'application/json');
            response.setStatusCode(400);
            response.setStatus('Unsuccessful');
        }
        if(request.getEndpoint().endsWith(System.Label.B2C_SFMC_NewProductRegistrationUrl)){
            response.setHeader('Content-Type', 'application/json');
            response.setStatusCode(400);
            response.setStatus('Unsuccessful');
        }
        B2C_JanRainSetting__c janrainsetting = B2C_JanRainSetting__c.getValues('JanRainSetting');
        string endurl = janrainsetting.B2C_URL__c;
        if(request.getEndpoint()==endurl){
            response.setstatusCode(400);
            response.setStatus('Unsuccessful');
        }
        return response; 
        
    }
}