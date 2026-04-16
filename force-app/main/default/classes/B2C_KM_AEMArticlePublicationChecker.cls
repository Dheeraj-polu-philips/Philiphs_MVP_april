/**
@Classname :       B2C_KM_AEMArticlePublicationChecker 
@Description :     This class supports callout to AEM publication tracker.
@Author:           Sujit Nirkhe
@Modified : 22/01/2020 - Created
**/
public class B2C_KM_AEMArticlePublicationChecker {
    public static B2C_KM_AEMArticlePublicationResp makeCallout(String locale)
    {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        B2C_KM_AEMArticlePublicationResp resp;
        String endpoint = System.Label.B2C_KM_AEMPublicationURL+locale;
        request.setEndpoint(endpoint);
        request.setMethod('GET');
        HttpResponse response = http.send(request);
        System.debug('response-----'+response);
        //If the request is successful, parse the JSON response.
        if (response.getStatusCode() == 200) {
            // Deserialize the JSON string into collections of primitive data types.
            resp = B2C_KM_AEMArticlePublicationResp.parse(response.getbody());
        }
        return resp;
    }
    

}