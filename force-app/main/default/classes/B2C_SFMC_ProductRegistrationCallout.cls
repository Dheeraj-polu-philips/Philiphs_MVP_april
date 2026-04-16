public class B2C_SFMC_ProductRegistrationCallout {
	/**Method name : getBearerToken
	**Function : It generates the access token. In case of failure it will store the failure reason too.
	**Return type : BearerResponse. Which will return the code value and response. In case of success it will be code=200 and response= access_token
	**/
    public static BearerResponse getBearerToken(){
        BearerResponse r =new BearerResponse();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('callout:B2C_SFMC_MicroServiceAuthentication'+'/authorizationService/oauth2/token');
        request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        String body = System.Label.B2C_SFMC_ProductRegistrationAuthenticationBody;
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
    }
    /**Method name : newRegistration
	**Function : It takes access token from getBearerToken and fire the new registration callout. In case of failure it will store the failure reason too.
	**Return type : NewRegistration. Which is storing values from response. In case of failure apiError will have reason.
	**/
    public static NewRegistration newRegistration( Asset assetValue){
        NewRegistration newReg = new NewRegistration();
        BearerResponse forNewReg = B2C_SFMC_ProductRegistrationCallout.getBearerToken();
        if(String.isNotEmpty(forNewReg.code) && forNewReg.code=='200' && String.isNotEmpty(forNewReg.response)){
            HttpRequest request = new HttpRequest();
            request.setEndpoint(System.Label.B2C_SFMC_URLStart+System.Label.B2C_SFMC_NewProductRegistrationUrl);
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');
            request.setHeader('Api-Key', System.Label.B2C_SFMC_api_key);
            request.setHeader('Api-Version', System.Label.B2C_SFMC_apiVersion);
            
            String authorizationHeader = 'Bearer ' +forNewReg.response;
            request.setHeader('Authorization', authorizationHeader);
            request.setMethod('POST');
            String body = B2C_SFMC_NewProductRequestBuilder.generateJSON(assetValue);
            request.setBody(body);
            Http http = new Http();
            HTTPResponse response = http.send(request);
            if (response.getStatusCode() == 200 || response.getStatusCode() == 201) {
                B2C_SFMC_NewProductResponseParser requestParser = new B2C_SFMC_NewProductResponseParser();
                requestParser = B2C_SFMC_NewProductResponseParser.parse(response.getBody());
                newReg.productUuid = requestParser.data.id;
                newReg.userUuid = requestParser.data.attributes.userUuid;
                newReg.productId =requestParser.data.attributes.productId;
                newReg.catalog = requestParser.data.attributes.catalog;
                newReg.locale = requestParser.data.attributes.locale;
                newReg.micrositeId = requestParser.data.attributes.micrositeId;
                newReg.purchased = requestParser.data.attributes.purchased;
                newReg.serialNumber = requestParser.data.attributes.serialNumber;
                newReg.sector = requestParser.data.attributes.sector;
                newReg.created = requestParser.data.attributes.created;
            }
        }else{
            newReg.apiError = 'Please generate a valid access token::'+forNewReg.response;
        }
        return newReg;
    }
    
    
    public class BearerResponse{
        public string code;
        public string response;
    }
    public class NewRegistration{
        public String productUuid;
        public String userUuid;
		public String productId;
		public String catalog; 
		public String locale; 
		public String micrositeId; 
		public String purchased;
		public String serialNumber; 
		public String sector;
		public String created;
        Public String apiError;
    }
    public BearerResponse bearerResponse;
    public NewRegistration newRegistration;
}