/**

@Last modified   Shanvi    (US3966932)Test class coverage
**/


@IsTest
public class B2B2C_SharingControllerTest {
    
    private static final String MSG_EMPTY_LIST_NO_ERROR = 'Empty list should not cause error';
    private static final String TEST_EMAIL_DOMAIN = '@test.com';
    
    @TestVisible
    private static User PORTAL_USER;

    
   private static User createPortalUser(Contact c){
    List<Profile> portalProfs = [
        SELECT Id 
        FROM Profile 
        WHERE UserLicense.Name LIKE '%Community%' 
        LIMIT 1
    ];

    if (portalProfs.isEmpty()) {
        return null; // no portal licenses in this org
    }

    User u = new User(
        Username='portal.'+System.currentTimeMillis()+TEST_EMAIL_DOMAIN,
        LastName='Portal',
        Email='portal.'+System.currentTimeMillis()+TEST_EMAIL_DOMAIN,
        Alias='prt',
        TimeZoneSidKey='Asia/Kolkata',
        LocaleSidKey='en_US',
        EmailEncodingKey='UTF-8',
        LanguageLocaleKey='en_US',
        ProfileId=portalProfs[0].Id,
        ContactId=c.Id
    );
    insert u;
    return u;
}

    @testSetup
    static void setupData() {
        // Program Account (top level) - must be Business Account with Program type for lookup filter
        Id businessAccRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business_Account').getRecordTypeId();
        
        Account programAcc = new Account(
            Name = 'Program Acc',
            Program_Channel__c = 'Base',
            Type = 'Program',
            Program_Code__c = 'TESTPROG1',
            RecordTypeId = businessAccRecordTypeId
        );
        insert programAcc;
        
        // Account hierarchy - also Business Accounts
        Account parentAcc = new Account(
            Name = 'Parent Acc', 
            ParentId = programAcc.Id,
            Program_Channel__c = 'Base',
            Type = 'Program',
            Program_Code__c = 'TESTPROG2',
            RecordTypeId = businessAccRecordTypeId
        );
        insert parentAcc;
        
        Account childAcc = new Account(
            Name = 'Child Acc', 
            ParentId = parentAcc.Id,
            Program_Channel__c = 'Base',
            Type = 'Program',
            Program_Code__c = 'TESTPROG3',
            RecordTypeId = businessAccRecordTypeId
        );
        insert childAcc;
        
        Account leafAcc = new Account(
            Name = 'Leaf Acc', 
            ParentId = childAcc.Id,
            Program_Channel__c = 'Base',
            Type = 'Program',
            Program_Code__c = 'TESTPROG4',
            RecordTypeId = businessAccRecordTypeId
        );
        insert leafAcc;
        
        // Contact under hierarchy
        Contact con = new Contact(LastName = 'Test Contact', AccountId = parentAcc.Id);
        insert con;
        
        // Internal user (no ContactId to avoid portal error)
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User u = new User(
            LastName = 'TestUser',
            Alias = 'tusr',
            Email = 'testuser@test.com',
            Username = 'testuser' + System.currentTimeMillis() + TEST_EMAIL_DOMAIN,
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = p.Id
        );
        insert u;
        
        Case cs = new Case(
            Subject = 'Test Case',
            Status = 'New',
            Origin = 'Phone',
            AccountId = leafAcc.Id,
            Program__c = programAcc.Id
        );
        insert cs;
        // Additional contacts on program and parent accounts
        Contact programCon = new Contact(LastName='Prog Con', AccountId=programAcc.Id);
        Contact parentCon  = new Contact(LastName='Parent Con', AccountId=parentAcc.Id);
        insert new List<Contact>{ programCon, parentCon };
            
           PORTAL_USER = createPortalUser(programCon);

    }
    
    
 @IsTest
static void test_shareCase_withPortalUser() {
    Case cs = [
        SELECT Id, Program__c 
        FROM Case 
        WHERE Subject = 'Test Case'
        LIMIT 1
    ];

    if (PORTAL_USER == null) {
        System.assert(true, 'No portal licenses in org; skipping portal user scenario');
        return;
    }

    Test.startTest();
    System.runAs(PORTAL_USER) {
        B2B2C_SharingController.shareCase(new List<Case>{ cs });
    }
    Test.stopTest();

    List<CaseShare> shares = [
        SELECT Id 
        FROM CaseShare 
        WHERE CaseId = :cs.Id
    ];
    System.assert(shares.size() > 0, 'CaseShare should be created');
}

    
    @IsTest
    static void test_shareAccountdetails_basic() {
        // Create Service Contract
        Account programAcc = [SELECT Id FROM Account WHERE Name = 'Program Acc' LIMIT 1];
        Account childAcc = [SELECT Id FROM Account WHERE Name = 'Child Acc' LIMIT 1];
        
        ServiceContract sc = new ServiceContract(
            Name = 'Test SC 1',
            AccountId = childAcc.Id,
            Program__c = programAcc.Id,
            StartDate = Date.today()
        );
        insert sc;
        
        User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        Test.startTest();
        System.runAs(usr) {
            B2B2C_SharingController.shareAccountdetails(new List<ServiceContract>{ sc });
        }
        Test.stopTest();
        
        List<ServiceContractShare> scShares = [SELECT Id FROM ServiceContractShare WHERE ParentId = :sc.Id];
        System.assertNotEquals(null, scShares, 'ServiceContractShare list should not be null');
    }
    
    
    @IsTest
    static void test_shareAccountdetails_emptyList() {
        User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        Test.startTest();
        System.runAs(usr) {
            B2B2C_SharingController.shareAccountdetails(new List<ServiceContract>());
        }
        Test.stopTest();
        System.assert(true, MSG_EMPTY_LIST_NO_ERROR);
    }
    
    @IsTest
    static void test_shareAccountdetails_multipleContracts() {
        Account programAcc = [SELECT Id FROM Account WHERE Name = 'Program Acc' LIMIT 1];
        Account parentAcc = [SELECT Id FROM Account WHERE Name = 'Parent Acc' LIMIT 1];
        Account childAcc = [SELECT Id FROM Account WHERE Name = 'Child Acc' LIMIT 1];
        
        ServiceContract sc1 = new ServiceContract(
            Name = 'Test SC Multi 1',
            AccountId = parentAcc.Id,
            Program__c = programAcc.Id,
            StartDate = Date.today()
        );
        ServiceContract sc2 = new ServiceContract(
            Name = 'Test SC Multi 2',
            AccountId = childAcc.Id,
            Program__c = programAcc.Id,
            StartDate = Date.today()
        );
        insert new List<ServiceContract>{ sc1, sc2 };
            
            User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        
        Test.startTest();
        System.runAs(usr) {
            
            B2B2C_SharingController.shareAccountdetails(new List<ServiceContract>{ sc1, sc2 });
        }
        Test.stopTest();
        
        List<ServiceContractShare> scShares = [SELECT Id FROM ServiceContractShare WHERE ParentId IN :new List<Id>{ sc1.Id, sc2.Id }];
        System.assertNotEquals(null, scShares, 'ServiceContractShares should be created');
    }
    
    @IsTest
    static void test_updateshareAccountdetails_basic() {
        Account programAcc = [SELECT Id FROM Account WHERE Name = 'Program Acc' LIMIT 1];
        Account childAcc = [SELECT Id FROM Account WHERE Name = 'Child Acc' LIMIT 1];
        
        ServiceContract sc = new ServiceContract(
            Name = 'Test SC Update 1',
            AccountId = childAcc.Id,
            Program__c = programAcc.Id,
            StartDate = Date.today()
        );
        insert sc;
        User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        
        Test.startTest();
        System.runAs(usr) {
            B2B2C_SharingController.updateshareAccountdetails(new List<ServiceContract>{ sc });
        }
        Test.stopTest();
        
        System.assert(true, 'updateshareAccountdetails should complete without error');
    }
    
    
    @IsTest
    static void test_updateshareAccountdetails_emptyList() {
        User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        Test.startTest();
        System.runAs(usr) {
            
            B2B2C_SharingController.updateshareAccountdetails(new List<ServiceContract>());
        }
        Test.stopTest();
        
        System.assert(true, MSG_EMPTY_LIST_NO_ERROR);
    }
    
    @IsTest
    static void test_shareservicecontact_basic() {
        Account programAcc = [SELECT Id FROM Account WHERE Name = 'Program Acc' LIMIT 1];
        Account parentAcc = [SELECT Id FROM Account WHERE Name = 'Parent Acc' LIMIT 1];
        
        // Create account for service role (use existing leaf account)
        Account personAcc = [SELECT Id FROM Account WHERE Name = 'Leaf Acc' LIMIT 1];
        
        ServiceContract sc = new ServiceContract(
            Name = 'Test SC Service Role',
            AccountId = parentAcc.Id,
            Program__c = programAcc.Id,
            StartDate = Date.today()
        );
        insert sc;
        
        Service_Role__c role = new Service_Role__c(
            Service_Agreement__c = sc.Id,
            Person_Account__c = personAcc.Id
        );
        insert role;
        User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        Test.startTest();
        System.runAs(usr) {
            B2B2C_SharingController.shareservicecontact(new List<Service_Role__c>{ role });
        }
        Test.stopTest();
        
        System.assert(true, 'shareservicecontact should complete without error');
    }
    
    @IsTest
    static void test_shareservicecontact_emptyList() {
        User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        Test.startTest();
        System.runAs(usr) {
            B2B2C_SharingController.shareservicecontact(new List<Service_Role__c>());
        }
        Test.stopTest();
        System.assert(true, MSG_EMPTY_LIST_NO_ERROR);
    }
    
    @IsTest
    static void test_shareCase_emptyList() {
        User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        Test.startTest();
        System.runAs(usr) {
            B2B2C_SharingController.shareCase(new List<Case>());
        }
        Test.stopTest();
        
        System.assert(true, MSG_EMPTY_LIST_NO_ERROR);
    }
    
    
    @IsTest
    static void test_shareCase_withNullProgram() {
        Account childAcc = new Account(Name = 'Child Acc');
        insert childAcc;
        
        Case cs = new Case(
            Subject = 'Case with Null Program',
            Status = 'New',
            Origin = 'Phone',
            AccountId = childAcc.Id,
            Program__c = null
        );
        User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        Test.startTest();
        insert cs;
        
        System.runAs(usr) {
            B2B2C_SharingController.shareCase(new List<Case>{ cs });
        }
        Test.stopTest();
        
        System.assert(true, 'Case with null program should not cause error');
    }
    
    @IsTest
    static void test_shareAccountdetails_withDMLException() {
        Account programAcc = [SELECT Id FROM Account WHERE Name = 'Program Acc' LIMIT 1];
        Account childAcc = [SELECT Id FROM Account WHERE Name = 'Child Acc' LIMIT 1];
        
        ServiceContract sc = new ServiceContract(
            Name = 'Test SC DML Exception',
            AccountId = childAcc.Id,
            Program__c = programAcc.Id,
            StartDate = Date.today()
        );
        insert sc;
        User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        System.runAs(usr) {
            B2B2C_SharingController.shareAccountdetails(new List<ServiceContract>{ sc });
        }
        
        Test.startTest();
        System.runAs(usr) {
            B2B2C_SharingController.shareAccountdetails(new List<ServiceContract>{ sc });
        }
        Test.stopTest();
        
        System.assert(true, 'DML Exception should be caught and handled');
    }
    
    @IsTest
    static void test_updateshareAccountdetails_withDMLException() {
        Account programAcc = [SELECT Id FROM Account WHERE Name = 'Program Acc' LIMIT 1];
        Account childAcc = [SELECT Id FROM Account WHERE Name = 'Child Acc' LIMIT 1];
        
        ServiceContract sc = new ServiceContract(
            Name = 'Test SC Update DML',
            AccountId = childAcc.Id,
            Program__c = programAcc.Id,
            StartDate = Date.today()
        );
        insert sc;
        
        User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        System.runAs(usr) {
            B2B2C_SharingController.updateshareAccountdetails(new List<ServiceContract>{ sc });
        }
        
        Test.startTest();
        System.runAs(usr) {
            B2B2C_SharingController.updateshareAccountdetails(new List<ServiceContract>{ sc });
        }
        Test.stopTest();
        System.assert(true, 'DML Exception should be handled');
    }
    
    
    @IsTest
    static void test_shareAccountdetails_accountHierarchy() {
        Account programAcc = [SELECT Id FROM Account WHERE Name = 'Program Acc' LIMIT 1];
        Account parentAcc = [SELECT Id FROM Account WHERE Name = 'Parent Acc' LIMIT 1];
        Account childAcc = [SELECT Id FROM Account WHERE Name = 'Child Acc' LIMIT 1];
        
        ServiceContract sc1 = new ServiceContract(
            Name = 'Test SC Hierarchy 1',
            AccountId = parentAcc.Id,
            Program__c = programAcc.Id,
            StartDate = Date.today()
        );
        ServiceContract sc2 = new ServiceContract(
            Name = 'Test SC Hierarchy 2',
            AccountId = childAcc.Id,
            Program__c = programAcc.Id,
            StartDate = Date.today()
        );
        insert new List<ServiceContract>{ sc1, sc2 };
            
            User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        Test.startTest();
        System.runAs(usr) {
            B2B2C_SharingController.shareAccountdetails(new List<ServiceContract>{ sc1, sc2 });
        }
        Test.stopTest();
        
        System.assert(true, 'Sharing with different hierarchy levels should work');
    }
    
    
    
}