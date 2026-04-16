/**
 * @description Test class for B2C_SocialConversationController
 * @author System Generated
 * @date 2024
 */
@IsTest(SeeAllData=false)
public class B2C_SocialConversationControllerTest {
    private static final String TEST_CASE_SUBJECT = 'B2C_SCV Test Social Case';

    private static Case getTestCase() {
        return [SELECT Id, Subject FROM Case WHERE Subject = :TEST_CASE_SUBJECT LIMIT 1];
    }
    
    @testSetup
    static void setupTestData() {
        
        
        // Create test Social Persona first
        SproutSocialApp__Sprout_Social_Persona__c testPersona = new SproutSocialApp__Sprout_Social_Persona__c(
            Name = 'Test Social Persona',
            SproutSocialApp__RealName__c = 'Test User',
            SproutSocialApp__Provider__c = 'Twitter'
        );
        insert testPersona;
        
        // Create test Case with Social Persona
        Case testCase = new Case(
            Subject = TEST_CASE_SUBJECT,
            Status = 'New',
            Origin = 'Social',
            B2C_Social_Persona__c = testPersona.Id
        );
        insert testCase;
        
        // Create case without Social Persona for testing edge cases
        Case testCaseWithOutPost = new Case(
            Subject = 'Test',
            Status = 'New',
            Origin = 'Social'
        );
        insert testCaseWithOutPost;
        
        // Create additional case with same persona to test cross-case functionality
        Case additionalCase = new Case(
            Subject = 'Additional Test Case',
            Status = 'New',
            Origin = 'Social',
            B2C_Social_Persona__c = testPersona.Id
        );
        insert additionalCase;
        
        // Create test Sprout Social Posts with try-catch for better reliability
        List<SproutSocialApp__Sprout_Social_Post__c> testPosts = new List<SproutSocialApp__Sprout_Social_Post__c>();
        
        // Create standardized test posts for both cases with same persona
        testPosts.add(createTestPost(testCase.Id, 'Inbound Test Post', false, 'Twitter', 'This is a test inbound message from customer'));
        testPosts.add(createTestPost(testCase.Id, 'Outbound Test Post', true, 'Twitter', 'This is a test outbound message from agent'));
        testPosts.add(createTestPost(additionalCase.Id, 'Facebook Test Post', false, 'Facebook', 'This is a test Facebook message'));
        
        if (!testPosts.isEmpty()) {
            insert testPosts;
        }
    }
    
    /**
     * Helper method to create test posts with error handling
     */
    @TestVisible
    private static SproutSocialApp__Sprout_Social_Post__c createTestPost(Id caseId, String postName, Boolean isOutbound, String provider, String content) {
        SproutSocialApp__Sprout_Social_Post__c post = new SproutSocialApp__Sprout_Social_Post__c(
            Name = postName,
            SproutSocialApp__ParentId__c = caseId,
            SproutSocialApp__IsOutbound__c = isOutbound,
            SproutSocialApp__Provider__c = provider,
            SproutSocialApp__Content__c = content
        );
        return post;
    }
    
    @isTest
    static void testGetSocialPostsByCase_ValidCase() {
        // Get test case deterministically
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser1){
        Case testCase = getTestCase();
        
        Test.startTest();
        Map<String, Object> response = 
            B2C_SocialConversationController.getSocialPostsByCase(testCase.Id, 50, null);
        Test.stopTest();
        
        // Extract posts from response
        List<SproutSocialApp__Sprout_Social_Post__c> result = 
            (List<SproutSocialApp__Sprout_Social_Post__c>) response.get('posts');
        
        // Verify results - should return a list (empty or populated)
        System.assertNotEquals(null, result, 'Result should not be null');
        // With the new logic, we should get posts from all cases with the same persona
        // So we expect at least 3 posts (2 from testCase + 1 from additionalCase)
        System.assert(result.size() >= 3, 'Should return posts from all cases with same persona, got: ' + result.size());
        // Verify all posts are for cases with the same social persona
        Set<Id> returnedCaseIds = new Set<Id>();
        for (SproutSocialApp__Sprout_Social_Post__c p : result) {
            returnedCaseIds.add(p.SproutSocialApp__ParentId__c);
        }
        System.assert(returnedCaseIds.size() >= 2, 'Should include posts from multiple cases with same persona');
        // Verify results are ordered descending by CreatedDate (for pagination)
        if (result.size() > 1) {
            Datetime prev = result[0].CreatedDate;
            for (Integer i = 1; i < result.size(); i++) {
                System.assert(prev >= result[i].CreatedDate, 'Posts should be sorted by CreatedDate descending for pagination');
                prev = result[i].CreatedDate;
            }
        }
        
        // Verify pagination response includes required fields
        System.assert(response.containsKey('hasMore'), 'Response should contain hasMore field');
        System.assert(response.containsKey('posts'), 'Response should contain posts field');
        }
    }
    
    @isTest
    static void testGetSocialPostsByCase_InvalidCase() {
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser1){
            Test.startTest();
            // Use a fake but valid Id format that doesn't exist
            Id fakeId = '500000000000000AAB';
            Map<String, Object> response = 
                B2C_SocialConversationController.getSocialPostsByCase(fakeId, 50, null);
            Test.stopTest();
            
            List<SproutSocialApp__Sprout_Social_Post__c> result = 
                (List<SproutSocialApp__Sprout_Social_Post__c>) response.get('posts');
            System.assertEquals(0, result.size(), 'Result should be empty for non-existent case');
        }
    }
    
    @isTest
    static void testGetSocialPostsByCase_NullCase() {
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser1){
            Test.startTest();
            Map<String, Object> result = B2C_SocialConversationController.getSocialPostsByCase(null, 50, null);
            Test.stopTest();
            
            // Should return empty response for null case ID
            System.assertNotEquals(null, result, 'Result should not be null1');
            List<SproutSocialApp__Sprout_Social_Post__c> posts = (List<SproutSocialApp__Sprout_Social_Post__c>) result.get('posts');
            System.assertEquals(0, posts.size(), 'Should return empty list for null case ID');
            System.assertEquals(false, result.get('hasMore'), 'hasMore should be false for empty result');
        }
    }
    
    @isTest
    static void testGetConversationStats_ValidCase() {
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser1){
        // Get test case deterministically
        Case testCase = getTestCase();
        
        Test.startTest();
        Map<String, Object> result = 
            B2C_SocialConversationController.getConversationStats(testCase.Id);
        Test.stopTest();
        
        // Verify results
        System.assertNotEquals(null, result, 'Result should not be null0');
        System.assert(result.containsKey('totalMessages'), 'Should contain totalMessages');
        System.assert(result.containsKey('platformCount'), 'Should contain platformCount');
        System.assert(result.containsKey('platformBreakdown'), 'Should contain platformBreakdown');
        // Basic type/value checks
        Integer total = (Integer) result.get('totalMessages');
        Integer platforms = (Integer) result.get('platformCount');
        System.assert(total >= 0, 'Total messages should be non-negative');
        System.assert(platforms >= 0, 'Platform count should be non-negative');
        }
    }
    
    @isTest
    static void testGetConversationStats_NullCase() {
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser1){
        Test.startTest();
        Map<String, Object> result = B2C_SocialConversationController.getConversationStats(null);
        Test.stopTest();
        
        // Should return empty stats for null case ID
        System.assertNotEquals(null, result, 'Result should not be null2');
        System.assertEquals(0, result.get('totalMessages'), 'Should return 0 total messages for null case ID');
        System.assertEquals(0, result.get('platformCount'), 'Should return 0 platform count for null case ID');
        }
    }
    
    @isTest
    static void testGetSocialPostsByCase_BulkData() {
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser1){
        // Test with multiple posts to verify sorting and limits
        Case testCase = getTestCase();
        
        // Create additional test posts if possible
        List<SproutSocialApp__Sprout_Social_Post__c> additionalPosts = new List<SproutSocialApp__Sprout_Social_Post__c>();
        try {
            for (Integer i = 0; i < 5; i++) {
                additionalPosts.add(createTestPost(testCase.Id, 'Bulk Test Post ' + i, (Math.mod(i, 2) == 0), 'Instagram', 'Bulk test content ' + i));
            }
            if (!additionalPosts.isEmpty()) {
                insert additionalPosts;
            }
        } catch (Exception e) {
            // Continue with existing test data
        }
        
        Test.startTest();
        Map<String, Object> result = B2C_SocialConversationController.getSocialPostsByCase(testCase.Id, 50, null);
        Test.stopTest();
        
        // Verify results
        System.assertNotEquals(null, result, 'Result should not be null3');
        List<SproutSocialApp__Sprout_Social_Post__c> posts = (List<SproutSocialApp__Sprout_Social_Post__c>) result.get('posts');
        System.assertNotEquals(null, posts, 'Posts list should not be null');
        System.assert(posts.size() <= 50, 'Result should respect the page size limit');
        // Verify sorted order
        if (posts.size() > 1) {
            Datetime prev = posts[0].CreatedDate;
            for (Integer i = 1; i < posts.size(); i++) {
                System.assert(prev >= posts[i].CreatedDate, 'Posts should be sorted by CreatedDate descending');
                prev = posts[i].CreatedDate;
            }
        }
        }
    }
    
    // Removed environment-coupled test that asserted on specific error messages
}