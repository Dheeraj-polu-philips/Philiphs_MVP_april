/**@Class Name: B2C_AI_UC5_AI_Suggestions_Callout
 * @description: This class used for UC5 AI Suggestions API callout.
 * @author:Chaithanya BL/Shrivastav Sanjeev
 * @date 07-11-2025
 */

public with sharing class B2C_AI_UC5_Suggestions_Callout {
    
public string serviceCallout = 'UC5-AI-Suggestions';
    
 public String makeCallout(String requestBody, String namedCredential, string recordID, String operation,String cardType) {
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
        String service = serviceCallout;
        try {
            res = http.send(req);
            statusCode = res.getStatusCode();
            responseBody = res.getBody();
           
            if (statusCode == 200) {
                // Log successful API call
                B2C_AI_API_Logging_Helper.logSuccess_UC5(recordID, requestBody, responseBody, correlationId, service, operation,cardType);
                return responseBody;
            }
            else {
                String errDesc = responseBody + String.ValueOf(statusCode);
                logError(requestBody, errDesc, service, recordID);
                return 'Callout failed: ' + statusCode;
            }
        }
        catch (Exception ex) {
            String errDesc = ex.getMessage() + statusCode;
            logError(requestBody, errDesc, service, recordID);
            return 'Callout failed: ' + ex.getMessage();
        }
    }

    public static void logError(String messageBody, String errorDescription, String external, String internalId) {
        try {
            Error_Log__c log = new Error_Log__c();
            log.Message_Body__c = messageBody;
            log.Error_Description__c = errorDescription;  
            log.External_System__c = external; 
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