/**
 * Created by jevgenisa on 23.07.2021.
 */

public virtual class PersonalDataService {
    class PersonalDataServiceException extends Exception{}
    public static final String BASE_URL = 'callout:PersonalData';

    /*
    protected virtual HttpResponse sendRequest(HttpRequest request){
        return new Http().send(request);
    }
    */

    protected virtual HttpResponse sendTokenRequest(HttpRequest request){
        return new Http().send(request);
    }

    class AccessTokenRequestDto{
        AccessTokenRequestDto(String password){
            this.password=password;
        }
        String password;
    }
    @TestVisible
    class AccessTokenResponseDto{
        public String token;
    }

    public virtual String getAccessToken(){
        return requestToken().token;
    }

    private AccessTokenResponseDto requestToken(){
        HttpRequest request = createAuthRequest('/api/auth');
        request.setBody(JSON.serialize(new AccessTokenRequestDto('{!HTMLENCODE($Credential.Password)}')));
        request.setMethod('POST');
        HttpResponse response = sendTokenRequest(request);
        if (response.getStatusCode()!=200)
            throw new PersonalDataServiceException('Request access token failed '+response.getStatusCode()+' - '+response.getBody());
        return (AccessTokenResponseDto) JSON.deserialize(response.getBody(), AccessTokenResponseDto.class);
    }


    private HttpRequest createAuthRequest(String endpoint) {
        HttpRequest request = new HttpRequest();
        request.setEndpoint(BASE_URL + endpoint);
        request.setHeader('Accept', 'application/json;charset=UTF-8');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        return request;
    }
/*
    private HttpRequest createPostRequest(String endpoint, String body) {
        HttpRequest request = createRequest(endpoint);
        request.setBody(body);
        request.setMethod('POST');
        return request;
    }

    private HttpRequest createRequest(String endpoint) {
        HttpRequest request = new HttpRequest();
        request.setEndpoint(BASE_URL + endpoint);
        request.setHeader('Accept', 'application/json;charset=UTF-8');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        request.setHeader('authtoken', getAccessToken());
        return request;
    }

*/
}