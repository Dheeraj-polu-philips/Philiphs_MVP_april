/**
@Classname      :       B2C_KM_SearchLatestKnowledgeArticleTest
@Description    :       This class is written to cover the code of Apex class named B2C_KM_SearchLatestKnowledgeArticle.
@Author         :       Piyush Sharma - July 02, 2021
**/
/**
 * @Classname    : B2C_KM_SearchLatestKnowledgeArticleTest
 * @Description  : Covers B2C_KM_SearchLatestKnowledgeArticle class
 */
@IsTest
public class B2C_KM_SearchLatestKnowledgeArticleTest {

    @testSetup
    static void setupTestData() {
        // Create a test Knowledge Article
        
        Knowledge_Article__kav testArticle = new Knowledge_Article__kav();
        testArticle.Title = 'Test Article for Lookup';
        testArticle.UrlName = 'Test-Article-' + String.valueOf(System.now().getTime());
        testArticle.Article_category__c = 'Instructions';        
        testArticle.Issue_Type__c = 'Repair';     
        testArticle.Article_Ranking__c = '50'; 
        testArticle.Language = 'en_US';
        testArticle.Grant_Group__c = 'Woox';
        testArticle.Owner__c= Userinfo.getUserid();
        testArticle.Video1__c = 'https://example.com/video.mp4';          
        testArticle.Image1__c = 'https://example.com/Image.jpeg';  
        insert testArticle;
        
        Knowledge_Article__kav insertedTestkav = [Select id, KnowledgeArticleId from Knowledge_Article__kav where ID =: testArticle.Id];
        
        // Publish the article
       KbManagement.PublishingService.publishArticle(insertedTestkav.KnowledgeArticleId , true);  
    }

    @IsTest
    static void testFetchLookUpValues() {

        User testUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        System.runAs(testUser) {
            // Step 1: Fetch the created published Knowledge Article
            Knowledge_Article__kav kav = [
                SELECT Id, ArticleNumber, Title
                FROM Knowledge_Article__kav
                WHERE PublishStatus = 'Online'
                AND IsLatestVersion = true
                LIMIT 1
            ];

            // Step 2: Prepare exclude list (can be empty)
            List<sObject> excludeList = new List<sObject>();

            Test.startTest();

            // Step 3: Call the method
            List<sObject> result =
                B2C_KM_SearchLatestKnowledgeArticle.fetchLookUpValues(
                    kav.ArticleNumber,
                    'Knowledge_Article__kav',
                    excludeList
                );

            Test.stopTest();

            // Step 4: Assert result is not null
            System.assertNotEquals(null, result, 'Result should not be null');
        }
    }
}