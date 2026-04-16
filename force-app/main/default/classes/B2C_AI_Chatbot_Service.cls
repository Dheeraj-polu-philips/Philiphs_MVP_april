/**
@Class Name:       B2C_AI_Chatbot_Service 
@Description :     This class used for UC1 AI translation chatbot messages which calls the named credentials AI_Chatbot_Messages.
@Author:           Shrivatsa S
@Last Modified:    15/Nov/2025   
**/
public with sharing class B2C_AI_Chatbot_Service {

    public String makeCallout(String requestBody, String namedCredential, string recordID,String operation) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:' + namedCredential);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        // Generate a string UUID for correlation ID header
        String correlationId = generateUUID();
        System.debug('Generated correlation-id: ' + correlationId);
        System.debug('Messaging Session Id-->'+recordID);
        req.setHeader('correlation-id', correlationId);
        req.setBody(requestBody);
        req.setTimeout(120000);

        Http http = new Http();
        HttpResponse res;
        Integer statusCode;
        String responseBody;
        String service = 'UC1-Chatbot-Translation';
        try {
            res = http.send(req);
            statusCode = res.getStatusCode();
            responseBody = res.getBody();
            System.debug('Status code-->' + statusCode);
            System.debug('Response-->' + responseBody);

            if (statusCode == 200) {
                system.debug('@@200'+service);
                // Log successful API call
                B2C_AI_API_Logging_Helper.logSuccess(recordID, requestBody, responseBody, correlationId,service,operation);
                return responseBody;
            }
            else{
             String  errDesc = recordID+responseBody+String.ValueOf(statusCode);
            logError(requestBody, errDesc , 'UC1-AI Translation');
            return 'Callout failed:';
            }
        }
        catch (Exception ex) {
            String  errDesc = ex.getMessage() + statusCode;
            logError(requestBody, errDesc , 'UC1-AI Translation');
            return 'Callout failed:';
          }

   
    }

     
    public static void logError(String messageBody, String errorDescription, String external) {
      try {
        Error_Log__c log = new Error_Log__c();
        log.Message_Body__c = messageBody;
        log.Error_Description__c = errorDescription;  
        log.External_System__c=external; 
        insert log;
    } catch (Exception e) {
        System.debug('Failed to log error: ' + e.getMessage());
    }
}
/**
     * Generates a UUID string using a random AES key blob formatted as UUID.
     */
    public static String generateUUID() {
        // 128-bit AES key yields 16 bytes, hex length 32
        Blob randomBytes = Crypto.generateAesKey(128);
        String hex = EncodingUtil.convertToHex(randomBytes);
        // Format as 8-4-4-4-12
        return hex.substring(0, 8) + '-' + hex.substring(8, 12) + '-' + hex.substring(12, 16)
            + '-' + hex.substring(16, 20) + '-' + hex.substring(20, 32);
    
}
}