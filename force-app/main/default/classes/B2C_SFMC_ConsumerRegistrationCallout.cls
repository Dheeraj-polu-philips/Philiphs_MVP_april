public without sharing class B2C_SFMC_ConsumerRegistrationCallout {
    /**Method name : getBearerToken
    **Function : It generates the access token. In case of failure it will store the failure reason too.
    **Return type : BearerResponse. Which will return the code value and response. In case of success it will be code=200 and response= access_token
    **/
    public static BearerResponse getBearerToken(){
        try{
            BearerResponse r =new BearerResponse();
            HttpRequest request = new HttpRequest();
            request.setEndpoint('callout:B2C_SFMC_MicroServiceAuthentication'+'/authorizationService/oauth2/token');
            request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
            String body = System.Label.B2C_SFMC_ConsumerRegistrationAuthenticationBody;
            request.setBody(body);
            request.setMethod('POST');
            Http http = new Http();
            HTTPResponse response = http.send(request);
            if (response.getStatusCode() == 200) {
                Map<String, Object> results = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                r.response = String.valueOf(results.get('access_token'));   
                r.code = '200';
            }
            else{
                r.code = String.valueOf(response.getStatusCode());
                r.response = response.getStatus();
            }
            return r;
        }Catch(Exception ex){
            return null;
        }
    }
    
    /**Method name : newRegistration
    **Function : It takes access token from getBearerToken and fire the new registration callout. In case of failure it will store the failure reason too.
    **Return type : NewRegistration. Which is storing values from response. In case of failure apiError will have reason.
    **/
    public static NewRegistration newRegistration(Account account){
        try{
            /*Mandatory Change for PTP:User Story 703302*/
            if(account.FirstName=='FirstNameUnavailable')
            account.FirstName='';
            if(account.LastName=='LastNameUnavailable')
            account.LastName='';
        
        NewRegistration newReg = new NewRegistration();
        BearerResponse forNewReg = B2C_SFMC_ConsumerRegistrationCallout.getBearerToken();
        HTTPResponse response;
        if(String.isNotEmpty(forNewReg.code) && forNewReg.code=='200' && String.isNotEmpty(forNewReg.response)){
            HttpRequest request = new HttpRequest();
            request.setEndpoint(System.Label.B2C_SFMC_URLStart+System.Label.B2C_SFMC_CustomerRegistrationUrl);
            
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');
            request.setHeader('Api-Key', System.Label.B2C_SFMC_api_key);
            request.setHeader('Api-Version', System.Label.B2C_SFMC_apiVersion);
            
            String authorizationHeader = 'Bearer ' +forNewReg.response;
            request.setHeader('Authorization', authorizationHeader);
            request.setMethod('POST');
            String body = B2C_SFMC_ConsumerRequestBuilder.generateJSON(account);
            request.setBody(body);
            Http http = new Http();
            response = http.send(request);
            if (response.getStatusCode() == 200) {
                B2C_SFMC_ConsumerReponseParser requestParser = new B2C_SFMC_ConsumerReponseParser();
                requestParser = B2C_SFMC_ConsumerReponseParser.parse(response.getBody());
                newReg.uuid = requestParser.data.attributes.uuid;
                newReg.uuidHash = requestParser.data.attributes.uuidHash;
            }
            }else{
                newReg.apiError = 'Please generate a valid access token::'+forNewReg.response;
            }
            return newReg;
        }Catch(Exception ex){
            return null;
        }
    }
    
     //Method for update existing customer with uuid
    public static String existingCustomerRegistration(){
        try{
            String result='';
            BearerResponse forExistingReg = B2C_SFMC_ConsumerRegistrationCallout.getBearerToken();
            if(String.isNotEmpty(forExistingReg.code) && forExistingReg.code=='200' && String.isNotEmpty(forExistingReg.response)){
                HttpRequest request = new HttpRequest();
                request.setEndpoint(System.Label.B2C_SFMC_URLStart+System.Label.B2C_SFMC_CustomerRegistrationUrl);
            
                request.setHeader('Content-Type', 'application/json');
                request.setHeader('Accept', 'application/json');    
                request.setHeader('Api-Key', System.Label.B2C_SFMC_api_key);
                request.setHeader('Api-Version', System.Label.B2C_SFMC_apiVersion);
            
                String authorizationHeader = 'Bearer ' +forExistingReg.response;
                request.setHeader('Authorization', authorizationHeader);
                request.setMethod('POST');
                String body = B2C_SFMC_ExistingConsumerRequestBuilder.generateJSON();
                //String body = B2C_SFMC_NewRegistrationRequestBody.registerWithEmail;
                request.setBody(body);
                Http http = new Http();
                HTTPResponse response = http.send(request);
                result = String.valueOf(response.getStatusCode())+'::'+ response.getStatus();
            }else{
                result = forExistingReg.code+'::'+forExistingReg.response;
            }
            return result;
        }Catch(Exception ex){
            return null;
        }
    }
    
    /**Inner class to store value of authentication**/
    public class BearerResponse{
        public string code;
        public string response;
    }
    /**Inner Class to store the response values of new consumer. **/
    public class NewRegistration{
        public String uuid;
        public String uuidHash;
        Public String apiError;
    }
    public BearerResponse bearerResponse;
    public NewRegistration newRegistrationdata;
}