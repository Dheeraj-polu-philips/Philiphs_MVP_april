@isTest
public class B2C_KM_RequestIntakeTest {

    @testSetup
    static void setupTestData() {

        RecordType rtModify = [
            SELECT Id FROM RecordType
            WHERE DeveloperName = 'B2C_KM_Modify_Article_Request'
            LIMIT 1
        ];

        RecordType rtNew = [
            SELECT Id FROM RecordType
            WHERE DeveloperName = 'B2C_KM_New_Article_Request'
            LIMIT 1
        ];

        // ----------------------------
        // 1. Draft New Article Request
        // ----------------------------
        B2C_KM_Request_Intake__c draftReq = new B2C_KM_Request_Intake__c(
            Title_of_Content__c = 'Draft Request',
            RecordTypeId = rtNew.Id,
            Assigned_Products__c = 'HD4462/28',
            B2C_KM_Status__c = 'Draft'
        );
        insert draftReq;

        // Attach File
        ContentVersion cv = new ContentVersion(
            Title = 'Test File',
            PathOnClient = 'Test.pdf',
            VersionData = Blob.valueOf('Dummy File'),
            IsMajorVersion = true
        );
        insert cv;

        ContentDocument doc = [
            SELECT Id FROM ContentDocument LIMIT 1
        ];

        insert new ContentDocumentLink(
            LinkedEntityId = draftReq.Id,
            ContentDocumentId = doc.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );

        // ----------------------------
        // 2. Modify Content Modification
        // ----------------------------
        insert new B2C_KM_Request_Intake__c(
            Title_of_Content__c = 'Modify CM',
            RecordTypeId = rtModify.Id,
            B2C_KM_Request_Type__c = 'Content Modification',
            B2C_KM_Status__c = 'Draft'
        );

        // ----------------------------
        // 3. Modify Translation Request
        // ----------------------------
        insert new B2C_KM_Request_Intake__c(
            Title_of_Content__c = 'Modify RT',
            RecordTypeId = rtModify.Id,
            B2C_KM_Request_Type__c = 'Request Translations',
            B2C_KM_Status__c = 'Draft'
        );

        // ----------------------------
        // 4. Missing Assigned Products
        // ----------------------------
        insert new B2C_KM_Request_Intake__c(
            Title_of_Content__c = 'Missing Products',
            RecordTypeId = rtNew.Id,
            B2C_KM_Status__c = 'Draft'
        );

        // ----------------------------
        // 5. Master Product for Lookup
        // ----------------------------
        insert new Master_Product__c(
            Name = 'HD4462/28',
            Product_Name__c = 'Test Product'
        );
    }

    // ---------------------------------------------------
    // ✅ Main Coverage Test: CheckFilesAvailability
    // ---------------------------------------------------
    @isTest
    static void test_CheckFilesAvailability() {

        User testUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        System.runAs(testUser) {
            List<B2C_KM_Request_Intake__c> reqs =
                [SELECT Id FROM B2C_KM_Request_Intake__c];

            Test.startTest();

            for (B2C_KM_Request_Intake__c rec : reqs) {
                String msg = B2C_KM_RequestIntake.CheckFilesAvailability(rec.Id);
                System.assertNotEquals(null, msg);
            }

            Test.stopTest();
        }
    }

    // ---------------------------------------------------
    // ✅ Test Rejected + Closed Branch
    // ---------------------------------------------------
    @isTest
    static void test_RejectedClosedStatus() {

        User testUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        System.runAs(testUser) {
            B2C_KM_Request_Intake__c rec =
                [SELECT Id FROM B2C_KM_Request_Intake__c LIMIT 1];

            // Update status after insert (allowed)
            rec.B2C_KM_Status__c = 'Rejected';
            update rec;

            Test.startTest();
            String msg = B2C_KM_RequestIntake.CheckFilesAvailability(rec.Id);
            Test.stopTest();

            System.assert(msg.contains('not allowed'));
        }
    }

    // ---------------------------------------------------
    // ✅ Test UpdateRequestIntake
    // ---------------------------------------------------
    @isTest
    static void test_UpdateRequestIntake() {

        User testUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        System.runAs(testUser) {
            B2C_KM_Request_Intake__c req =
                [SELECT Id, Title_of_Content__c
                 FROM B2C_KM_Request_Intake__c
                 LIMIT 1];

            req.Title_of_Content__c = 'Updated Title';

            Test.startTest();
            String result = B2C_KM_RequestIntake.UpdateRequestIntake(req);
            Test.stopTest();

            System.assertEquals('success', result);
        }
    }

    // ---------------------------------------------------
    // ✅ Test GetRequestIntake
    // ---------------------------------------------------
    @isTest
    static void test_GetRequestIntake() {

        User testUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        System.runAs(testUser) {
            B2C_KM_Request_Intake__c req =
                [SELECT Id FROM B2C_KM_Request_Intake__c LIMIT 1];

            Test.startTest();
            B2C_KM_Request_Intake__c result =
                B2C_KM_RequestIntake.GetRequestIntake(req.Id);
            Test.stopTest();

            System.assertNotEquals(null, result);
        }
    }

    // ---------------------------------------------------
    // ✅ Test Picklist Values
    // ---------------------------------------------------
    @isTest
    static void test_getPicklistValues() {

        User testUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        System.runAs(testUser) {
            Test.startTest();
            List<String> values = B2C_KM_RequestIntake.getPiklistValues();
            Test.stopTest();

            System.assert(values.size() > 0);
        }
    }

    // ---------------------------------------------------
    // ✅ Test Lookup Search
    // ---------------------------------------------------
    @isTest
    static void test_fetchLookupValues() {

        User testUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        System.runAs(testUser) {
            Test.startTest();
            List<sObject> result =
                B2C_KM_RequestIntake.fetchLookUpValues(
                    'HD',
                    'Master_Product__c',
                    new List<sObject>()
                );
            Test.stopTest();

            System.assert(result.size() > 0);
        }
    }
}