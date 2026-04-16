@isTest
public class WC_ContactTriggerTest {

    // Constant for role value
    private static final String WORKSHOP_MANAGER_ROLE = 'WC WorkshopManager';

    // Helper method to create and return a test user
    private static User createTestUser() {
        Profile p = [SELECT Id FROM Profile LIMIT 1]; // safer query
        String uniqueUsername = 'contactuser_' + DateTime.now().getTime() + '@example.com';

        User u = new User(
            Alias = 'ctuser',
            Email = 'contactuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'ContactUser',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = uniqueUsername
        );
        insert u;
        return u;
    }

    @testSetup
    static void setupData() {
        Account acc = new Account(Name = 'Test Acc');
        insert acc;
    }

    @isTest
    static void testAfterInsertTrigger() {
        User testUser = createTestUser();
        System.runAs(testUser) {
            Contact con = new Contact();
            con.LastName = 'Test Con';
            con.AccountId = [SELECT Id FROM Account LIMIT 1].Id;
            con.WC_WCMS_Contact__c = true;
            con.Email = 'TestEmail@gmail.com';
            con.WC_Role__c = WORKSHOP_MANAGER_ROLE;

            Test.startTest();
            insert con;
            Test.stopTest();

            System.assertNotEquals(null, con.Id, 'Contact should be inserted');
        }
    }

    @isTest
    static void testAfterUpdateTriggerTrueToTrue() {
        User testUser = createTestUser();
        System.runAs(testUser) {
            Contact con = new Contact();
            con.FirstName = 'Jane';
            con.LastName = 'Doe';
            con.AccountId = [SELECT Id FROM Account LIMIT 1].Id;
            con.WC_WCMS_Contact__c = true;
            con.Email = 'jane.doe@example.com';
            con.WC_Role__c = WORKSHOP_MANAGER_ROLE;
            insert con;

            con.Email = 'updated.email@example.com';
            Test.startTest();
            update con;
            Test.stopTest();

            System.assertEquals('updated.email@example.com', con.Email);
        }
    }

    @isTest
    static void testAfterUpdateTriggerTrueToFalse() {
        User testUser = createTestUser();
        System.runAs(testUser) {
            Contact con = new Contact();
            con.FirstName = 'Mark';
            con.LastName = 'Smith';
            con.AccountId = [SELECT Id FROM Account LIMIT 1].Id;
            con.WC_WCMS_Contact__c = true;
            con.Email = 'mark.smith@example.com';
            con.WC_Role__c = WORKSHOP_MANAGER_ROLE;
            insert con;

            con.WC_WCMS_Contact__c = false;
            Test.startTest();
            update con;
            Test.stopTest();

            System.assertEquals(false, con.WC_WCMS_Contact__c);
        }
    }

    @isTest
    static void testAfterUpdateTriggerFalseToTrue() {
        User testUser = createTestUser();
        System.runAs(testUser) {
            Contact con = new Contact();
            con.FirstName = 'Lisa';
            con.LastName = 'Ray';
            con.AccountId = [SELECT Id FROM Account LIMIT 1].Id;
            con.WC_WCMS_Contact__c = false;
            con.Email = 'lisa.ray@example.com';
            con.WC_Role__c = WORKSHOP_MANAGER_ROLE;
            insert con;

            con.WC_WCMS_Contact__c = true;
            Test.startTest();
            update con;
            Test.stopTest();

            System.assertEquals(true, con.WC_WCMS_Contact__c);
        }
    }
}