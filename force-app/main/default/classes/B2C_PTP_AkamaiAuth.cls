global class B2C_PTP_AkamaiAuth extends Auth.AuthProviderPluginClass {
    
    public String redirectUrl; // use this URL for the endpoint that the authentication provider calls back to for configuration
    private String key;
    private String secret;
    private String authUrl;    // application redirection to the UDI website for authentication and authorization
    private String accessTokenUrl; // uri to get the new access token from Unified Digital Identity  using the GET verb
    private String customMetadataTypeApiName; // api name for the custom metadata type created for this auth provider
    private String userAPIUrl; // api url to access the user in Unified Digital Identity
    private String scope;
    private String claims;
    private String uilocale;
    
    global String getCustomMetadataType() {
        return 'B2C_PTP_CustomAuthProvider__mdt';
    }
    
    global PageReference initiate(Map<string,string> authProviderConfiguration, String stateToPropagate) {
        
        authUrl = authProviderConfiguration.get('auth_url__c');
        key = authProviderConfiguration.get('client_id__c');
        redirectUrl = authProviderConfiguration.get('redirect_uri__c');
        scope = authProviderConfiguration.get('scope__c');
        //claims = authProviderConfiguration.get('claims__c');
        claims = '{ "userinfo": { "locale":null, "created_at": null, "consent_data_transfer.opted_in_at": null, "consent_data_usage.opted_in_at": null, "consent_terms_and_conditions.opted_in_at": null, "consent_email_marketing.opted_in": null, "consent_email_marketing.updated_at": null, "address.address1": null, "address.address2": null, "address.address3": null, "address.house_number": null, "address.locality": null, "address.country": null, "address.region": null, "address.postal_code": null, "phonenumbers.daytime": null, "phonenumbers.mobile": null, "phonenumbers.main": null, "sources": null, "uuid": null }, "id_token": { "locale":null, "created_at": null, "consent_data_transfer.opted_in_at": null, "consent_data_usage.opted_in_at": null, "consent_terms_and_conditions.opted_in_at": null, "consent_email_marketing.opted_in": null, "consent_email_marketing.updated_at": null, "address.address1": null, "address.address2": null, "address.address3": null, "address.house_number": null, "address.locality": null, "address.country": null, "address.region": null, "address.postal_code": null, "phonenumbers.daytime": null, "phonenumbers.mobile": null, "phonenumbers.main": null, "sources": null, "uuid": null }}';
        System.Debug('Here in '+ claims );
        uilocale = authProviderConfiguration.get('uilocale__c');
        //String url = authUrl + '?client_id='+ key +'&scope='+scope+'&response_type=code&redirect_uri='+ redirectUrl + '&state=' + stateToPropagate+'&ui_locales='+uilocale+'&claims='+claims+'&prompt=create';
        
        String url = authUrl + '?client_id='+ key +'&scope='+scope+'&response_type=code&redirect_uri='+ redirectUrl + '&state=' + stateToPropagate+'&ui_locales='+uilocale+'&claims='+claims;
        System.Debug('Here in Akamai'+url);
        return  new PageReference(url);
    }
    
    
    
    global Auth.AuthProviderTokenResponse handleCallback(Map<string,string> authProviderConfiguration, Auth.AuthProviderCallbackState state ) {
        try{
            key = authProviderConfiguration.get('client_id__c');
            secret = authProviderConfiguration.get('client_secret__c');
            accessTokenUrl = authProviderConfiguration.get('token_url__c');
            redirectURL = authProviderConfiguration.get('redirect_uri__c');
            
            System.debug('state=='+state);
            Map<String,String> queryParams = state.queryParameters;
            System.debug('queryParams=='+queryParams);
            
            String code = queryParams.get('code');
            String sfdcState = queryParams.get('state');
            
            system.debug(code);
            
            Http http = new Http();
            HttpRequest req = new HttpRequest();
            String url = accessTokenUrl;
            
            req.setEndpoint(url);
            req.setHeader('Content-Type','application/x-www-form-urlencoded');
            
            req.setMethod('POST');
            //UDI expects these values post'ed as if in a form
            req.setBody('client_id=' + key + '&client_secret=' + secret + '&redirect_uri=' + redirectURL + '&grant_type=authorization_code' + '&code=' + code);
            
            HTTPResponse res = http.send(req);
            String responseBody = res.getBody();
            System.Debug('hERE Check@@@@'+responseBody);
            
            Map<String, Object> responseMap = (Map<String, Object>)JSON.deserializeUntyped(responseBody);
            String token = (String)responseMap.get('access_token');
            String refreshtoken = (String)responseMap.get('refresh_token');
            return new Auth.AuthProviderTokenResponse('B2C_PTP_AkamaiAuth', token, refreshtoken, sfdcState);
        }
        catch (Exception e)
        {
            throw e;      
        }  
    }
    
    global Auth.UserData getUserInfo(Map<string,string> authProviderConfiguration, Auth.AuthProviderTokenResponse response) { 
        
        //Here the developer is responsible for constructing an Auth.UserData object
        String token = response.oauthToken;
        HttpRequest req = new HttpRequest();
        userAPIUrl = authProviderConfiguration.get('userinfo__c');
        // Unified Digital Identity requires access token in the query string
        
        req.setEndpoint(userAPIUrl + '?access_token=' + token);
        req.setHeader('Content-Type','application/json');
        req.setMethod('GET');
        
        Http http = new Http();
        HTTPResponse res = http.send(req);
        String responseBody = res.getBody();
        
        System.Debug('hERE Check@@@@646466'+responseBody);
        Map<String, Object> responseMap = (Map<String, Object>)JSON.deserializeUntyped(responseBody);
        
        String id = (String)responseMap.get('sub');
        String firstName = (String)responseMap.get('given_name');
        String lastName = (String)responseMap.get('family_name');
        String email= (String)responseMap.get('email');
        String loc = (String)responseMap.get('locale');
        
        Map<String, String> attrMap= new Map<String, String>();
        attrMap.put('email_verified',String.valueOf(responseMap.get('email_verified')));
        attrMap.put('sub',String.valueOf(responseMap.get('sub')));
        attrMap.put('gender',String.valueOf(responseMap.get('gender')));
        attrMap.put('birthdate',String.valueOf(responseMap.get('birthdate')));
        attrMap.put('phone number',String.valueOf(responseMap.get('phone_number')));
        attrMap.put('phone number verified',String.valueOf(responseMap.get('phone_number_verified')));
        attrMap.put('consent data transfer opted in at',String.valueOf(responseMap.get('consent_data_transfer.opted_in_at')));
        attrMap.put('consent terms and conditions.opted in at',String.valueOf(responseMap.get('consent_terms_and_conditions.opted_in_at')));
        attrMap.put('consent email marketing opted in',String.valueOf(responseMap.get('consent_email_marketing.opted_in')));
        attrMap.put('address1',String.valueOf(responseMap.get('address.address1')));
        attrMap.put('address2',String.valueOf(responseMap.get('address.address2')));
        attrMap.put('address3',String.valueOf(responseMap.get('address.address3')));
        attrMap.put('house number',String.valueOf(responseMap.get('address.house_number')));
        attrMap.put('locality',String.valueOf(responseMap.get('address.locality')));
        attrMap.put('country',String.valueOf(responseMap.get('address.country')));
        attrMap.put('region',String.valueOf(responseMap.get('address.region')));
        attrMap.put('postal code',String.valueOf(responseMap.get('address.postal_code')));
        attrMap.put('phone numbers daytime',String.valueOf(responseMap.get('phonenumbers.daytime')));
        attrMap.put('phone numbers mobile',String.valueOf(responseMap.get('phonenumbers.mobile')));
        attrMap.put('phonenumbers main',String.valueOf(responseMap.get('phonenumbers.main')));
        attrMap.put('locale',String.valueOf(responseMap.get('locale')));
        
        Auth.UserData authUser =new Auth.UserData(id,firstName,lastName,null,email,null,null,null,'B2C_PTP_AkamaiAuth',null,attrMap);
        System.Debug('Auth User'+authUser);   
        return  authUser;   
    }
    
}