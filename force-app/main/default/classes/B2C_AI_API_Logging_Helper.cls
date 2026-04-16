/**
@Class Name:       B2C_AI_API_Logging_Helper 
@Description :     This class used for UC1 AI translation.
@Author:           Chaithanya, Shrivatsa
@Last Modified:    31/Jul/2025   
**/
public with sharing class B2C_AI_API_Logging_Helper {
    /**
     * Logs successful API call details into WC_API_Logging__c
     */
    
    public static String featureRefresh = 'Refresh/Retry'; 
    public static String featureRequest = 'Request Summary'; 
    public static String featureCustomerRequest = 'Request Customer Summary';
    public static String featureAgentInput = 'Agent Input'; 
    public static String featureAgentUpdate = 'Agent Update'; 
    public static String featureQuality='Quality Feedback';
    
    
    public static Id logSuccess(String msgSessionId,String requestBody, String responseBody, String correlationId,String service,String operation) {
        try {
               
               WC_API_Logging__c apilog=new WC_API_Logging__c();
               apilog.WC_Request_Body__c = requestBody;
               apilog.WC_Response_Body__c = responseBody;
               apilog.B2C_AI_correlation_id__c = correlationId;
               apilog.Messaging_Session__c = msgSessionId;
               apilog.WC_Service__c = service;
 			   insert apilog;
               if(operation==featureRefresh || operation==featureRequest ||operation==featureCustomerRequest){  
            List<AI_Feedback__c> feedbackList = [
            SELECT Id, B2C_Messaging_Session__c,B2C_Log_Id__c,B2C_Feature_Clicked__c 
            FROM AI_Feedback__c 
            WHERE B2C_Messaging_Session__c = :msgSessionId AND B2C_Feature_Clicked__c=:operation AND (B2C_Log_Id__c=''OR B2C_Log_Id__c=NULL)  LIMIT 1];
            if (!feedbackList.isEmpty()) {
            AI_Feedback__c ai_Record = feedbackList[0];
            ai_Record.B2C_Log_Id__c = apilog.Id;
            update ai_Record; 
        }
       }
        return apilog.Id;
        } catch (Exception e) {
            System.debug('Failed to log API success: ' + e.getMessage());
            return null;
        }
    }
    //for uc5 AI Feedback creation and logging error
     public static Id logSuccess_UC5(
    String msgSessionId,
    String requestBody,
    String responseBody,
    String correlationId,
    String service,
    String operation,
    String cardType
){
    String agentSuggestion;
    String agentInput;
    String option;
    String fieldName;

    Map<String, Object> parsedMapResponse = new Map<String, Object>();
    Map<String, Object> parsedMapRequest  = new Map<String, Object>();
    Map<String, Object> suggestionMap     = new Map<String, Object>();
    List<Map<String, Object>> jsonData    = new List<Map<String, Object>>();

    try {
        // Create log record
        WC_API_Logging__c apilog = new WC_API_Logging__c();
        apilog.WC_Request_Body__c       = requestBody;
        apilog.WC_Response_Body__c      = responseBody;
        apilog.B2C_AI_correlation_id__c = correlationId;
        apilog.Messaging_Session__c     = msgSessionId;
        apilog.WC_Service__c            = service;
        insert apilog;

        // Parse payloads
        if (String.isNotBlank(responseBody)) {
            parsedMapResponse = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        }
        if (String.isNotBlank(requestBody)) {
            parsedMapRequest = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
        }

        // ---- Branch: Agent Input ----
        if(operation == featureAgentUpdate || operation ==featureAgentInput){
        if (operation == featureAgentInput) {
            agentInput = getString(parsedMapRequest, 'agentInput');
            suggestionMap   = getChildMap(parsedMapResponse, 'suggestion');
            agentSuggestion = getChildString(parsedMapResponse, 'suggestion', 'agentSuggestion');
            fieldName = 'Agent Input';
        }
        // ---- Branch: Agent Update ----
        else if (operation == featureAgentUpdate) {
            agentInput = getString(parsedMapRequest, 'suggestion');   // the original text to be updated
            option     = getString(parsedMapRequest, 'updateType');   // e.g., 'shorten'
            suggestionMap   = getChildMap(parsedMapResponse, 'updatedSuggestion');
            agentSuggestion = getChildString(parsedMapResponse, 'updatedSuggestion', 'agentSuggestion');
            
            // Field name based on 'type'
            if (cardType=='message') {
                fieldName = 'Message-' +option;
            } 
            if (cardType=='guidance') {
                fieldName = 'Guidance-' +option;
            } 
        }

         Map<String, Object> item = new Map<String, Object>{
                'isChanged' => true,
                'newValue'  => nvl(agentSuggestion),
                'oldValue'  => nvl(agentInput),
                'field'     => fieldName
                    
            };
            jsonData.add(item);

        // Tie to MessagingSession & save feedback
        MessagingSession ms = [
            SELECT Id, CaseId
            FROM MessagingSession
            WHERE Id = :msgSessionId
            LIMIT 1
        ];
        
        AI_Feedback__c feedback = new AI_Feedback__c();
        feedback.B2C_Messaging_Session__c = msgSessionId;
        feedback.B2C_Case__c              = ms.CaseId;
        feedback.B2C_Component__c         = 'Suggestion';
        feedback.B2C_Feature_Clicked__c   = fieldName;
        feedback.B2C_Attribute1__c        = JSON.serialize(jsonData); // your attri1 payload
        feedback.B2C_Log_Id__c            = apilog.Id;
        insert feedback;
    }
        return apilog.Id;
    } catch (Exception e) {
        System.debug('Failed to log API success: ' + e.getMessage());
        return null;
    }
}

/** Null-safe String */
private static String nvl(String s) { return (s == null) ? '' : s; }

/** Get a top-level string from a Map */
private static String getString(Map<String, Object> root, String key) {
    if (root == null) return null;
    Object v = root.get(key);
    return (v instanceof String) ? (String) v : null;
}

/** Get a child Map from a parent Map */
private static Map<String, Object> getChildMap(Map<String, Object> root, String key) {
    if (root == null) return null;
    Object v = root.get(key);
    return (v instanceof Map<String, Object>) ? (Map<String, Object>) v : null;
}

/** Get a string from a child map (parentKey.childKey) */
private static String getChildString(Map<String, Object> root, String parentKey, String childKey) {
    Map<String, Object> child = getChildMap(root, parentKey);
    if (child == null) return null;
    Object v = child.get(childKey);
    return (v instanceof String) ? (String) v : null;
}
}