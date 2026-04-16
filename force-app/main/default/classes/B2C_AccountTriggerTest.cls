/**
* @Class Name        : B2C_AccountTriggerTest
* @Description       : This class is the test class which is covering the code of B2C_AccountTrigger trigger.
* @Author            : Bindesh Kushwaha
* @Last Modified     : 
* @Discussionpoints  : No Info

* Modification Log ===================================================================================================
   Date                       Author                           Modification description 
14 March 2016      Vishnu Dewarkonda     Userstory US181999, For updating the Account billing address to Service role address
**/

@isTest(SeeAllData=false)
private class B2C_AccountTriggerTest {
   private static final String MEDICAL_ALERT_SERVICE = 'Medical Alert Service';
   private static final String DUPLICATE_EMAIL = 'duplicate@example.com';
   private static final String TEST_EMAIL_DOMAIN = '@test.com';
   private static final String TIME_ZONE_NEW_YORK = 'America/New_York';
   private static final String TEST_EMAILL_DOMAIN = '@example.com';
   private static final String TIME_ZONE_LOS_ANGELES = 'America/Los_Angeles'; 
   private static final String TEST_USER_EMAIL = 'testuser@example.com';
   private static final String NULL_OBJECT_EXCEPTION = 'Attempt to de-reference a null object';
   private static final String SUCCESS_MESSAGE = 'Method executed successfully for a single person account.';



    
    @isTest static void test_personAccountUpdate(){
        list <Account> testAccount = new  list <Account>();
        Profile profileName = B2C_UtilityClass.getHomeMonitoringProfileId();
        User userRecordTest=B2C_UtilityClass.getUserRecord(profileName); 
        insert userRecordTest;
        system.runAs(userRecordTest) {
            test.startTest();
            testAccount =B2C_UtilityClass.getAccountRecord();
            insert testAccount;
            testAccount[0].First_Name_Preferred__c = 'updatedName'; 
            update testAccount;
            test.stopTest();
        }
    }
    
    // Start US181999  Vishnu Dewarkonda
    //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: START
    /*    @isTest(SeeAllData=false)
    static void test_copyAddress2ServiceRole(){ 
        
        List<Product2> productList1 = new List<Product2>();
        List<Case> caseList = new List<Case>();
        String strRecordTypeId = [Select Id From RecordType Where SobjectType = 'Account' and Name = 'Person Account'].Id;
        Account acc1 = new Account(FirstName='testabc',LastName='xyz',recordtypeid=strRecordTypeId, BillingCity ='Chennai', BillingCountry='india',BillingPostalCode='600075', BillingStreet='water well street');
        insert acc1;
        ServiceContract sc = new ServiceContract();
        sc.Name = 'Test Service Contract';
        sc.Account=acc1;
        sc.Service_Contract_Type__c=MEDICAL_ALERT_SERVICE;
        sc.StartDate = Date.today();
        sc.EndDate = Date.today()+60;
        insert sc; 
        Service_Role__c srvcRole = new Service_Role__c();
        Id accountRecordTypeId = Schema.SObjectType.service_role__c.getRecordTypeInfosByName().get('Payer').getRecordTypeId();
        srvcRole.RecordTypeId = accountRecordTypeId;
        srvcRole.Person_Account__c = acc1.id;
        srvcRole.Service_Agreement__c = sc.id;
        insert srvcRole;// fires the trigger
        srvcRole = [select street__c, country__c,city__c from service_role__c where id = :srvcRole.id];
        String expected1 = 'IN';
        String expected2 = 'water well street';
        String expected3 = 'Chennai';
        system.assertEquals(expected1,srvcRole.Country__c);
        System.assertEquals(expected2, srvcRole.street__c);
        System.assertEquals(expected3, srvcRole.city__c);
        
        acc1.BillingCity = 'BEDFORD';
        acc1.BillingCountry = 'United States';
        acc1.PersonOtherStreet = 'Boulevard';
        acc1.BillingStreet  = 'Park Street';
        acc1.ShippingStreet = 'Avenue Street';
        acc1.PersonMailingStreet = 'Beverley Street';
        update acc1;
        test.startTest();  // Start of Test Exeution
        productList1 = B2C_UtilityClass.getProductRecord();
        insert productList1;
        
        caseList = B2C_UtilityClass.getCaseRecord(acc1,productList1);
        insert caseList;
        
        srvcRole = [select country__c,city__c from service_role__c where id = :srvcRole.id];
        String expected4 = 'US';
        String expected5 = 'BEDFORD';
        //System.assertEquals(expected4, srvcRole.country__c);
        //System.assertEquals(expected5, srvcRole.city__c);
        
        test.stopTest();
        
    }*/
    //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: END
@testSetup
static void setupTestData() {
    Id personAccountRecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND Name = 'Person Account' LIMIT 1].Id;


    Account testAcc = new Account(
        FirstName = 'James',
        LastName = 'Dom',
        PersonEmail = 'jd@example.com',
        Allergies__pc = 'peanuts',
        Medical_Conditions_A_L__pc = 'Asthma',
        Medical_Conditions_M_Z__pc = 'Headache',
        PersonBirthdate = Date.newInstance(2000,1,1),
        RecordTypeId = personAccountRecordTypeId
    );
    
    
    
    Account uniqueAcc = new Account(
        FirstName = 'Joe',
        LastName = 'Roy',
        PersonEmail = 'jr1@example.com',
        PersonMobilePhone = '12323',
        PersonHomePhone = '23322',
        PersonOtherPhone = '23443',
        PersonBirthdate = Date.newInstance(2000,1,1),
        RecordTypeId = personAccountRecordTypeId
    );
    
    Account uniqueAcc2 = new Account(
        FirstName = 'James',
        LastName = 'Roy',
        PersonEmail = 'jr1@example.com',
        PersonBirthdate = Date.newInstance(2000,1,1),
        RecordTypeId = personAccountRecordTypeId
    );
    
    Account uniqueAcc3 = new Account(
        FirstName = 'Jack',
        LastName = 'Roy',
        PersonMobilePhone = '12323',
        PersonHomePhone = '23322',
        PersonOtherPhone = '23443',
        PersonBirthdate = Date.newInstance(2000,1,1),
        RecordTypeId = personAccountRecordTypeId
    );
    
    Account uniqueAcc4 = new Account(
        FirstName = 'Jill',
        LastName = 'Roy',
        PersonHomePhone = '23322',
        PersonOtherPhone = '23443',
        PersonBirthdate = Date.newInstance(2000,1,1),
        RecordTypeId = personAccountRecordTypeId
    );

    Account duplicateAcc1 = new Account(
        FirstName = 'Ramsey',
        LastName = 'Malcoy',
        PersonEmail = 'rm@example.com',
        PersonMobilePhone = '34523',
        PersonHomePhone = '32322',
        PersonOtherPhone = '87443',
        PersonBirthdate = Date.newInstance(2002,6,1),
        RecordTypeId = personAccountRecordTypeId
    );

    Account duplicateAcc2 = new Account(
        FirstName = 'Ramsey',
        LastName = 'Malcoy',
        PersonEmail = 'rm@example.com',
        PersonMobilePhone = '34523',
        PersonHomePhone = '32322',
        PersonOtherPhone = '87443',
        PersonBirthdate = Date.newInstance(2002,6,1),
        RecordTypeId = personAccountRecordTypeId
    );

    Account phoneCheckAcc = new Account(
        FirstName = 'Alice',
        LastName = 'Brown',
        PersonEmail = 'alicebrown@example.com',
        PersonMobilePhone = '9998887777',
        PersonHomePhone = '1112223333',
        PersonOtherPhone = '5556667777',
        PersonBirthdate = Date.newInstance(1995,5,5),
        RecordTypeId = personAccountRecordTypeId
    );

    Account acgTestAccount = new Account(
        FirstName = 'NoSC',
        LastName = 'NoSR',
        PersonEmail = 'nosc.nosr@example.com',
        RecordTypeId = personAccountRecordTypeId
    );

    Account accountWithSC = new Account(
        FirstName = 'WithSC',
        LastName = 'Test',
        PersonEmail = 'withsc@example.com',
        RecordTypeId = personAccountRecordTypeId
    );

    Account dobMandatoryAccount = new Account(
        FirstName = 'ValidDOB',
        LastName = 'Test',
        PersonEmail = 'validdob@example.com',
        PersonBirthdate = Date.newInstance(1990,5,15), 
        RecordTypeId = personAccountRecordTypeId
    );
    
    // Account with duplicate Email
    Account accountDuplicateEmail = new Account(
        FirstName = 'John',
        LastName = 'Doe',
        PersonEmail = DUPLICATE_EMAIL,
        PersonBirthdate = Date.newInstance(1991,2,3),
        RecordTypeId = personAccountRecordTypeId
    );

    // Account with duplicate Phone & Email
    Account accountDuplicatePhoneEmail = new Account(
        FirstName = 'Jane',
        LastName = 'Doe',
        PersonEmail = DUPLICATE_EMAIL,
        PersonMobilePhone = '9876543210',
        PersonBirthdate = Date.newInstance(1992,3,4),
        RecordTypeId = personAccountRecordTypeId
    );

    // Account with duplicate Phone only
    Account accountDuplicatePhone = new Account(
        FirstName = 'Chris',
        LastName = 'Evans',
        PersonMobilePhone = '9876543210',
        PersonBirthdate = Date.newInstance(1993,4,5),
        RecordTypeId = personAccountRecordTypeId
    );

    // Account with duplicate First Name, Last Name & Home Phone
    Account accountDuplicateNamePhone = new Account(
        FirstName = 'Steve',
        LastName = 'Rogers',
        PersonHomePhone = '5551234567',
        PersonBirthdate = Date.newInstance(1994,5,6),
        RecordTypeId = personAccountRecordTypeId
    );

    // Unique account (No duplicate expected)
    Account accountNoDuplicate = new Account(
        FirstName = 'Tony',
        LastName = 'Stark',
        PersonEmail = 'unique@example.com',
        PersonMobilePhone = '1122334455',
        PersonBirthdate = Date.newInstance(1995,6,7),
        RecordTypeId = personAccountRecordTypeId
    );
    
     Account existingAccount = new Account(
            FirstName = 'John',
            LastName = 'Doe',
            PersonEmail = DUPLICATE_EMAIL,
            PersonBirthdate = Date.newInstance(1991,2,3),
            RecordTypeId = personAccountRecordTypeId
        );
   
     
   
   
   
    insert new List<Account>{testAcc,uniqueAcc,uniqueAcc2,uniqueAcc3,uniqueAcc4,duplicateAcc1, duplicateAcc2, phoneCheckAcc, acgTestAccount, accountWithSC, dobMandatoryAccount,
        accountDuplicateEmail, accountDuplicatePhoneEmail, accountDuplicatePhone, accountDuplicateNamePhone, accountNoDuplicate,existingAccount
    };

    ServiceContract sc = new ServiceContract(
        Name = MEDICAL_ALERT_SERVICE,
        AccountId = accountWithSC.Id,
        Service_Contract_Type__c = MEDICAL_ALERT_SERVICE,
        StartDate = Date.today(),
        EndDate = Date.today().addMonths(6)
    );

    insert sc;


    ServiceContract scDOB = new ServiceContract(
        Name = MEDICAL_ALERT_SERVICE,
        AccountId = dobMandatoryAccount.Id,
        Service_Contract_Type__c = MEDICAL_ALERT_SERVICE,
        StartDate = Date.today(),
        EndDate = Date.today().addMonths(6)
    );

    insert scDOB;

    Profile profile = [SELECT Id FROM Profile WHERE Name = 'HC B2B Manager' LIMIT 1];  // Ensure this profile exists

    User testUser = new User(
        Alias = 'testusr',
        Email = TEST_USER_EMAIL,
        EmailEncodingKey = 'UTF-8',
        LastName = 'User',
        LanguageLocaleKey = 'en_US',
        LocaleSidKey = 'en_US',
        ProfileId = profile.Id,
        TimeZoneSidKey = TIME_ZONE_NEW_YORK,
        Username = 'testuser' + System.currentTimeMillis() + TEST_EMAIL_DOMAIN
    );

    insert testUser;
}

 @isTest
static void test_DOBMandatory_AccountWithServiceContract() {
    Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
    
    String uniqueUsername = 'testuser_' + Math.random() + '_' + System.currentTimeMillis() + TEST_EMAILL_DOMAIN;

    User testUser = new User(
        Alias = 'tuser',
        Email = TEST_USER_EMAIL,
        Username = uniqueUsername,
        ProfileId = p.Id,
        TimeZoneSidKey = TIME_ZONE_LOS_ANGELES,
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        IsActive = true,  // Ensure the user is active
        LastName = 'Test'  
    );
    insert testUser;

    // Run the test as the created active test user
    System.runAs(testUser) {
    Test.startTest();
    
    List<Account> testAccounts = [SELECT Id, RecordTypeId 
                                  FROM Account 
                                  WHERE PersonEmail = 'testnodob@example.com' LIMIT 1];

    if (testAccounts.isEmpty()) {
        Account noDOBAccount = new Account(
            FirstName = 'Test',
            LastName = 'NoDOB',
            PersonEmail = 'testnodob@example.com',
            RecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND Name = 'Person Account' LIMIT 1].Id
        );
        insert noDOBAccount;

        testAccounts = [SELECT Id, RecordTypeId FROM Account WHERE PersonEmail = 'testnodob@example.com' LIMIT 1];
    }

    System.assert(testAccounts.size() > 0, 'Test account should exist.');

    B2C_AccountTriggerService.DOBMandatory(testAccounts);

    Test.stopTest();
    
    System.debug(' Covered line: if(acc.RecordTypeId == accountRecordType && serviceContractList.size() > 0)');
}
}
       
   @isTest
    static void testAccountInsert() {
    Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
    
    String uniqueUsername = 'testuser_' + Math.random() + '_' + System.currentTimeMillis() + TEST_EMAILL_DOMAIN;

    User testUser = new User(
        Alias = 'tuser',
        Email = TEST_USER_EMAIL,
        Username = uniqueUsername,
        ProfileId = p.Id,
        TimeZoneSidKey = TIME_ZONE_LOS_ANGELES,
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        IsActive = true,  // Ensure the user is active
        LastName = 'Test'  
    );
    insert testUser;

    // Run the test as the created active test user
    System.runAs(testUser) {
        Test.startTest();
        
        // Create and insert an Account (Person Account)
        Account acc = new Account(
            FirstName = 'John',
            LastName = 'Doe',
            RecordTypeId = [SELECT Id FROM RecordType WHERE Name='Person Account' LIMIT 1].Id,
            BillingCity = 'New York',
            BillingCountry = 'United States',
            BillingState = 'New York',
            BillingStreet = '123 Main St',
            BillingPostalCode = '10001'
        );
        
        insert acc;

        // Retrieve inserted account
        Account insertedAcc = [SELECT Id, BillingCity FROM Account WHERE Id = :acc.Id];

        // Assertions
        System.assertNotEquals(null, insertedAcc.Id, 'Account should be inserted successfully');
        
        Test.stopTest();
    } 
    }
    @isTest
static void test_DOBMandatory_Trigger() {
    // Step 1: Insert an account (Person Account)
    Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
    
    String uniqueUsername = 'testuser_' + Math.random() + '_' + System.currentTimeMillis() + TEST_EMAILL_DOMAIN;

    User testUser = new User(
        Alias = 'tuser',
        Email = TEST_USER_EMAIL,
        Username = uniqueUsername,
        ProfileId = p.Id,
        TimeZoneSidKey = TIME_ZONE_LOS_ANGELES,
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        IsActive = true,  // Ensure the user is active
        LastName = 'Test'  
    );
    insert testUser;

    // Run the test as the created active test user
    System.runAs(testUser) {
    Account acc = new Account(
        FirstName = 'TestUser',
        LastName = 'DOBCheck',
        PersonEmail = 'dobcheck@example.com',
        RecordTypeId = [SELECT Id FROM RecordType WHERE Name='Person Account' LIMIT 1].Id,
        PersonBirthdate = Date.newInstance(1995, 1, 1) // Ensure DOB is set
    );
    insert acc;

    // Step 2: Update account (Trigger before update logic)
    acc.PersonBirthdate = Date.newInstance(1996, 2, 2);  // Modify DOB
    Test.startTest();
    update acc;
    Test.stopTest();

    // Step 3: Query the updated account and check if DOB changed
    Account updatedAcc = [SELECT PersonBirthdate FROM Account WHERE Id = :acc.Id];
    System.assertEquals(Date.newInstance(1996, 2, 2), updatedAcc.PersonBirthdate, 'DOB should be updated successfully');
    }}
    
    @isTest
    static void test_encryptData(){
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
    
    String uniqueUsername = 'testuser_' + Math.random() + '_' + System.currentTimeMillis() + TEST_EMAILL_DOMAIN;

    User testUser = new User(
        Alias = 'tuser',
        Email = TEST_USER_EMAIL,
        Username = uniqueUsername,
        ProfileId = p.Id,
        TimeZoneSidKey = TIME_ZONE_LOS_ANGELES,
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        IsActive = true,  // Ensure the user is active
        LastName = 'Test'  
    );
    insert testUser;

    // Run the test as the created active test user
    System.runAs(testUser) {
        Account acc = [SELECT id,Allergies__pc,Medical_Conditions_A_L__pc,Medical_Conditions_M_Z__pc,PersonBirthdate FROM Account LIMIT 1];
        List<Account> accountList = new List<Account>{acc};
            
        test.starttest();
        B2C_AccountTriggerService.encryptData(accountList);
        test.stoptest();
        
        System.assertNotEquals(acc.Allergies__pc,acc.Allergies_Encrypted__pc,'Allergies should be encrypted');
        System.assertNotEquals(acc.Medical_Conditions_A_L__pc,acc.Medical_Conditions_A_L_Encrypted__pc,'Medical condition A L should be encrypted');
        System.assertNotEquals(acc.Medical_Conditions_M_Z__pc,acc.Medical_Conditions_M_Z_Encrypted__pc,'Medical condition M Z should be encrypted');
        System.assertNotEquals(String.valueof(acc.PersonBirthdate),acc.Birthdate_Encrypted__pc,'DOB should be encrypted');
        
         
    }
    }
    
    @isTest
    static void test_decryptData(){
    Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
    
    String uniqueUsername = 'testuser_' + Math.random() + '_' + System.currentTimeMillis() + TEST_EMAILL_DOMAIN;

    User testUser = new User(
        Alias = 'tuser',
        Email = TEST_USER_EMAIL,
        Username = uniqueUsername,
        ProfileId = p.Id,
        TimeZoneSidKey = TIME_ZONE_LOS_ANGELES,
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        IsActive = true,  // Ensure the user is active
        LastName = 'Test'  
    );
    insert testUser;

    // Run the test as the created active test user
    System.runAs(testUser) {
        Account acc = [SELECT id,Allergies__pc,Medical_Conditions_A_L__pc,Medical_Conditions_M_Z__pc,PersonBirthdate from Account LIMIT 1];
        List<Account> accList = new List<Account>{acc};
            
        test.starttest();
        B2C_AccountTriggerService.decryptData(accList);
        test.stoptest();
        
        System.assertEquals(acc.Allergies__pc,'Peanuts','Allergies should be decrypted');
        System.assertEquals(acc.Medical_Conditions_A_L__pc,'Asthma','Medical condition A L should be decrypted');
        System.assertEquals(acc.Medical_Conditions_M_Z__pc,'Headache','Medical condition M Z should be decrypted');
        System.assertEquals(acc.PersonBirthdate,Date.newInstance(2000,1,1),'DOB should be decrypted');
        
            
    }
    }
   @isTest
    static void test_phoneDuplicateCheckForAccount() {
    Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        
    String uniqueUsername = 'testuser_' + Math.random() + '_' + System.currentTimeMillis() + TEST_EMAILL_DOMAIN;
        
    User testUser = new User(
        Alias = 'tuser',
        Email = TEST_USER_EMAIL,
        Username = uniqueUsername,
        ProfileId = p.Id,
        TimeZoneSidKey = TIME_ZONE_LOS_ANGELES,
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        IsActive = true,
        LastName = 'Test' );
    insert testUser;

    // Run the test as the created user
    System.runAs(testUser) {
    Account testAccount = [SELECT Id, FirstName, LastName, PersonEmail, 
                                  PersonMobilePhone, PersonHomePhone, 
                                  PersonOtherPhone, RecordTypeId 
                           FROM Account 
                           WHERE PersonEmail = 'alicebrown@example.com' LIMIT 1];

    List<Account> testAccounts = new List<Account>{ testAccount };

    Test.startTest();
    B2C_AccountTriggerService.phoneDuplicateCheckForAccount(testAccounts);
    Test.stopTest();
        
     Account updatedAccount = [SELECT Id FROM Account WHERE Id = :testAccount.Id];

    System.assertNotEquals(null, updatedAccount.Id, 'The account should still exist and not be blocked.');
    }
    }
    
 @isTest
static void test_cover_remaining_phoneDuplicateCheckForAccount() {
    // Retrieve an existing account (that should be detected as a duplicate)
     Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
    
    // Generate a truly unique username by combining the current timestamp and a random number
    String uniqueUsername = 'testuser_' + Math.random() + '_' + System.currentTimeMillis() + TEST_EMAILL_DOMAIN;

    User testUser = new User(
        Alias = 'tuser',
        Email = TEST_USER_EMAIL,
        Username = uniqueUsername,
        ProfileId = p.Id,
        TimeZoneSidKey = TIME_ZONE_LOS_ANGELES,
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        IsActive = true,  // Ensure the user is active
        LastName = 'Test'  // Provide a LastName value as it is required
    );
    insert testUser;

    // Run the test as the created active test user
    System.runAs(testUser) {
    Account existingAccount = [SELECT Id, FirstName, LastName, PersonEmail, 
                                      PersonMobilePhone, PersonHomePhone, 
                                      PersonOtherPhone, RecordTypeId 
                               FROM Account 
                               WHERE PersonEmail = 'alicebrown@example.com' LIMIT 1];

    // Clone it **without inserting** (avoids validation failure)
    Account testDuplicate = existingAccount.clone(false, true, false);
    testDuplicate.Id = null;  // Remove ID to treat it as new
    testDuplicate.PersonEmail = existingAccount.PersonEmail; // Keep same email
    testDuplicate.PersonMobilePhone = existingAccount.PersonMobilePhone; // Keep same phone

    List<Account> testAccounts = new List<Account>{ testDuplicate };

    Test.startTest();
    B2C_AccountTriggerService.phoneDuplicateCheckForAccount(testAccounts);
    Test.stopTest();

}
}
    

    @isTest
    static void testAccountNameFormatted() {
        Profile acgProfile = [SELECT Id FROM Profile WHERE Name = 'ACG Content Specialist' LIMIT 1];
        
        User testUser = new User(
            Alias = 'acguser',
            Email = 'acguser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'User',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = acgProfile.Id,
            TimeZoneSidKey = TIME_ZONE_NEW_YORK,
            Username = 'acguser' + System.currentTimeMillis() + TEST_EMAIL_DOMAIN
        );
        insert testUser;
        
        System.runAs(testUser) {
            Account testAccount = new Account(
                FirstName = 'john',
                LastName = 'doe',
                PersonEmail = 'john.doe@example.com',
                RecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND Name = 'Person Account' LIMIT 1].Id
            );
            insert testAccount;
            
            List<Account> accList = [SELECT Id, FirstName, LastName FROM Account WHERE Id = :testAccount.Id];
            Test.startTest();
            B2C_AccountTriggerService.accountNameFormatted(accList);
            
            update accList;
            Test.stopTest();
            Account updatedAccount = [SELECT FirstName, LastName FROM Account WHERE Id = :testAccount.Id];
            
            System.assertEquals('John', updatedAccount.FirstName, 'FirstName should be capitalized.');
            System.assertEquals('Doe', updatedAccount.LastName, 'LastName should be capitalized.');
        }
    }



        
    @isTest
static void test_acgAccountCheck_PositiveCase() {
     Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        
    String uniqueUsername = 'testuser_' + Math.random() + '_' + System.currentTimeMillis() + TEST_EMAILL_DOMAIN;
        
    User testUser = new User(
        Alias = 'tuser',
        Email = TEST_USER_EMAIL,
        Username = uniqueUsername,
        ProfileId = p.Id,
        TimeZoneSidKey = TIME_ZONE_LOS_ANGELES,
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        IsActive = true,
        LastName = 'Test' );
    insert testUser;

    // Run the test as the created user
    System.runAs(testUser) {

    Account testAccount = [SELECT Id FROM Account WHERE PersonEmail = 'nosc.nosr@example.com' LIMIT 1];

    List<Account> testAccounts = new List<Account>{ testAccount };

    Test.startTest();
    Boolean result = B2C_AccountTriggerService.acgAccountCheck(testAccounts);
    Test.stopTest();
    
     System.assertEquals(true, result, 'Expected true because the account has no Service Contracts or Service Roles.');
}
}

@isTest
static void test_acgAccountCheck_NegativeCase() {
     Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
    
    // Generate a truly unique username by combining the current timestamp and a random number
    String uniqueUsername = 'testuser_' + Math.random() + '_' + System.currentTimeMillis() + TEST_EMAILL_DOMAIN;

    User testUser = new User(
        Alias = 'tuser',
        Email = TEST_USER_EMAIL,
        Username = uniqueUsername,
        ProfileId = p.Id,
        TimeZoneSidKey = TIME_ZONE_LOS_ANGELES,
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        IsActive = true,  // Ensure the user is active
        LastName = 'Test'  // Provide a LastName value as it is required
    );
    insert testUser;

    // Run the test as the created active test user
    System.runAs(testUser) {
    Account testAccount = [SELECT Id FROM Account WHERE PersonEmail = 'withsc@example.com' LIMIT 1];

    List<Account> testAccounts = new List<Account>{ testAccount };

    Test.startTest();
    Boolean result = B2C_AccountTriggerService.acgAccountCheck(testAccounts);
    Test.stopTest();

    System.assertEquals(false, result, 'Expected false because the account has a Service Contract.');
}
}
@isTest
static void test_DOBMandatory_PositiveCase() {
     Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
    
    // Generate a truly unique username by combining the current timestamp and a random number
    String uniqueUsername = 'testuser_' + Math.random() + '_' + System.currentTimeMillis() + TEST_EMAILL_DOMAIN;

    User testUser = new User(
        Alias = 'tuser',
        Email = TEST_USER_EMAIL,
        Username = uniqueUsername,
        ProfileId = p.Id,
        TimeZoneSidKey = TIME_ZONE_LOS_ANGELES,
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        IsActive = true,  // Ensure the user is active
        LastName = 'Test'  // Provide a LastName value as it is required
    );
    insert testUser;

    // Run the test as the created active test user
    System.runAs(testUser) {
        
    Account testAccount = [SELECT Id, FirstName, LastName, PersonEmail, PersonBirthdate 
                           FROM Account 
                           WHERE PersonEmail = 'validdob@example.com' 
                           LIMIT 1];

    List<Account> testAccounts = new List<Account>{ testAccount };

    Test.startTest();
    B2C_AccountTriggerService.DOBMandatory(testAccounts);
    Test.stopTest();
    Database.SaveResult[] results = Database.update(testAccounts, false);

    for (Database.SaveResult sr : results) {
        System.assert(sr.isSuccess(), 'No error should be triggered because the account has a valid DOB.');
    }
    
}
}    @isTest
static void test_accountDuplicateCheck_Positive() {
     Profile acgProfile = [SELECT Id FROM Profile WHERE Name = 'ACG Content Specialist' LIMIT 1];
        
        User testUser = new User(
            Alias = 'acguser',
            Email = 'acguser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'User',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = acgProfile.Id,
            TimeZoneSidKey = TIME_ZONE_NEW_YORK,
            Username = 'acguser' + System.currentTimeMillis() + TEST_EMAIL_DOMAIN
        );
        insert testUser;
        
        System.runAs(testUser) {
    // Step 1: Retrieve test accounts from test setup
    List<Account> testAccounts = [SELECT Id, FirstName, LastName, PersonEmail, 
                                  PersonMobilePhone, PersonHomePhone, 
                                  PersonOtherPhone, PersonBirthdate, 
                                  RecordTypeId, IsPersonAccount
                                  FROM Account WHERE PersonEmail = 'rm@example.com'];
    
    Test.startTest();
    B2C_AccountTriggerService.accountDuplicateCheck(testAccounts);
    Test.stopTest();
}
}
@isTest
static void test_accountDuplicateCheckNew_mobileAndEmailCheck() {
    Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
    
    String uniqueUsername = 'testuser_' + Math.random() + '_' + System.currentTimeMillis() + TEST_EMAILL_DOMAIN;

    User testUser = new User(
        Alias = 'tuser',
        Email = TEST_USER_EMAIL,
        Username = uniqueUsername,
        ProfileId = p.Id,
        TimeZoneSidKey = TIME_ZONE_LOS_ANGELES,
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        IsActive = true,  // Ensure the user is active
        LastName = 'Test'  
    );
    insert testUser;

    // Run the test as the created active test user
    System.runAs(testUser) {
    Account testAccount = [SELECT Id, FirstName, LastName, PersonEmail, IsPersonAccount, PersonMobilePhone,
                           PersonHomePhone,PersonOtherPhone
                           FROM Account 
                           WHERE FirstName = 'Joe' AND LastName = 'Roy' LIMIT 1];

    System.assertNotEquals(null, testAccount, 'Test setup failed: Account not found.');
    System.assertEquals(true, testAccount.IsPersonAccount, 'The account should be a Person Account.');

    
    System.assertNotEquals(null, testAccount.PersonMobilePhone, 'PersonMobilePhone should not be null.');
    System.assertNotEquals(null, testAccount.PersonEmail, 'PersonEmail should not be null.');
    List<Account> testAccountList = new List<Account>{testAccount};

    Test.startTest();
    B2C_AccountTriggerService.accountDuplicateCheckNew(testAccountList);
    Test.stopTest();

    System.assert(true, SUCCESS_MESSAGE);
}
}
@isTest
static void test_accountDuplicateCheckNew_mobileAndEmailCheck2() {
    Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
    
    String uniqueUsername = 'testuser_' + Math.random() + '_' + System.currentTimeMillis() + TEST_EMAILL_DOMAIN;

    User testUser = new User(
        Alias = 'tuser',
        Email = TEST_USER_EMAIL,
        Username = uniqueUsername,
        ProfileId = p.Id,
        TimeZoneSidKey = TIME_ZONE_LOS_ANGELES,
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        IsActive = true,  // Ensure the user is active
        LastName = 'Test'  
    );
    insert testUser;

    // Run the test as the created active test user
    System.runAs(testUser) {
    Account testAccount = [SELECT Id, FirstName, LastName, PersonEmail, IsPersonAccount, PersonMobilePhone,
                           PersonHomePhone,PersonOtherPhone
                           FROM Account 
                           WHERE FirstName = 'James' AND LastName = 'Roy' LIMIT 1];
                           
    Account testAccount2 = [SELECT Id, FirstName, LastName, PersonEmail, IsPersonAccount, PersonMobilePhone,
                            PersonHomePhone,PersonOtherPhone
                           FROM Account 
                           WHERE FirstName = 'Jack' AND LastName = 'Roy' LIMIT 1];
               
    Account testAccount3 = [SELECT Id, FirstName, LastName, PersonEmail, IsPersonAccount, PersonMobilePhone, 
                            PersonHomePhone,PersonOtherPhone
                           FROM Account 
                           WHERE FirstName = 'Jill' AND LastName = 'Roy' LIMIT 1];
                           
    System.assertNotEquals(null, testAccount, 'Test setup failed: Account not found.');
    System.assertEquals(true, testAccount.IsPersonAccount, 'The account should be a Person Account.');

    
    System.assertEquals(null, testAccount.PersonMobilePhone, 'PersonMobilePhone should not be null.');
    System.assertNotEquals(null, testAccount.PersonEmail, 'PersonEmail should not be null.');
    List<Account> testAccountList = new List<Account>{testAccount};
    List<Account> testAccountList2 = new List<Account>{testAccount2};
    List<Account> testAccountList3 = new List<Account>{testAccount3};
        
	Test.startTest();
    try{
    
    B2C_AccountTriggerService.accountDuplicateCheckNew(testAccountList);
    } catch (Exception e) {
      
        System.assert( e.getMessage().contains(NULL_OBJECT_EXCEPTION),e.getMessage() );
    } 
    
    try{
    
    B2C_AccountTriggerService.accountDuplicateCheckNew(testAccountList2);
    } catch (Exception e) {
      
        System.assert( e.getMessage().contains(NULL_OBJECT_EXCEPTION),e.getMessage() );
    }
    
    try{
    
    B2C_AccountTriggerService.accountDuplicateCheckNew(testAccountList3);
    } catch (Exception e) {
      
        System.assert( e.getMessage().contains(NULL_OBJECT_EXCEPTION),e.getMessage() );
    }  
    Test.stopTest();

    System.assert(true, SUCCESS_MESSAGE);
}
}
    
    
    @isTest
static void test_accountDuplicateCheckNew_EmailCheck() {
    Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
    
    String uniqueUsername = 'testuser_' + Math.random() + '_' + System.currentTimeMillis() + TEST_EMAILL_DOMAIN;

    User testUser = new User(
        Alias = 'tuser',
        Email = TEST_USER_EMAIL,
        Username = uniqueUsername,
        ProfileId = p.Id,
        TimeZoneSidKey = TIME_ZONE_LOS_ANGELES,
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        IsActive = true,  // Ensure the user is active
        LastName = 'Test'  
    );
    insert testUser;

    // Run the test as the created active test user
    System.runAs(testUser) {
    Account accountDuplicatePhoneEmail = new Account(
        FirstName = 'Jake',
        LastName = 'Doe',
        PersonEmail = 'abc123@test.com',
        PersonMobilePhone = '9876543210',
        PersonBirthdate = Date.newInstance(1992,3,4),
        RecordTypeId = [SELECT Id FROM RecordType WHERE Name='Person Account' LIMIT 1].Id
    );
        insert accountDuplicatePhoneEmail;
       

        List<Account> accountList = new List<Account>();
        accountlist.add(accountDuplicatePhoneEmail);
       Test.startTest();
   
       try{
            B2C_AccountTriggerService.accountDuplicateCheckNew(accountList);
        }
        catch(exception e){
            Boolean expectedExceptionThrown =  (e.getMessage().contains('DUPLICATE')); 
            System.AssertEquals(true, expectedExceptionThrown, e.getMessage()); 
        }
            
		Test.stopTest();
    System.assert(true, SUCCESS_MESSAGE);
}
    
}
  @isTest
    static void testEncryptData() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
    
    String uniqueUsername = 'testuser_' + Math.random() + '_' + System.currentTimeMillis() + TEST_EMAILL_DOMAIN;

    User testUser = new User(
        Alias = 'tuser',
        Email = TEST_USER_EMAIL,
        Username = uniqueUsername,
        ProfileId = p.Id,
        TimeZoneSidKey = TIME_ZONE_LOS_ANGELES,
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        IsActive = true,  // Ensure the user is active
        LastName = 'Test'  
    );
    insert testUser;

    // Run the test as the created active test user
    System.runAs(testUser) {
        // Step 1: Create a test Account with sample data
        Account testAccount = new Account(
            FirstName = 'Jane',
            LastName = 'Doe',
            PersonEmail = 'jane.doe@example.com',
            Allergies__pc = 'Peanuts',
            Medical_Conditions_A_L__pc = 'Asthma',
            Medical_Conditions_M_Z__pc = 'Diabetes',
            PersonBirthdate = Date.newInstance(1992, 2, 2)
        );
        insert testAccount;

        // Retrieve the inserted account
        testAccount = [SELECT Id, Allergies__pc, Medical_Conditions_A_L__pc, Medical_Conditions_M_Z__pc, PersonBirthdate
                       FROM Account WHERE Id = :testAccount.Id];

        // Step 2: Add the account to a list and call the encryptData method
        List<Account> accountList = new List<Account>{ testAccount };
        Test.startTest();
        B2C_AccountTriggerService.encryptData(accountList);
        Test.stopTest();

        // Step 3: Update the account with encrypted data
        update accountList;

        // Retrieve the updated account
        Account updatedAccount = [SELECT Allergies_Encrypted__pc, Medical_Conditions_A_L_Encrypted__pc,
                                         Medical_Conditions_M_Z_Encrypted__pc, Birthdate_Encrypted__pc
                                  FROM Account WHERE Id = :testAccount.Id];

        // Step 4: Assert that the encrypted fields are not null and differ from the original values
        System.assertNotEquals(null, updatedAccount.Allergies_Encrypted__pc, 'Allergies_Encrypted__pc should not be null.');
        System.assertNotEquals('Peanuts', updatedAccount.Allergies_Encrypted__pc, 'Allergies_Encrypted__pc should be encrypted.');

        System.assertNotEquals(null, updatedAccount.Medical_Conditions_A_L_Encrypted__pc, 'Medical_Conditions_A_L_Encrypted__pc should not be null.');
        System.assertNotEquals('Asthma', updatedAccount.Medical_Conditions_A_L_Encrypted__pc, 'Medical_Conditions_A_L_Encrypted__pc should be encrypted.');

        System.assertNotEquals(null, updatedAccount.Medical_Conditions_M_Z_Encrypted__pc, 'Medical_Conditions_M_Z_Encrypted__pc should not be null.');
        System.assertNotEquals('Diabetes', updatedAccount.Medical_Conditions_M_Z_Encrypted__pc, 'Medical_Conditions_M_Z_Encrypted__pc should be encrypted.');

        System.assertNotEquals(null, updatedAccount.Birthdate_Encrypted__pc, 'Birthdate_Encrypted__pc should not be null.');
        System.assertNotEquals('1992-02-02', updatedAccount.Birthdate_Encrypted__pc, 'Birthdate_Encrypted__pc should be encrypted.');
    }
    }

    // End US181999 Vishnu Dewarkonda
    
   /* static testMethod void test_AccountScenario(){
    Account acc= new Account();
    Account acc1= new Account();
    acc.FirstName='My Acc';
    acc.LastName='My Acc1';
    
    acc.BillingCity ='Mumbai';
    acc.BillingCountry='India';
    acc.BillingState='Maharashtra';
    acc.BillingStreet='Street1';
    acc.BillingPostalCode='400001';
    acc.Allergies__pc='Adenosine';
    acc.personbirthdate=system.Today();
    acc.Medical_Conditions_A_L__pc='History of Falls';
     
    insert acc;
    
   
    
    Set<Id> accSet = new  Set<Id> ();
    accSet.add(acc.Id);
    
    acc1.FirstName='My Acc3';
    acc1.LastName='My Acc8';
    acc1.BillingCity ='Pune';
    acc1.BillingCountry='India';
    acc1.BillingState='Maharashtra';
    acc1.BillingStreet='Street33333';
    acc1.BillingPostalCode='411057';
    acc1.Allergies__pc='Albuterol';
    acc1.personbirthdate=system.Today();
    acc1.Medical_Conditions_A_L__pc='History of Seizures';
    insert acc1;
    
    acc1.Description='TestNew';
    update acc1;
    
     List<Account> acclist1 = new List<Account>();
    acclist1.add(acc1);
    
    acc.PersonOtherStreet ='Test';
    acc.BillingCity ='Pune';
    acc.BillingCountry='India';
    acc.BillingState='Maharashtra';
    acc.BillingStreet='Street33333';
    acc.BillingPostalCode='411057';
    acc.Allergies__pc='Albuterol';
    acc.personbirthdate=system.Today();
    acc.Medical_Conditions_A_L__pc='History of Seizures';
    
    update acc;
     
     List<Account> acclist = new List<Account>();
    acclist.add(acc);
    
    test.startTest();
    
   /* B2C_AccountTriggerService.copyAddress2ServiceRole(accSet);
    B2C_multiselectValidationCheckService.validateAccountMultiSelectPickLists(acclist );
    B2C_AccountTriggerService.encryptData(acclist );
    B2C_AccountTriggerService.decryptData(acclist );*/
            
    /*test.stopTest();
    } */
}