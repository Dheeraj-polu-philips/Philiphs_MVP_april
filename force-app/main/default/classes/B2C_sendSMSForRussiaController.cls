/*************************************************
@Classname :       B2C_SendSMSController
@Description :     This class is written to Send SMS for russia through SMS Gateway.
@Author:           Sayali Jogee US 2353803
Date:   		   25/11/2022
***********************************************/

public class B2C_sendSMSForRussiaController {
	
     public static String jsonData;
    
    public static String sendSMSGateway(String accPhoneNo, String message){
        try{
        String aphone = accPhoneNo.right(10);
        String ccode = accPhoneNo.replace(aphone,'');
        ccode = ccode.replace('+','');
        ccode = ccode.trim();
        Integer ConCode = Integer.valueOf(ccode);
        System.debug('accPhoneNo-->'+accPhoneNo);
        system.debug('ConCode-->'+ConCode);
        system.debug('aphone-->'+aphone);
        
        Http h = new Http();
        
        HttpRequest req = new HttpRequest();
        HTTPResponse res = new HTTPResponse();
        
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();    
        gen.writeStringField('PhoneNumber', aphone);
        gen.writeNumberField('CountryCode', ConCode);
        gen.writeStringField('Project', '89270803-F2FD-4189-90B4-130B57100E8D');
        gen.writeStringField('Message', message);
        gen.writeEndObject();
        jsonData = gen.getAsString();
            System.debug('Json Data - ' + jsonData);
        
        req.setEndpoint('callout:B2C_PhilipsOutboundSMSService/PHILIPSOutboundSMSGatewayService/Addrequest');
        system.debug('Endpoint detail --->'+req.getEndpoint());
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(jsonData);
        req.setTimeout(120000);
        System.debug('JSON Body'+req.getBody());
        
        if(!Test.isRunningTest()){
        	res = h.send(req);
        }else {
            res.setStatusCode(200);
        }
        String responseBody = res.getBody();
        system.debug('responseBody---->'+responseBody);
         system.debug('Status code---->'+res.getStatusCode());
         if (res.getStatusCode() == 200) {
           System.debug('OK');
             return 'Success';
        }else{
            system.debug('toString--->'+res.toString());
            String responseToString = res.toString();
            return responseToString;
        }
        }catch(Exception e){
            //return e.getStackTraceString();
            return e.getMessage();
        }
    }
}