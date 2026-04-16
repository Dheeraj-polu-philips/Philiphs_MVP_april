/**
@Class Name:       B2C_AICaseSummarizationService_Callout 
@Description :     To make callout for LWC Case request summary
@Author:           Shrivatsa Sanjeev
**/
public with sharing class B2C_AICaseSummarizationService_Callout {
    private static final String NAMED_CREDENTIAL = 'AI_Case_Summarize';
    private static final String UC3 = 'UC3-Case Summerization';
    
    
    
    /**
     * Main method to perform case summarization and categorization with MessagingSession ID for logging
     */
    public static CaseSummarizationResponse processCaseSummarization(CaseSummarizationRequest request, String messagingSessionId,String operation) {
        
            String requestBody = request.toJSON();
           
            
            String responseBody = makeCallout(requestBody, messagingSessionId,operation);
            System.debug('Raw Response Body: ' + responseBody);
            
            if (responseBody != null && !responseBody.startsWith('Callout failed:')) {
                 CaseSummarizationResponse response = (CaseSummarizationResponse) JSON.deserialize(responseBody, CaseSummarizationResponse.class);
                 return response;
            }else {
                CaseSummarizationResponse response = (CaseSummarizationResponse) JSON.deserialize(responseBody, CaseSummarizationResponse.class);
                String errDesc = 'HTTP '+ ': ' + response;
                return response;
            }
        }
    
    
    /**
     * Helper method to create dialogue entries
     */
    public static List<String> createDialogueEntry(String speaker, String message) {
        return new List<String>{speaker, message};
    }
    
   
    /**
     * Private method to handle the HTTP callout with MessagingSession ID for logging
     */
    private static String makeCallout(String requestBody, String messagingSessionId,String operation) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:' + NAMED_CREDENTIAL);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(requestBody);
        req.setTimeout(120000);
        String correlationId = generateUUID();
      
        req.setHeader('correlation-id', correlationId);

        Http http = new Http();
        HttpResponse res;
        Integer statusCode;
        String responseBody;
        String service = 'UC3-Case Summarization';
        try {
            res = http.send(req);
            statusCode = res.getStatusCode();
            responseBody = res.getBody();
           

            if (statusCode == 200) {
                B2C_AI_API_Logging_Helper.logSuccess(messagingSessionId, requestBody, responseBody, correlationId,service,operation);
                return responseBody;
            } else {
                String errDesc = 'HTTP ' + statusCode + ': ' + responseBody;
                logError(requestBody, errDesc, UC3, messagingSessionId);
                return 'Callout failed: ' + errDesc;
            }
        } catch (Exception ex) {
            String errDesc = ex.getMessage() + ' (Status: ' + statusCode + ')';
            logError(requestBody, errDesc, UC3, messagingSessionId);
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
            if (String.isNotBlank(internalId)) {
                log.B2C_AI_Messaging_Session__c = internalId;
            }
            insert log;
        } catch (Exception e) {
            System.debug('Failed to log error: ' + e.getMessage());
        }
    }
    
    /**
     * Static helper method for JSON serialization
     */
    public static String safeJSONSerialize(Object obj) {
        return JSON.serialize(obj);
    }
    
    // Request Wrapper Classes
    public class CaseSummarizationRequest {
        public List<List<String>> dialogue;
        public String agentLocale;
        public String customerLocale;
        public String agentIdentifier;
        public String communicationChannel;
        public String activityTimestamp;
        public SummarizationRequest summarizationRequest;
        public CategorizationRequest categorizationRequest;
        
        public CaseSummarizationRequest() {
            this.dialogue = new List<List<String>>();
        }
        
        // Custom serialization to ensure correct field order
        public String toJSON() {
            // Use manual string building to guarantee field order
            String result = '{';
            result += '"dialogue":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.dialogue) + ',';
            result += '"agentLocale":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.agentLocale) + ',';
            result += '"customerLocale":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.customerLocale) + ',';
            result += '"agentIdentifier":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.agentIdentifier) + ',';
            result += '"communicationChannel":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.communicationChannel) + ',';
            result += '"activityTimestamp":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.activityTimestamp) + ',';
            result += '"summarizationRequest":' + this.summarizationRequest.toJSON() + ',';
            result += '"categorizationRequest":' + this.categorizationRequest.toJSON();
            result += '}';
            return result;
        }
    }
    
    public class SummarizationRequest {
        public String baseLocale;
        public PreviousSummary previousSummary;
        public String agentNotes;
        
        // Custom serialization to ensure correct field order
        public String toJSON() {
            String result = '{';
            result += '"baseLocale":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.baseLocale) + ',';
            result += '"previousSummary":' + this.previousSummary.toJSON() + ',';
            result += '"agentNotes":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.agentNotes);
            result += '}';
            return result;
        }
    }
    
    public class PreviousSummary {
        public String summaryInBaseLocale;
        public String summaryInAgentLocale;
        public String agentLocale;
        public String caseDescription;
        
        // Custom serialization to ensure correct field order
        public String toJSON() {
            String result = '{';
            result += '"summaryInBaseLocale":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.summaryInBaseLocale) + ',';
            result += '"summaryInAgentLocale":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.summaryInAgentLocale) + ',';
            result += '"agentLocale":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.agentLocale);
            result += '}';
            return result;
        }
    }
    // Wrapper for previous categorization fields
    public class PreviousCategorization {
        public String caseDomain;
        public String caseType;
        public String caseIssue;
        public String caseReason;
        public String caseActionResolution;
        public String productCategory;
        public String productCaseReason;

        public String toJSON() {
            String result = '{';
            result += '"caseDomain":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.caseDomain) + ',';
            result += '"caseType":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.caseType) + ',';
            result += '"caseIssue":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.caseIssue) + ',';
            result += '"caseReason":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.caseReason) + ',';
            result += '"caseActionResolution":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.caseActionResolution) + ',';
            result += '"productCategory":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.productCategory) + ',';
            result += '"productCaseReason":' + B2C_AICaseSummarizationService_Callout.safeJSONSerialize(this.productCaseReason);
            result += '}';
            return result;
        }
    }
    
    public class CategorizationRequest {
        public PreviousCategorization previousCategorization;

        // Custom serialization to ensure correct field order
        public String toJSON() {
            String result = '{';
            result += '"previousCategorization":' + this.previousCategorization.toJSON();
            result += '}';
            return result;
        }
    }
    
   // Response Wrapper Classes
public class CaseSummarizationResponse {
    public Categorization categorization;
    public Summarization summarization;
    public List<ResponseIssue> issues;
    public TokenConsumption tokenConsumption;
}

public class Categorization {
    public String agentLocale;
    public CategorizedDialogue categorizedDialogue;
    public TokenConsumption categorizationTokenConsumption;
    public List<ResponseIssue> categorizationIssues;
}

public class CategorizedDialogue {
    public String caseDomain;
    public String caseType;
    public String caseIssue;
    public String caseReason;
    public String caseActionResolution;
    public String productCategory;
    public String productCaseReason;
}

public class Summarization {
    public String agentLocale;
    public String summaryInAgentLocale;
    public String baseLocale;
    public String summaryInBaseLocale;
    public TokenConsumption summarizationTokenConsumption;
    public TokenConsumption translationTokenConsumption;
    public List<ResponseIssue> summarizationIssues;
}

// Add ResponseIssue class for the issues array
public class ResponseIssue {
    public String issueCode;
    public String issueShortDescription;
    public String issueLongDescription;
}

// Updated TokenConsumption class
public class TokenConsumption {
    public Integer inputTokenCount;
    public Integer outputTokenCount;
    public Integer totalTokenConsumption;
    public Integer maskingInputTokens;
    public Integer safetyInputTokens;
    public List<MappedProduct> mappedProducts;
}

// Represents a single mapped product item returned by translationTokenConsumption
public class MappedProduct {
    public String original;
    public String translated;
    public String ctn;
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