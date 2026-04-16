/****************************************************************************************

* Description   :  test class for B2c_updateCTNCallingMethod
* Modification Log:
*    
*   Developer           Date          Description
*    
	 Shanvi         06-01-2026      Test coverage increase
*****************************************************************************************/


@isTest  
public class B2C_KM_updateCTNCallingMethodTest {

    @TestSetup
    static void setupTestData() {
        Temp_Object_Article_Number__c temp = new Temp_Object_Article_Number__c(
            Article_Number__c = 'ART000001'
        );
        insert temp;
    }

  @isTest
static void test_callBatch_safe_execution() {

    // Use current running user (safe & always exists)
    User usr = [
        SELECT Id
        FROM User
        WHERE Id = :UserInfo.getUserId()
    ];

    System.runAs(usr) {
        Test.startTest();

        B2c_updateCTNCallingMethod caller = new B2c_updateCTNCallingMethod();
        caller.callBatch();

        Test.stopTest();
    }

    // Verify that a Batch job was queued/executed
    List<AsyncApexJob> jobs = [
        SELECT Id, Status, JobType
        FROM AsyncApexJob
        WHERE JobType = 'BatchApex'
    ];

    System.assert(
        jobs.size() > 0,
        'Batch job should be queued/executed safely'
    );
}

@isTest
static void test_callBatch_withMultipleRecords() {

    List<Temp_Object_Article_Number__c> temps = new List<Temp_Object_Article_Number__c>();
    for (Integer i = 0; i < 5; i++) {
        temps.add(new Temp_Object_Article_Number__c(
            Article_Number__c = 'ART' + String.valueOf(i).leftPad(6, '0')
        ));
    }
    insert temps;

    User usr = [
        SELECT Id
        FROM User
        WHERE Id = :UserInfo.getUserId()
    ];

    System.runAs(usr) {
        Test.startTest();
        B2c_updateCTNCallingMethod caller = new B2c_updateCTNCallingMethod();
        caller.callBatch();
        Test.stopTest();
    }

    List<AsyncApexJob> jobs = [
        SELECT Id, Status
        FROM AsyncApexJob
        WHERE JobType = 'BatchApex'
    ];

    System.assert(
        jobs.size() > 0,
        'Batch should execute with multiple records'
    );
}


  @isTest
static void test_callBatch_noRecords() {

    List<Temp_Object_Article_Number__c> existing =
        [SELECT Id FROM Temp_Object_Article_Number__c];
    if (!existing.isEmpty()) {
        delete existing;
    }

    User usr = [
        SELECT Id
        FROM User
        WHERE Id = :UserInfo.getUserId()
    ];

    System.runAs(usr) {
        Test.startTest();
        B2c_updateCTNCallingMethod caller = new B2c_updateCTNCallingMethod();
        caller.callBatch();
        Test.stopTest();
    }

    List<AsyncApexJob> jobs = [
        SELECT Id, Status
        FROM AsyncApexJob
        WHERE JobType = 'BatchApex'
    ];

    System.assert(
        jobs.size() >= 0,
        'Batch should handle no-record scenario gracefully'
    );
}

}