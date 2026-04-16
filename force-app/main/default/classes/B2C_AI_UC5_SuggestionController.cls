/**@Class Name:B2C_AI_UC5_PinnedSuggestionController
 * @description Controller for managing pinned AI suggestions in UC5
 * @author:Chaithanya BL/Shrivastav Sanjeev
 * @date 07-11-2025
 */
public with sharing class B2C_AI_UC5_SuggestionController {
    
    
      @AuraEnabled
      public static String getMessageContext(Id recId){   
        if (recId == null) {
            return null;
        }
      List<MessagingSession> sessions = [
            SELECT id,B2C_AI_Context_UC5__c
            FROM MessagingSession
            WHERE Id = :recId
            LIMIT 1
        ];

        if (sessions.isEmpty()) {
            return null;
        }

        MessagingSession ms = sessions[0];
        return (ms.B2C_AI_Context_UC5__c != null) ? ms.B2C_AI_Context_UC5__c : null;
      
  }
    
      @AuraEnabled
  public static String getOwnerName(Id recId){   
        if (recId == null) {
            return null;
        }

        // Use a list to avoid QueryException when no rows are returned
        List<MessagingSession> sessions = [
            SELECT Owner.Name
            FROM MessagingSession
            WHERE Id = :recId
            LIMIT 1
        ];

        if (sessions.isEmpty()) {
            return null;
        }

        MessagingSession ms = sessions[0];
        return (ms.Owner != null) ? ms.Owner.Name : null;
    }
    @AuraEnabled
     public static Map<String, String> getCaseDetails(Id recId) {
        // Validate input
        if (recId == null) {
            return null;
        }

        // Query MessagingSession safely
        List<MessagingSession> sessions = [
            SELECT CaseId
            FROM MessagingSession
            WHERE Id = :recId
            LIMIT 1
        ];

        if (sessions.isEmpty() || sessions[0].CaseId == null) {
            return null;
        }

        Id caseId = sessions[0].CaseId;

        // Query Case summary (here we use Subject as "summary")
        // Replace Subject with Summary__c or Description if needed.
        List<Case> cases = [ SELECT Id, B2C_Case_Summary__c,Description  FROM Case WHERE Id = :caseId LIMIT 1 ];

        if (cases.isEmpty()) {
            return null;
        }

        Case c = cases[0];

        // Build map to return
        Map<String, String> result = new Map<String, String>();
        result.put('caseSubject', c.Description);
        result.put('caseSummary', c.B2C_Case_Summary__c); // change to c.Summary__c or c.Description if desired

        return result;
    }
   
    /**
     * @description Save a pinned suggestion to the database
     * @param suggestionId The unique ID of the suggestion
     * @param suggestionType The type of suggestion (Message or Guidance)
     * @param content The content of the suggestion
     * @param messagingSessionId The ID of the messaging session
     * @param additionalData Additional data in JSON format
     * @return String Success message
     */
    
    @AuraEnabled
    public static String saveSuggestion(
        String suggestionId,
        String suggestionType,
        String content,
        String messagingSessionId,
        String additionalData
    ) {
        try {
            // Validate input parameters
            if (String.isBlank(suggestionId) || String.isBlank(suggestionType) || 
                String.isBlank(content) || String.isBlank(messagingSessionId)) {
                throw new AuraHandledException('Required parameters cannot be null or empty');
            }
            
            // Check if suggestion already exists
            List<B2C_AI_UC5_Suggestion__c> existingSuggestions = [
                SELECT Id 
                FROM B2C_AI_UC5_Suggestion__c 
                WHERE Suggestion_Id__c = :suggestionId 
                AND Messaging_Session__c = :messagingSessionId
                LIMIT 1
            ];
            
            B2C_AI_UC5_Suggestion__c pinnedSuggestion;
            
            if (!existingSuggestions.isEmpty()) {
                // Update existing suggestion
                pinnedSuggestion = existingSuggestions[0];
                pinnedSuggestion.Suggestion_Content__c = content;
                pinnedSuggestion.Additional_Data__c = additionalData;
            } else {
                // Create new suggestion
                pinnedSuggestion = new B2C_AI_UC5_Suggestion__c(
                    Suggestion_Id__c = suggestionId,
                    Suggestion_Type__c = suggestionType,
                    Suggestion_Content__c = content,
                    Messaging_Session__c = messagingSessionId,
                    Additional_Data__c = additionalData
                );
            }
            
            upsert pinnedSuggestion;
            
            return 'Suggestion pinned successfully';
            
        } catch (Exception e) {
            
            System.debug('Error saving pinned suggestion: ' + e.getMessage());
            return null;
        }
    }
    
    /**
     * @description Load pinned suggestions for a messaging session
     * @param messagingSessionId The ID of the messaging session
     * @return List<B2C_AI_UC5_Suggestion__c> List of pinned suggestions
     */
   @AuraEnabled
    public static List<B2C_AI_UC5_Suggestion__c> loadSuggestions(String messagingSessionId) {
        try {
            if (String.isBlank(messagingSessionId)) {
                throw new AuraHandledException('Messaging session ID cannot be null or empty');
            }
            
            return [
                SELECT 
                    Id,
                    Suggestion_Id__c,
                    Suggestion_Type__c,
                    Suggestion_Content__c,
                    Messaging_Session__c,
                    Additional_Data__c,
                    CreatedDate
                FROM B2C_AI_UC5_Suggestion__c 
                WHERE Messaging_Session__c = :messagingSessionId
                ORDER BY CreatedDate DESC
            ];
            
        } catch (Exception e) {
            System.debug('Error loading pinned suggestions: ' + e.getMessage());
            throw new AuraHandledException('Failed to load pinned suggestions: ' + e.getMessage());
        }
    }
    
    /**
     * @description Delete a pinned suggestion
     * @param suggestionId The unique ID of the suggestion
     * @param messagingSessionId The ID of the messaging session
     * @return String Success message
     */
    @AuraEnabled
    public static String deleteSuggestion(String suggestionId, String messagingSessionId) {
        try {
            if (String.isBlank(suggestionId) || String.isBlank(messagingSessionId)) {
                throw new AuraHandledException('Required parameters cannot be null or empty');
            }
            
            List<B2C_AI_UC5_Suggestion__c> suggestionsToDelete = [
                SELECT Id 
                FROM B2C_AI_UC5_Suggestion__c 
                WHERE Suggestion_Id__c = :suggestionId 
                AND Messaging_Session__c = :messagingSessionId
            ];
            
            if (!suggestionsToDelete.isEmpty()) {
                delete suggestionsToDelete;
                return 'Suggestion unpinned successfully';
            } else {
                return 'Suggestion not found';
            }
            
        } catch (Exception e) {
            System.debug('Error deleting pinned suggestion: ' + e.getMessage());
            throw new AuraHandledException('Failed to delete pinned suggestion: ' + e.getMessage());
        }
    }
    
  @AuraEnabled
public static Map<String, Object> getUserInfoFromAccount(Id recId) {
    Map<String, Object> userInfo = new Map<String, Object>();

    try {
        MessagingSession session = [SELECT AccountId__c FROM MessagingSession WHERE Id = :recId LIMIT 1];

        if (session.AccountId__c != null) {
            Account account = [SELECT Id, PersonMobilePhone,UUID__c, PersonEmail,PersonHomePhone,PersonOtherPhone FROM Account WHERE Id = :session.AccountId__c LIMIT 1];
          
             userInfo.put('userId', String.isNotBlank(account.UUID__c) ? account.UUID__c : '');
             userInfo.put('userEmail', String.isNotBlank(account.PersonEmail) ? account.PersonEmail : '');
                
         // Collect phone numbers into a list
         List<String> phones = new List<String>();
         if (String.isNotBlank(account.PersonMobilePhone)) phones.add(account.PersonMobilePhone);
         if (String.isNotBlank(account.PersonHomePhone)) phones.add(account.PersonHomePhone);
         if (String.isNotBlank(account.PersonOtherPhone)) phones.add(account.PersonOtherPhone);

         // Join them with commas
        String phoneNumbers = String.join(phones, ',');
        userInfo.put('userPhone', phoneNumbers);
       }
    } catch (Exception e) {
        // Optionally log or handle the error
        userInfo.put('error', 'Unable to fetch user info: ' + e.getMessage());
    }

    return userInfo;
}

  
  @AuraEnabled
    public static B2C_Translation_Language__mdt getConsumerRegion(Id recId){
        try {
             
             MessagingSession ms = [SELECT Id,EndUserLanguage, B2C_AI_Consumer_Region__c FROM MessagingSession WHERE Id = :recId LIMIT 1];
                if (ms.B2C_AI_Consumer_Region__c != null) {
                 
            // Query the metadata for the matching language code
            List<B2C_Translation_Language__mdt> languages = [
                SELECT ID, B2C_Language__c, B2C_language_code__c, B2C_API_Language_Code__c,B2C_User_Locale_Code__c,B2C_isActive__c
 
                FROM B2C_Translation_Language__mdt 
                WHERE B2C_language_code__c = :ms.B2C_AI_Consumer_Region__c and B2C_isActive__c=true
            ];

            if (!languages.isEmpty()) {
                System.debug('Default language found: ' + languages[0].B2C_Language__c);
                return languages[0];
            } else {
                System.debug('No matching language found in metadata for EndUserLanguage: ' + ms.EndUserLanguage);
            }
        }

        // Fallback to default language if no match is found
        List<B2C_Translation_Language__mdt> fallbackLanguages = [
            SELECT ID, B2C_Language__c, B2C_language_code__c, B2C_API_Language_Code__c ,B2C_isActive__c
            FROM B2C_Translation_Language__mdt 
            WHERE B2C_language_code__c = 'en_US' and B2C_isActive__c=true
        ];

        if (!fallbackLanguages.isEmpty()) {
            return fallbackLanguages[0];
        } else {
            System.debug('No fallback language found in metadata.');
            return null;
        }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static string getAISuggestions(string requestBody, String namedCredential, String recordID, String operation,String cardType) {
        try {
            B2C_AI_UC5_Suggestions_Callout util = new B2C_AI_UC5_Suggestions_Callout();
            String response = util.makeCallout(requestBody, namedCredential, recordID, operation,cardType);
            system.debug('Response in UC5 AI Suggestions-->' + response);
            return response;
        } catch (Exception e) {
            throw new AuraHandledException('Error in getAISuggestions: ' + e.getMessage());
        }
    }
    
  
}