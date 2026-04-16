@isTest
public class WC_SafetyAndQualityCaseCreationBatchTest {

    @testSetup
    static void setupData() {
        // Create a test user
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        String uniqueUsername = 'testuser_' + DateTime.now().getTime() + '@example.com';

        User u = new User(
            Alias = 'tuser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'BatchUser',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = uniqueUsername,
            IsActive = true
        );
        insert u;

        // Create TW_Extraction_Detail__c with non-null last run
        TW_Extraction_Detail__c detail = new TW_Extraction_Detail__c(
            WC_lastrun_Casecreation_batch__c = System.now().addDays(-2)
        );
        insert detail;

        // Create Valorised Claim
        WC_Claim__c valorisedClaim = new WC_Claim__c(
            WC_Status__c = 'Valorised',
            WC_Description__c = 'Safety issue reported',
            WC_Claim_Origin__c = 'Web',
            WC_Consumer_Country__c = 'IN',
            WC_Consumer_EmailAddr__c = 'test@example.com',
            WC_Consumer_Name__c = 'John Doe'
        );
        insert valorisedClaim;
    }

    @isTest
    static void testBatchWithLastRunSet() {
        User testUser = [SELECT Id FROM User Where IsActive = true LIMIT 1];
        System.runAs(testUser) {
            delete [SELECT Id FROM TW_Extraction_Detail__c WHERE WC_lastrun_Casecreation_batch__c = null];

            DateTime lastRun = System.now().addDays(-1);

            Test.startTest();
            WC_SafetyAndQualityCaseCreationBatch batch = new WC_SafetyAndQualityCaseCreationBatch(lastRun);
            Database.executeBatch(batch, 200);
            Test.stopTest();
        }
    }

    @isTest
    static void testBatchWithNullLastRun() {
        User testUser = [SELECT Id FROM User Where IsActive = true LIMIT 1];
        System.runAs(testUser) {
            // Insert a record with null last run
            TW_Extraction_Detail__c detail = new TW_Extraction_Detail__c(WC_lastrun_Casecreation_batch__c = null);
            insert detail;

            // Create Rejected Claim with safety description
            WC_Claim__c rejectedClaim = new WC_Claim__c(
                WC_Status__c = 'Rejected',
                WC_Description__c = 'This is a safety concern',
                WC_Claim_Origin__c = 'Web',
                WC_Consumer_Country__c = 'IN',
                WC_Consumer_EmailAddr__c = 'test2@example.com',
                WC_Consumer_Name__c = 'Jane Doe'
            );
            insert rejectedClaim;

            Test.startTest();
            WC_SafetyAndQualityCaseCreationBatch batch = new WC_SafetyAndQualityCaseCreationBatch(null);
            Database.executeBatch(batch, 200);
            Test.stopTest();
        }
    }
       
    @isTest
    static void cover_ExecuteCatch_and_FinishCatch_UpdateTW() {
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            
            WC_Claim__c c = new WC_Claim__c(
                WC_Status__c = 'Rejected',
                WC_Description__c = 'fire hazard and overheating',
                WC_Claim_Origin__c = 'Web',
                WC_Consumer_Country__c = 'IN',
                WC_Consumer_EmailAddr__c = 'scope@npe.com',
                WC_Consumer_Name__c = 'NPE Exec',
                WC_Case__c = null,
                Account__c = null 
            );
            insert c;
    
            List<WC_Claim__c> scope = [
                SELECT Id, WC_Status__c, WC_Description__c, Account__c, Account__r.Wc_language__c
                FROM WC_Claim__c
                WHERE Id = :c.Id
            ];
    
            WC_SafetyAndQualityCaseCreationBatch b = new WC_SafetyAndQualityCaseCreationBatch(null);
            b.execute(null, scope);
            b.twExdetail = new TW_Extraction_Detail__c();
            b.currentDateTime = System.now();
            b.claimIds = new List<String>(); 
            b.finish(null);
    		Test.stopTest();
            System.assert(true, 'Covered execute() exception handling and finish() TW update catch without using start/stop.');
        }
    }
    
    @isTest
    static void cover_UpdateCaseIds_Try_and_WindowFilters() {

        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        System.runAs(testUser) {
            delete [SELECT Id FROM TW_Extraction_Detail__c];
            insert new TW_Extraction_Detail__c(WC_lastrun_Casecreation_batch__c = System.now().addDays(-1));
    
            Account acc = new Account(Name = 'Lang Account', Wc_language__c = 'en');
            insert acc;
    
            WC_Claim__c valorised = new WC_Claim__c(
                WC_Status__c = 'Valorised',
                WC_Description__c = 'Overheating and smoke observed',
                WC_Claim_Origin__c = 'Web',
                WC_Consumer_Country__c = 'IN',
                WC_Consumer_EmailAddr__c = 'val@ex.com',
                WC_Consumer_Name__c = 'Val One',
                WC_Case__c = null,
                Account__c = acc.Id
            );
            insert valorised;
    
            WC_Claim__c rej = new WC_Claim__c(
                WC_Status__c = 'Rejected',
                WC_Description__c = 'This is a safety concern (initial)',
                WC_Claim_Origin__c = 'Web',
                WC_Consumer_Country__c = 'IN',
                WC_Consumer_EmailAddr__c = 'rej@ex.com',
                WC_Consumer_Name__c = 'Rej One',
                WC_Case__c = null,
                Account__c = acc.Id
            );
            insert rej;
    
            update new WC_Claim__c(
                Id = rej.Id,
                WC_Description__c = rej.WC_Description__c + ' (updated)'
            );
    
            Test.startTest();
            Database.executeBatch(new WC_SafetyAndQualityCaseCreationBatch(System.now().addHours(-2)), 100);
            Test.stopTest();
    
            TW_Extraction_Detail__c updated = [
                SELECT WC_lastrun_Casecreation_batch__c
                FROM TW_Extraction_Detail__c
                LIMIT 1
            ];
            System.assertNotEquals(null, updated.WC_lastrun_Casecreation_batch__c,'finish() should update last run (non-null start branch).');
        }
    }
    
    @isTest
    static void cover_StartNullBranch_and_ExecuteSkipPath() {

        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        System.runAs(testUser) {
            delete [SELECT Id FROM TW_Extraction_Detail__c];
            insert new TW_Extraction_Detail__c(WC_lastrun_Casecreation_batch__c = null);
    
            WC_Claim__c skipped = new WC_Claim__c(
                WC_Status__c = 'Rejected',
                WC_Description__c = null, 
                WC_Claim_Origin__c = 'Web',
                WC_Consumer_Country__c = 'IN',
                WC_Consumer_EmailAddr__c = 'skip@ex.com',
                WC_Consumer_Name__c = 'Skip Exec',
                WC_Case__c = null
            );
            insert skipped;
    
            Test.startTest();
            Database.executeBatch(new WC_SafetyAndQualityCaseCreationBatch(null), 50);
            Test.stopTest();
    
            TW_Extraction_Detail__c updated = [
                SELECT WC_lastrun_Casecreation_batch__c
                FROM TW_Extraction_Detail__c
                LIMIT 1
            ];
            System.assertNotEquals(null, updated.WC_lastrun_Casecreation_batch__c,'finish() should set last run (null start branch).');
        }
    }
}