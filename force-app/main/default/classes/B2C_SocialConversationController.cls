/*
Name: B2C_SocialConversationController
Copyright © Philips
==========================================================================================================================================
Purpose: Optimized controller class for B2C Social Conversation Viewer LWC component
==========================================================================================================================================
Test Class:  B2C_SocialConversationControllerTest
History
VERSION     AUTHOR                  DATE             DETAIL
1.0        Naveen Singhal   	21-July-2024   Initial version
2.0        Naveen Singhal   	Jan-2025      Optimized with pagination

*****************************************************************************************************************************************/

public with sharing class B2C_SocialConversationController {
    
    // Constants
    private static final Integer DEFAULT_PAGE_SIZE = 50;
    private static final Integer MAX_PAGE_SIZE = 100;
    
    /**
     * @description Retrieves social media posts with pagination for all cases with same persona
     * @param caseId The ID of the case to retrieve posts for
     * @param pageSize Number of posts to retrieve per page (default 50)
     * @param lastPostDate Last post date for pagination (null for first page)
     * @return Map containing posts and pagination info
     */
    @AuraEnabled(cacheable=false)
    public static Map<String, Object> getSocialPostsByCase(Id caseId, Integer pageSize, DateTime lastPostDate) {
        try {
            // Validate case ID
            if (String.isBlank(caseId)) {
                return createEmptyResponse();
            }
            
            // Get related case IDs for the persona
            Set<Id> relatedCaseIds = getRelatedCaseIds(caseId);
            if (relatedCaseIds.isEmpty()) {
                return createEmptyResponse();
            }
            
            // Normalize page size
            if (pageSize == null || pageSize <= 0) {
                pageSize = DEFAULT_PAGE_SIZE;
            }
            if (pageSize > MAX_PAGE_SIZE) {
                pageSize = MAX_PAGE_SIZE;
            }
            
            // Build and execute query
            List<SproutSocialApp__Sprout_Social_Post__c> socialPosts;
            if (lastPostDate == null) {
                socialPosts = [
                    SELECT Id, Name, SproutSocialApp__Content__c, SproutSocialApp__IsOutbound__c,
                           SproutSocialApp__Provider__c, SproutSocialApp__ParentId__c, 
                           SproutSocialApp__PersonaId__c, SproutSocialApp__Message_Type__c, CreatedDate
                    FROM SproutSocialApp__Sprout_Social_Post__c
                    WHERE SproutSocialApp__ParentId__c IN :relatedCaseIds
                    ORDER BY CreatedDate DESC
                    LIMIT :pageSize
                ];
            } else {
                socialPosts = [
                    SELECT Id, Name, SproutSocialApp__Content__c, SproutSocialApp__IsOutbound__c,
                           SproutSocialApp__Provider__c, SproutSocialApp__ParentId__c, 
                           SproutSocialApp__PersonaId__c,SproutSocialApp__Message_Type__c, CreatedDate
                    FROM SproutSocialApp__Sprout_Social_Post__c
                    WHERE SproutSocialApp__ParentId__c IN :relatedCaseIds
                    AND CreatedDate < :lastPostDate
                    ORDER BY CreatedDate DESC
                    LIMIT :pageSize
                ];
            }
            
            // Prepare response
            Map<String, Object> response = new Map<String, Object>{
                'posts' => socialPosts,
                'hasMore' => socialPosts.size() == pageSize
            };
            
            if (!socialPosts.isEmpty()) {
                response.put('lastPostDate', socialPosts[socialPosts.size() - 1].CreatedDate);
            }
            
            return response;
            
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving social posts: ' + e.getMessage());
        }
    }
    
    /**
     * @description Retrieves conversation statistics for all cases with same persona
     */
    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getConversationStats(Id caseId) {
        try {
            // Validate case ID
            if (String.isBlank(caseId)) {
                return createEmptyStatsResponse();
            }
            
            Set<Id> relatedCaseIds = getRelatedCaseIds(caseId);
            if (relatedCaseIds.isEmpty()) {
                return createEmptyStatsResponse();
            }
            
            // Get aggregated stats
            List<AggregateResult> stats = [
                SELECT COUNT(Id) totalMessages,
                       COUNT_DISTINCT(SproutSocialApp__Provider__c) platformCount,
                       MAX(CreatedDate) lastMessageDate,
                       MIN(CreatedDate) firstMessageDate
                FROM SproutSocialApp__Sprout_Social_Post__c
                WHERE SproutSocialApp__ParentId__c IN :relatedCaseIds
            ];
            
            if (stats.isEmpty() || stats[0].get('totalMessages') == null) {
                return createEmptyStatsResponse();
            }
            
            AggregateResult stat = stats[0];
            Map<String, Object> result = new Map<String, Object>{
                'totalMessages' => stat.get('totalMessages'),
                'platformCount' => stat.get('platformCount'),
                'lastMessageDate' => stat.get('lastMessageDate'),
                'firstMessageDate' => stat.get('firstMessageDate')
            };
            
            // Get platform breakdown
            List<AggregateResult> platformStats = [
                SELECT SproutSocialApp__Provider__c platform, COUNT(Id) messageCount
                FROM SproutSocialApp__Sprout_Social_Post__c
                WHERE SproutSocialApp__ParentId__c IN :relatedCaseIds
                GROUP BY SproutSocialApp__Provider__c
            ];
            
            result.put('platformBreakdown', platformStats);
            return result;
            
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving conversation statistics: ' + e.getMessage());
        }
    }
    
    // PRIVATE HELPER METHODS
    
    /**
     * @description Gets all case IDs related to the same social persona
     */
    private static Set<Id> getRelatedCaseIds(Id caseId) {
        if (String.isBlank(caseId)) {
            return new Set<Id>();
        }
        
        // Get persona ID from case
        List<Case> cases = [
            SELECT B2C_Social_Persona__c
            FROM Case 
            WHERE Id = :caseId AND B2C_Social_Persona__c != null
            LIMIT 1
        ];
        
        if (cases.isEmpty()) {
            return new Set<Id>();
        }
        
        // Get all cases with same persona
        List<Case> relatedCases = [
            SELECT Id 
            FROM Case 
            WHERE B2C_Social_Persona__c = :cases[0].B2C_Social_Persona__c
        ];
        
        Set<Id> caseIds = new Set<Id>();
        for (Case relatedCase : relatedCases) {
            caseIds.add(relatedCase.Id);
        }
        
        return caseIds;
    }
    
    /**
     * @description Creates empty response for posts
     */
    private static Map<String, Object> createEmptyResponse() {
        return new Map<String, Object>{
            'posts' => new List<SproutSocialApp__Sprout_Social_Post__c>(),
            'hasMore' => false
        };
    }
    
    /**
     * @description Creates empty response for stats
     */
    private static Map<String, Object> createEmptyStatsResponse() {
        return new Map<String, Object>{
            'totalMessages' => 0,
            'platformCount' => 0,
            'platformBreakdown' => new List<AggregateResult>()
        };
    }
}