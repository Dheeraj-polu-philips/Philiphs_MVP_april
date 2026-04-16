/**
* @ClassName 	: 	B2C_JanRainRestCallOut
* @Description 	: 	Calling API to get the data from JainRain.               
* @Author		:	Wipro
**/
public class B2C_JanRainRestCallOut {
    
    //getting account data from Jainrain using email as key field to fetch the data.
    public static String getDataFromJanRain(String emailID){
        try{
            B2C_JanRainSetting__c settings =  B2C_JanRainSetting__c.getInstance('JanRainSetting');
        	String endPointURL = settings.B2C_JanRainBaseURL__c;
        	String userId = settings.B2C_ID__c;
        	String clientSecret  = settings.B2C_Secret__c ;
       
        	HttpRequest req = new HttpRequest();
        	req.setEndpoint(endPointURL);
        	req.setMethod('POST'); 
        	req.setHeader('Content-Type','application/x-www-form-urlencoded'); 

        	Blob headerValue = Blob.valueOf(userId + ':' + clientSecret);
        	String authorizationHeader = 'Basic ' +
        	EncodingUtil.base64Encode(headerValue);
        	req.setHeader('Authorization', authorizationHeader);
        
        	String body = B2C_JanRainRestCallOut.getBody(settings, emailID);
        	req.setBody(body);
        	Http http = new Http();
        	HTTPResponse res = http.send(req);
            system.debug('res.getBody()  : '+res.getBody());           
            
        	return res.getBody();
        }Catch(Exception ex){
            return null;
        }
    }
    
    //generating request body
    public static String getBody(B2C_JanRainSetting__c settingDetails, string email){
        //Removed 'birthday' and 'gender' fields to fix 'INC4496243'
        String attributes = '["uuid","givenName","familyName","email","uuidHash","lastUpdated","created","primaryAddress","consentRecords","locale",';
    			attributes+= '"profiles.identifier","profiles.domain","lastLogin","visitedMicroSites","emailVerified","receiveMarketingEmail","marketingOptIn","hasCredentials"]';
         String payload = 'type_name=user'+'&key_attribute=email'
             +'&key_value='+'"'+email+'"'+'&attributes='+attributes;
        return payload;
    }

}