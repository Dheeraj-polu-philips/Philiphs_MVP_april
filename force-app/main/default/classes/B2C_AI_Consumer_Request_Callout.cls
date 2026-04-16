/**
@Classname :       B2C_AI_Consumer_Request_Callout
@Description :     This class is written to Callout for LWC component Request Summary Customer.
@Author:           Shrivatsa Sanjeev
**/
public with sharing class B2C_AI_Consumer_Request_Callout {
    public static final String NAMED_CREDENTIAL = 'AI_Request_Summary_Consumer';
    public static final String REQUEST='UC3-Consumer Request Summerization';
 
    public static ConsumerSummaryResponse processConsumerSummary(ConsumerSummaryRequest request,String messagingSessionId,String operation){
       		String requestBody = request.toJSON();
            String responseBody = makeCallout(requestBody, messagingSessionId,operation);
            if(responseBody != null && !responseBody.startsWith('Callout failed')){
            	ConsumerSummaryResponse response = (ConsumerSummaryResponse) JSON.deserialize(responseBody, ConsumerSummaryResponse.class);
                return response;
               
            }else{
               	ConsumerSummaryResponse response = (ConsumerSummaryResponse) JSON.deserialize(responseBody, ConsumerSummaryResponse.class);
                String errDesc = 'HTTP '+ ': ' + response;
                return response;
            }
         
    }
 
    /**
     * Private method to handle the HTTP callout with MessagingSession ID for logging
     */
    public static String makeCallout(String requestBody, String messagingSessionId,String operation) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:' + NAMED_CREDENTIAL);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(requestBody);
        req.setTimeout(120000);
        String correlationId = generateUUID();
        System.debug('Generated correlation-id: ' + correlationId);
        System.debug('Messaging Session Id-->'+messagingSessionId);
        req.setHeader('correlation-id', correlationId);
 
        Http http = new Http();
        HttpResponse res;
        Integer statusCode;
        String responseBody;
        String service = 'UC3-Consumer Request';
        try {
            res = http.send(req);
            statusCode = res.getStatusCode();
            responseBody = res.getBody();
            System.debug('Response: ' + responseBody);
 
            if (statusCode == 200) {
                B2C_AI_API_Logging_Helper.logSuccess(messagingSessionId, requestBody, responseBody, correlationId, service, operation);
                return responseBody;
            } else {
                String errDesc = 'HTTP ' + statusCode + ': ' + responseBody;
                logError(requestBody, errDesc, REQUEST, messagingSessionId);
                return 'Callout failed: ' + errDesc;
            }
        } catch (Exception ex) {
            String errDesc = ex.getMessage() + ' (Status: ' + statusCode + ')';
            logError(requestBody, errDesc, REQUEST, messagingSessionId);
            return 'Callout failed: ' + errDesc;
        }
    }
 
    /**
     * Method to log errors with internal ID
     */
    public static void logError(String messageBody, String errorDescription, String external, String internalId) {
        try {
            Error_Log__c log = new Error_Log__c();
            log.Message_Body__c = messageBody;
            log.Error_Description__c = errorDescription;  
            log.External_System__c = external;
            if(String.isNotBlank(internalId)) {
            log.B2C_AI_Messaging_Session__c = Id.valueOf(internalId);
           }
            system.debug('Error Desc '+log.Error_Description__c+
                        'External sys '+log.External_System__c+'Session Internal Id '+log.B2C_AI_Messaging_Session__c);
            insert log;
            system.debug('Log Id'+log.Id);
        } catch (Exception e) {
            System.debug('Failed to log error: ' + e.getMessage());
        }
    }
    
    
 
    // Request Wrapper Class
    public class ConsumerSummaryRequest {
        public List<List<String>> dialogue;
        public String customerLocale;
        public String agentIdentifier;
        public String communicationChannel;
        public String activityTimestamp;
        public String caseNumber;
        public String caseStatus;
 
        public ConsumerSummaryRequest() {
            this.dialogue = new List<List<String>>();
        }
        // Custom serialization to ensure correct field order
        public String toJSON() {
            String result = '{';
            result += '"dialogue":' + JSON.serialize(this.dialogue) + ',';
            result += '"customerLocale":"' + this.customerLocale + '",';
            result += '"agentIdentifier":"' + this.agentIdentifier + '",';
            result += '"communicationChannel":"' + this.communicationChannel + '",';
            result += '"activityTimestamp":"' + this.activityTimestamp + '",';
            result += '"caseNumber":"' + this.caseNumber + '",';
            result += '"caseStatus":"' + this.caseStatus + '"';
            result += '}';
            return result;
        }
    }
    // Response Wrapper Classes
    public class ConsumerSummaryResponse {
        public String customerLocale;
        public String summary;
        public TokenConsumption summarizationTokenConsumption;
        public List<ResponseIssue> summarizationIssues;
    }
    public class TokenConsumption {
        public Integer inputTokenCount;
        public Integer outputTokenCount;
        public Integer totalTokenConsumption;
    }
    public class ResponseIssue {
        public String issueCode;
        public String issueShortDescription;
        public String issueLongDescription;
    }
    public static String generateUUID() {
        // 128-bit AES key yields 16 bytes, hex length 32
        Blob randomBytes = Crypto.generateAesKey(128);
        String hex = EncodingUtil.convertToHex(randomBytes);
        // Format as 8-4-4-4-12
        return hex.substring(0, 8) + '-' + hex.substring(8, 12) + '-' + hex.substring(12, 16)
            + '-' + hex.substring(16, 20) + '-' + hex.substring(20, 32);
    }
    // Custom Exception
    public class CalloutException extends Exception {}
}