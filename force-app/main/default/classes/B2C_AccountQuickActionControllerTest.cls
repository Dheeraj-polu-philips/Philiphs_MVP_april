@isTest
private class B2C_AccountQuickActionControllerTest {

	private static final String TEST_EMAIL_1 = 'test1@example.com';
    private static final String TEST_EMAIL_2 = 'test2@example.com';
    private static final String TEST_EMAIL_3 = 'test3@example.com';
    private static final String TEST_EMAIL_EMPTY = '';
    private static final String TEST_PERSON = 'Test Person';

    @testSetup 
    static void setupTestData() {
        // Create Administrator User 
        Profile profileName = B2C_UtilityClass.getHomeMonitoringProfileId();
        User userRecordTest = B2C_UtilityClass.getUserRecord(profileName); 
        insert userRecordTest;
        
        // Create PersonAccounts 
        insert new List<Account>{
            createPersonAccount(TEST_PERSON, 'Account1', TEST_EMAIL_1),
            createPersonAccount(TEST_PERSON, 'Account2', TEST_EMAIL_2),
            createPersonAccount(TEST_PERSON, 'Account3', TEST_EMAIL_3),
            createPersonAccount(TEST_PERSON, 'Account4', TEST_EMAIL_EMPTY)
        };
    }

    private static Account createPersonAccount(String firstName, String lastName, String email) {
        Account personAcc = new Account();
        personAcc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        personAcc.FirstName = firstName;
        personAcc.LastName = lastName;
        personAcc.PersonEmail = email;
        return personAcc;
    }
	
	
    @isTest
    static void testUpdateOptInStatusWithValidEmail() {
        User adminUser = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' AND IsActive = true LIMIT 1];
        System.runAs(adminUser) {
            Account acc = [SELECT Id, Name, PersonEmail FROM Account WHERE PersonEmail = :TEST_EMAIL_1 LIMIT 1];
            
            Test.startTest();
            Map<String, String> result = B2C_AccountQuickActionController.updateOptInStatus(acc.Id);
            
            Map<String, String> resultWithException = B2C_AccountQuickActionController.updateOptInStatus(null);
            Test.stopTest();
            
            System.assertEquals('True', result.get('EmailExist'));
            System.assertEquals(null, resultWithException);
        }
    }
    
    @isTest
    static void testUpdateOptInStatusWithoutEmail() {
        User adminUser = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' AND IsActive = true LIMIT 1];
        System.runAs(adminUser) {
            Account acc = [SELECT Id, Name, PersonEmail FROM Account WHERE PersonEmail = :TEST_EMAIL_EMPTY LIMIT 1];
            
            Test.startTest();
            Map<String, String> result = B2C_AccountQuickActionController.updateOptInStatus(acc.Id);
            Test.stopTest();
            
            System.assertEquals('False', result.get('EmailExist'));
        }
    }
    
    @isTest
    static void testUpdateOptInStatusWithEmail() {
        User adminUser = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' AND IsActive = true LIMIT 1];
        System.runAs(adminUser) {
            Account acc = [SELECT Id, Name, PersonEmail FROM Account WHERE PersonEmail = :TEST_EMAIL_2 LIMIT 1];
            
            Test.startTest();
            Map<String, String> result = B2C_AccountQuickActionController.updateOptInStatus(acc.Id);
            Test.stopTest();
            
            System.assertEquals('True', result.get('EmailExist'));
        }
    }

	@isTest
    static void testSendConfirmationEmailApex() {
        User adminUser = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' AND IsActive = true LIMIT 1];
        System.runAs(adminUser) {
            Account acc = [SELECT Id, Name, PersonEmail FROM Account WHERE PersonEmail = :TEST_EMAIL_3 LIMIT 1];

            Test.startTest();
            Boolean result = B2C_AccountQuickActionController.sendConfirmationEmailApex(acc.Id);
            
            Boolean resultWithException = B2C_AccountQuickActionController.sendConfirmationEmailApex(null);
            Test.stopTest();
            
            System.assertEquals(true, result);
            System.assertEquals(false, resultWithException);
        }
    }
}