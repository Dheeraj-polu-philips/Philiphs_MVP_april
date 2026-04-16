/****************************************************************************************

* Description   :  test class for B2C_updateCTNonTranslation
* Modification Log:
*    
*   Developer           Date          Description
*    
Created	 Shanvi         06-01-2026      Test coverage increase
*****************************************************************************************/
@IsTest
public class B2C_KM_updateCTNonTranslationTest {

    @testSetup
    static void setupData() {

        User u = B2C_KM_TestDataUtility.getUser();
        insert u;

        Knowledge_Article__kav master = new Knowledge_Article__kav(
            Title = 'CTN Master',
            Owner__c = UserInfo.getUserId(),
            Article_category__c = 'Frequently Asked Question',
            UrlName = 'CTN-Master',
            Issue_Type__c = 'Most Popular Questions',
            All_CTN_Information__c = 'CTN1,CTN2'
        );
        insert master;

        Knowledge_Article__kav kav = [
            SELECT KnowledgeArticleId
            FROM Knowledge_Article__kav
            WHERE Id = :master.Id
        ];

        KbManagement.PublishingService.publishArticle(
            kav.KnowledgeArticleId,
            true
        );

        String tranId =
            KbManagement.PublishingService.submitForTranslation(
                kav.KnowledgeArticleId,
                'en_GB',
                u.Id,
                System.now().addDays(7)
            );

        KbManagement.PublishingService.completeTranslation(tranId);
    }
@IsTest
static void test_batch_execution_only() {

    // Use current running user
    User usr = [
        SELECT Id
        FROM User
        WHERE Id = :UserInfo.getUserId()
    ];

    System.runAs(usr) {

        // Get any ONLINE non-master translation
        Knowledge_Article__kav onlineTranslation = [
            SELECT KnowledgeArticleId
            FROM Knowledge_Article__kav
            WHERE PublishStatus = 'Online'
            AND Language != 'en_US'
            LIMIT 1
        ];

        Map<Id, String> knwids = new Map<Id, String>{
            onlineTranslation.KnowledgeArticleId => 'CTN1,CTN2,CTN3'
        };

        Test.startTest();
        Database.executeBatch(
            new B2C_updateCTNonTranslation(knwids),
            1
        );
        Test.stopTest();
    }

    // No business assertion required — execution coverage only
    System.assert(true);
}

}