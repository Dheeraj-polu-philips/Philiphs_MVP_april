@isTest
public with sharing class BP_TaskMarketValidation_Test { 
    
    private static user setupOhcUser(String profileName,String bpMarket, String objType, String usrName){
        // Get the profile for the 'BP_OHC Integration Agent'
        Profile pf_intergration = BP_TestSetup.profileName(profileName);        
         // Create a new user with the specified profile
        User ohcUser = BP_TestSetup.createUser(objType, usrName , pf_intergration.Id);
        ohcUser.BP_Market__c = bpMarket; // Set the user's market to 'NAM'
        insert ohcUser; 
        return ohcUser;
    }
    
    private static List<Account> setupAccount(){
        List<Account> account_List = BP_TestSetup.ohcAccount();
        account_List[0].BP_market__C = 'NAM'; // Set the market for the first account to 'NAM'
        insert account_List; // Insert the account records into the database
        return account_List;
    }
    private static Contact setupContact(String accountId){
        Contact contact1 = new Contact(FirstName = 'market1',
                                           LastName = 'XyZLast',
                                           AccountId = accountId, // Associate the contact with the first account
                                           Email = 'xyzmail@mail.com'); // Set the email for the contact
        return contact1;
    }
    
    
    // Annotation indicating that this is a test method
    @isTest
    // Static method to test market-related functionalities
    public static void test_Market() {
        
       // Insert the user record into the database
        User ohcUser = setupOhcUser('BP_OHC Integration Agent','NAM','Task','Test');
        // Run the following block of code as the created user
        System.runAs(ohcUser) {
            // Get a list of account records for OHC
            List<Account> account_List = setupAccount();
            
            // Create a new contact associated with the first account
            Contact contact1 = setupContact(account_List[0].id);
            
            // Start a test context to validate the functionality
            Test.startTest();
            
            // Create a task associated with the first account
            Task account_Task = BP_TestSetup.createTask(account_List[0].Id);
            try { 
                insert account_Task; // Try to insert the task
            } catch (exception e) {
                // Assert that the error message contains the market check error label
                System.assert(e.getMessage().contains(system.label.BP_MarketCheckError)); 
            } 
            
            // Create an event associated with the first account and the contact
            Event e1 = BP_TestSetup.createEvent(account_List[0].Id, contact1.id);
            try { 
                insert e1; // Try to insert the event
            } catch (exception e2) {
                // Assert that the error message contains the market check error label
                System.assert(e2.getMessage().contains(system.label.BP_MarketCheckError)); 
            }
            
            // Create an opportunity associated with the first account
            Opportunity opp1 = BP_TestSetup.ohcOpportunity(account_List[0].Id, 'Develop');
            insert opp1; // Insert the opportunity record into the database
            
            // Create a task associated with the opportunity
            Task oppor_Task = BP_TestSetup.createTask(opp1.Id);
            try {
                insert oppor_Task; // Try to insert the task
            } catch (exception e3) {
                // Assert that the error message contains the market check error label
                System.assert(e3.getMessage().contains(system.label.BP_MarketCheckError)); 
            }            
            
            // End the test context
            Test.stopTest();
        }
    }
    
    // Annotation indicating that this is a test method
    @isTest
    // Static method to test account validation functionality
    public static void test_accountValidation() {
       
        User adminUser = setupOhcUser('System Administrator',null,'Task','Test');
        System.runAs(adminUser){
        
        // Get a list of account records for OHC
        List<Account> account_List = setupAccount();
        account_List[0].Description = 'NAM'; // Set the description of the first account
        update account_List; // Update the account records with the new description
        
        // Create a new contact associated with the first account
        Contact contact1 = setupContact(account_List[0].id);
        
        // Start a test context to validate the functionality
        Test.startTest();
        
        // Create a task associated with the first account
        Task account_Task = BP_TestSetup.createTask(account_List[0].Id);
        try { 
            insert account_Task; // Try to insert the task
        } catch (exception e) {
            // Assert that the error message contains the market check error label
            System.assert(e.getMessage().contains(system.label.BP_MarketCheckError)); 
        } 
        
        // Create an event associated with the first account and the contact
        Event e1 = BP_TestSetup.createEvent(account_List[0].Id, contact1.id);
        try { 
            insert e1; // Try to insert the event
        } catch (exception e2) {
            // Assert that the error message contains the market check error label
            System.assert(e2.getMessage().contains(system.label.BP_MarketCheckError)); 
        }           
        
        // End the test context
        Test.stopTest();
    }
    }
}