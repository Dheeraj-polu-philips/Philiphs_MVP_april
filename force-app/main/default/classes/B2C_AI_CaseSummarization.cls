/**
@Classname :       B2C_AI_CaseSummarization
@Description :     This class is written to build request for LWC component Request Summary Case.
@Author:           Chaithanya BL
**/
public with sharing class B2C_AI_CaseSummarization {

     @AuraEnabled
    public static Case getCaseDetails(String recId) {
    List<Case> caseList = [SELECT Id, B2C_Case_Summary__c, Case_Domain__c, Case_Type__c, 
                           B2C_Case_Issue__c, Case_Reason__c, Case_Action_Resolution__c, 
                           B2C_Product_Category__c,B2C_Product_Case_Reason__c FROM Case WHERE Id = :recId limit 1];
	if (!caseList.isEmpty()) {
        system.debug('case'+caseList[0]);
        return caseList[0];
    } else {
        // Optionally throw a custom exception or return null
        throw new AuraHandledException('No Case found for the given Id.');
    }
}

@AuraEnabled
public static Boolean getdialogue(Id recId) {
    try {
        Boolean listner1 = false;
        Boolean listner2 = false;
        MessagingSession ms = [SELECT Id, B2C_AI_Original_Transcript__c,B2C_AI_Translated_Script__c  FROM MessagingSession WHERE Id = :recId LIMIT 1];
        if (ms.B2C_AI_Original_Transcript__c != '' && ms.B2C_AI_Original_Transcript__c !=null) {
            listner1 = true;
        }
        if (ms.B2C_AI_Translated_Script__c != ''&& ms.B2C_AI_Translated_Script__c != null) {
            listner2 = true;
        }
        return listner1 || listner2;
    } catch (Exception e) {
        throw new AuraHandledException(e.getMessage());
    }
}

    
    @AuraEnabled
    public static string getCaseId(Id recId){
        try {
             MessagingSession ms = [SELECT Id, CaseId FROM MessagingSession WHERE Id = :recId LIMIT 1];
             return ms.CaseId;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
 
public class CaseUpdateResponse {
    @AuraEnabled public Boolean success;
    @AuraEnabled public Id caseId;
    @AuraEnabled public String errorMessage;
    @AuraEnabled public List<String> failedFields;
}
    

@AuraEnabled
public static CaseUpdateResponse updateCaseSummary(CaseWrapper caseData, Id caseId,String subject) {
    CaseUpdateResponse response = new CaseUpdateResponse();
    response.failedFields = new List<String>();

    try {
        if (caseId == null || caseData == null) {
            response.success = false;
            response.errorMessage = 'Invalid input parameters.';
            return response;
        }

        Case caseToUpdate = [SELECT Id,CaseNumber,Subject, B2C_Case_Summary__c,B2C_Case_Summary_English__c, Case_Domain__c, Case_Type__c, 
                             B2C_Case_Issue__c, Case_Reason__c, Case_Action_Resolution__c, 
                             B2C_Product_Category__c,B2C_Product_Case_Reason__c,B2C_Summary_Agent__c,B2C_Summary_Date__c,OwnerId FROM Case WHERE Id = :caseId];                 
        
           String ownerId = String.valueOf(caseToUpdate.OwnerId);
          
          if(ownerId.startsWith('005')) { 
              caseToUpdate.B2C_Summary_Agent__c = caseToUpdate.OwnerId;
              } 
          else {
              MessagingSession ms = [SELECT Id, CaseId, OwnerId  FROM MessagingSession 
                                      WHERE CaseId = :caseToUpdate.Id  LIMIT 1];
              caseToUpdate.B2C_Summary_Agent__c = ms.OwnerId;
               
            }
        caseToUpdate.B2C_Summary_Date__c = Date.today();
        if (caseData.summaryEnglish != null) caseToUpdate.B2C_Case_Summary_English__c  = caseData.summaryEnglish;
        if (caseData.summary != null) caseToUpdate.B2C_Case_Summary__c = caseData.summary;
        if (caseData.domain != null) caseToUpdate.Case_Domain__c = caseData.domain;
        if (caseData.type != null) caseToUpdate.Case_Type__c = caseData.type;
        if (caseData.issue != null) caseToUpdate.B2C_Case_Issue__c = caseData.issue;
        if (caseData.reason != null) caseToUpdate.Case_Reason__c = caseData.reason;
        if (caseData.productCategory != null) caseToUpdate.B2C_Product_Category__c = caseData.productCategory;
        if (caseData.action != null) caseToUpdate.Case_Action_Resolution__c = caseData.action;
        if (caseData.productReason != null) caseToUpdate.B2C_Product_Case_Reason__c = caseData.productReason;
        if(caseData.subject!=null) caseToUpdate.Subject=caseToUpdate.CaseNumber+caseData.subject;
        // Perform partial update to capture any field-level errors
        Database.SaveResult saveResult = Database.update(caseToUpdate, false);
        if (saveResult.isSuccess()) {
            response.success = true;
            response.caseId = caseToUpdate.Id;
        } else {
            response.success = false;
            // Collect error message and failed fields
            Database.Error firstErr = saveResult.getErrors()[0];
            response.errorMessage = firstErr.getMessage();
            for (Database.Error err : saveResult.getErrors()) {
                for (String fld : err.getFields()) {
                    response.failedFields.add(fld);
                }
            }
        }

        return response;
    } catch (Exception e) {
        response.success = false;
        response.errorMessage = 'Unexpected Error: ' + e.getMessage();
        return response;
    }
}

 public class CaseWrapper {
    @AuraEnabled public String summaryAgent { get; set; }
    @AuraEnabled public DateTime summaryDate { get; set; }
    @AuraEnabled public String summary { get; set; }
    @AuraEnabled public String summaryEnglish { get; set; }
    @AuraEnabled public String domain { get; set; }
    @AuraEnabled public String type { get; set; }
    @AuraEnabled public String productCategory { get; set; }
    @AuraEnabled public String issue { get; set; }
    @AuraEnabled public String reason { get; set; }
    @AuraEnabled public String action { get; set; }
    @AuraEnabled public String productReason { get; set; }
    @AuraEnabled public String subject { get; set; }
}

    /**
     * @description Retrieves case comments for a messaging session
     * @param messagingSessionId The ID of the messaging session
     * @return CaseCommentsWrapper containing case data and comments
     */
    @AuraEnabled
    public static CaseCommentsWrapper getCaseComments(Id messagingSessionId) {
        try {
            // Get the messaging session with case ID
            List<MessagingSession> sessions = [
                SELECT Id, CaseId, Case.CaseNumber, Case.Subject 
                FROM MessagingSession 
                WHERE Id = :messagingSessionId 
                LIMIT 1
            ];
            
            if (sessions.isEmpty()) {
                return new CaseCommentsWrapper(null, new List<CaseComment>(), 'Messaging session not found.');
            }
            
            MessagingSession session = sessions[0];
            if (session.CaseId == null) {
                return new CaseCommentsWrapper(session, new List<CaseComment>(), 'No case associated with this messaging session.');
            }
            
            // Get case comments
            List<CaseComment> comments = [
                SELECT Id, CommentBody, CreatedDate, CreatedBy.Name, LastModifiedDate, LastModifiedBy.Name 
                FROM CaseComment 
                WHERE ParentId = :session.CaseId 
                ORDER BY CreatedDate DESC
            ];
            
            return new CaseCommentsWrapper(session, comments, null);
            
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving case comments: ' + e.getMessage());
        }
    }
    
    /**
     * @description Creates a new case comment
     * @param caseId The case ID
     * @param commentBody The comment text
     * @param isPublished Whether the comment is public
     * @return Success message
     */
    @AuraEnabled
    public static String createCaseComment(Id caseId, String commentBody) {
        try {
            if (String.isBlank(commentBody)) {
                throw new AuraHandledException('Comment body cannot be empty.');
            }
            
            if (caseId == null) {
                throw new AuraHandledException('Case ID is required.');
            }
            
            CaseComment newComment = new CaseComment(
                ParentId = caseId,
                CommentBody = commentBody.trim()
            );
            
            insert newComment;
            return 'Comment created successfully.';
            
        } catch (Exception e) {
            throw new AuraHandledException('Error creating comment: ' + e.getMessage());
        }
    }
    
    /**
     * @description Updates an existing case comment
     * @param commentId The comment ID
     * @param commentBody The updated comment text
     * @param isPublished Whether the comment is public
     * @return Success message
     */
    @AuraEnabled
    public static String updateCaseComment(Id commentId, String commentBody) {
        try {
            if (String.isBlank(commentBody)) {
                throw new AuraHandledException('Comment body cannot be empty.');
            }
            
            if (commentId == null) {
                throw new AuraHandledException('Comment ID is required.');
            }
            
            CaseComment commentToUpdate = new CaseComment(
                Id = commentId,
                CommentBody = commentBody.trim()
            );
            
            update commentToUpdate;
            return 'Comment updated successfully.';
            
        } catch (Exception e) {
            throw new AuraHandledException('Error updating comment: ' + e.getMessage());
        }
    }
    
    /**
     * @description Wrapper class for case comments data
     */
    public class CaseCommentsWrapper {
        @AuraEnabled public MessagingSession session { get; set; }
        @AuraEnabled public List<CaseComment> comments { get; set; }
        @AuraEnabled public String errorMessage { get; set; }
        
        public CaseCommentsWrapper(MessagingSession session, List<CaseComment> comments, String errorMessage) {
            this.session = session;
            this.comments = comments;
            this.errorMessage = errorMessage;
        }
    } 
 
}