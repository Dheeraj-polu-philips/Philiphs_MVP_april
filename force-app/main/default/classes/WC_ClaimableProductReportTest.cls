@isTest
private class WC_ClaimableProductReportTest {

    // Create a test user
    private static User createTestUser() {
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1];
        User u = new User(
            Alias = 'tuser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'Asia/Kolkata',
            Username = 'testuser' + DateTime.now().getTime() + '@example.com'
        );
        insert u;
        return u;
    }

    @IsTest
    static void getClaimableProductCountry() {
        User testUser = createTestUser();
        System.runAs(testUser) {
            Test.startTest();
                List<String> countryStr = WC_ClaimableProductReport.getClaimableProductCountry();
            Test.stopTest();
        }
    }

    @IsTest 
    static void testGetClaimableProductReport() {
        User testUser = createTestUser();
        System.runAs(testUser) {
            //Create Case (not used currently but placeholder retained)
            Case c = new Case(Subject = 'Test Case');
            insert c;

            Test.startTest();
                WC_ClaimableProductReport.getDataToExport('SELECT Id FROM Report LIMIT 1');
            Test.stopTest();
        }
    }

    @IsTest
    static void getCountryNameTest() {
        User testUser = createTestUser();
        System.runAs(testUser) {
            Test.startTest();
                Map<String,String> countryMap = WC_ClaimableProductReport.getCountryName();
            Test.stopTest();
        }
    }

    @IsTest
    public static void getFieldLabelTest() {
        User testUser = createTestUser();
        System.runAs(testUser) {
            Test.startTest();
            WC_ClaimableProductReport.getFieldLabel();
            Test.stopTest();
        }
    }
}