/**
@Classname :       B2C_HybrisOAuthResponse
@Description :     This class is written to parse the response recieved after authentication as JSON to apex wrapper.
@Author:           Anjali Shukla
@Last Modified:    14/09/2017
**/
public class B2C_HybrisOAuthResponse {
    public String access_token;
    public String token_type;
    public String refresh_token;
    public Integer expires_in;
    public String scope;
    public static B2C_HybrisOAuthResponse parse(String json) {
        return (B2C_HybrisOAuthResponse) System.JSON.deserialize(json, B2C_HybrisOAuthResponse.class);
    }
}