@isTest
public class WC_AccountSearchController_Test {

    @testSetup
    static void setupTestData() {
        // Create a test Business Account record
        Account businessAccount = new Account(
            Name = 'Test Business Account',
            WC_SAP_Identification__c = 'SAP123456',
            RecordTypeId = [SELECT Id FROM RecordType WHERE DeveloperName = 'Business_Account' AND SObjectType = 'Account' LIMIT 1].Id
        );
        insert businessAccount;
    }

    @isTest
    static void testAccountFound() {
        // Set the 'sapID' URL parameter to match the test account
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){

        Test.startTest();
        ApexPages.currentPage().getParameters().put('sapID', 'SAP123456');
        
        // Instantiate the controller
        WC_AccountSearchController controller = new WC_AccountSearchController();
        
        // Call the findAccount method
        PageReference resultPage = controller.findAccount();
        Test.stopTest();

        // Verify the result is a redirection to the account's detail page
        Account testAccount = [SELECT Id FROM Account WHERE WC_SAP_Identification__c = 'SAP123456' LIMIT 1];
        System.assertNotEquals(null, resultPage);
        System.assertEquals('/' + testAccount.Id, resultPage.getUrl());
        System.assertEquals(true, resultPage.getRedirect());
        }
    }

    @isTest
    static void testAccountNotFound() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){

        // Set the 'sapID' URL parameter to a non-existent account number
        Test.startTest();
        ApexPages.currentPage().getParameters().put('sapID', 'NonExistentSAPID');
        
        // Instantiate the controller
        WC_AccountSearchController controller = new WC_AccountSearchController();
        
        // Call the findAccount method
        PageReference resultPage = controller.findAccount();
        Test.stopTest();

        // Verify no redirection occurs and an error message is shown
        System.assertEquals(null, resultPage);
        System.assertEquals(1, ApexPages.getMessages().size());
        System.assertEquals('Account not found', ApexPages.getMessages()[0].getSummary());
        }
    }

    @isTest
    static void testNoAccountNumberProvided() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){

        // Do not set the 'sapID' URL parameter
        Test.startTest();
        
        // Instantiate the controller
        WC_AccountSearchController controller = new WC_AccountSearchController();
        
        // Call the findAccount method
        PageReference resultPage = controller.findAccount();
        Test.stopTest();

        // Verify no redirection occurs and an error message is shown
        System.assertEquals(null, resultPage);
        System.assertEquals(1, ApexPages.getMessages().size());
        System.assertEquals('No Account Number provided in the URL', ApexPages.getMessages()[0].getSummary());
        }
    }

    @isTest
    static void testExceptionHandling() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){

        // Set the 'sapID' URL parameter with invalid value that will cause an exception (e.g., null RecordType)
        Test.startTest();
        ApexPages.currentPage().getParameters().put('sapID', 'InvalidSAPID');

        // Use mock in case any exception scenario is required to simulate failure
        
        // Instantiate the controller
        WC_AccountSearchController controller = new WC_AccountSearchController();
        
        // Call the findAccount method
        PageReference resultPage = controller.findAccount();
        Test.stopTest();

        // Verify exception is handled and an error message is shown
        System.assertEquals(null, resultPage);
        System.assertEquals(1, ApexPages.getMessages().size());
        System.assertEquals('Account not found', ApexPages.getMessages()[0].getSummary());
        }
    }
}