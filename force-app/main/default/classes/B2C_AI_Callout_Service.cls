/**
@Class Name:       B2C_AI_Callout_Service 
@Description :     This class used for UC1 AI translation.
@Author:           Chaithanya, Shrivatsa
@Last Modified:    31/Jul/2025   
**/

public with sharing class B2C_AI_Callout_Service {
    
    public String makeCallout(String requestBody, String namedCredential, string recordID,String operation) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:' + namedCredential);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        // Generate a string UUID for correlation ID header
        String correlationId = generateUUID();
       
        req.setHeader('correlation-id', correlationId);
        req.setBody(requestBody);
        req.setTimeout(120000);

        Http http = new Http();
        HttpResponse res;
        Integer statusCode;
        String responseBody;
        String service = 'UC1-Translation';
        try {
            res = http.send(req);
            statusCode = res.getStatusCode();
            responseBody = res.getBody();
           
            if (statusCode == 200) {
                
                // Log successful API call
                B2C_AI_API_Logging_Helper.logSuccess(recordID, requestBody, responseBody, correlationId,service,operation);
                return responseBody;
            }
            else{
             String  errDesc = responseBody+String.ValueOf(statusCode);
            logError(requestBody, errDesc , 'UC1-AI Translation',recordId);
            return 'Callout failed:';
            }
        }
        catch (Exception ex) {
            String  errDesc = ex.getMessage() + statusCode;
            logError(requestBody, errDesc , 'UC1-AI Translation',recordID);
            return 'Callout failed:';
          }

   
    }

     
    public static void logError(String messageBody, String errorDescription, String external, String internalId) {
      try {
        Error_Log__c log = new Error_Log__c();
        log.Message_Body__c = messageBody;
        log.Error_Description__c = errorDescription;  
        log.External_System__c=external; 
         if(String.isNotBlank(internalId)) {
            log.B2C_AI_Messaging_Session__c = Id.valueOf(internalId);
        }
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