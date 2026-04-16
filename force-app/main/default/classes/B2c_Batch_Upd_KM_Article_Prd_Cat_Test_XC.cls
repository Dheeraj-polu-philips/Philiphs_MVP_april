/****************************************************************************************
* Create Date   :   13-Jul-2025
* Description   :   Test Class to call B2c_Batch_Upd_KM_Article_Product_Cat_XC 
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Shanvi        17 Jul 2025       Created  
*****************************************************************************************/

@isTest
public class B2c_Batch_Upd_KM_Article_Prd_Cat_Test_XC {
  private static UserRole createTestRole() {
    UserRole ur = new UserRole(
        Name = 'Philips',
        DeveloperName = 'Philips'
    );
    insert ur;
    return ur;
}

    private static User createTestUser() {
        Profile sysAdminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User u = new User(
            ProfileId = sysAdminProfile.Id,
            LastName = 'TestUser',
            Email = 'user' + System.currentTimeMillis() + '@example.com',
            Username = 'user' + System.currentTimeMillis() + '@example.com',
            CompanyName = 'TestCo',
            Title = 'Tester',
            Alias = 'tester',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            UserPermissionsKnowledgeUser = true
        );
        insert u;
        return u;
    }

    private static void insertProductCategoryMapping() {
        insert new MAG_Product_Category_Mapping__c(
            Product_Group__c = 'Air_cleaners',
            MAG_Code__c = 'E92'
        );
    }

 @isTest
static void testBatchRunsWithPBActive() {

    UserRole ur = createTestRole();
    User u = createTestUser();
    u.UserRoleId = ur.Id;
    update u;

    System.runAs(u) {
        insertProductCategoryMapping();

        Knowledge_Article__kav draftKav = new Knowledge_Article__kav(
            Title = 'PB Test Article',
            UrlName = 'pb-test-' + System.currentTimeMillis(),
            Article_category__c = 'Instructions',
            Main_Article_Group_Code__c = 'E92',
            Issue_Type__c = 'Audio',
            Grant_Group__c = 'Philips',
            Business_Group_Code__c = '9999',
            Language = 'en_US'
        );
        insert draftKav;

        draftKav = [
            SELECT Id, KnowledgeArticleId
            FROM Knowledge_Article__kav
            WHERE Id = :draftKav.Id
        ];

        KbManagement.PublishingService.publishArticle(
            draftKav.KnowledgeArticleId, true
        );

        Test.startTest();
        Database.executeBatch(
            new B2c_Batch_Upd_KM_Article_Product_Cat_XC(), 1
        );
        Test.stopTest();

        List<Knowledge_Article__DataCategorySelection> results = [
            SELECT DataCategoryGroupName, DataCategoryName
            FROM Knowledge_Article__DataCategorySelection
            WHERE ParentId = :draftKav.Id
        ];

        Boolean hasInstructions = false;
        Boolean hasAirCleaners = false;

        for (Knowledge_Article__DataCategorySelection dc : results) {
            if (dc.DataCategoryGroupName == 'Article_Category'
                && dc.DataCategoryName == 'Instructions') {
                hasInstructions = true;
            }
            if (dc.DataCategoryGroupName == 'Product_Category'
                && dc.DataCategoryName == 'Air_cleaners') {
                hasAirCleaners = true;
            }
        }

        System.assert(hasInstructions);
        System.assert(hasAirCleaners);
    }
}


   }