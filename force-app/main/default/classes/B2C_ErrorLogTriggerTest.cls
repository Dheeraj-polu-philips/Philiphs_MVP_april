/**
@Classname :       B2C_ErrorLogUtility
@Description :     US183068: Logging of errors for Remote Call In type  interfaces  and specifically Event Publisher errors
@Author:           Kunal Mannan
* Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
5.5     04/12/2016  Bijesh Kumar        Added test method for error logging for PSAP interface(US183811)
6.5     05/11/2016  Sujit Nirkhe        Added test method for error logging for SAP interface(US183455)
6.5     05/25/2016  Vishnu Dewarkonda   Addedtest method for for Error Assessment(US183069)
6.5     08/07/2017  Anjali Shukla        Added test method for KM Error Logging & Alerting - US243160
**/


@isTest
private class B2C_ErrorLogTriggerTest {
  private static final String EVENT_PUBLISHER = 'Event Publisher';
    
    
  TestMethod static void test_Error_log() {

    // Use the current active user for runAs
    User currentUser = [
        SELECT Id 
        FROM User 
        WHERE Id = :UserInfo.getUserId()
    ];

    System.runAs(currentUser) {

        Test.startTest();

        TW_Extraction_Detail__c dummyExt = new TW_Extraction_Detail__c(
            Boomi_Last_Extracted_Timestamp__c = System.now()
        );
        insert dummyExt;

        Error_Log__c err1 = B2C_UtilityClass.getErrorLog1();

        if (err1.Id == null) {
            insert err1;
        }

        err1 = [
            SELECT Error_Description__c,
                   Error_Status__c,
                   Internal_ID__c,
                   External_ID__c,
                   Message_Body__c,
                   Interface_Field_2__c,
                   Interface_Field_1__c,
                   External_System__c
            FROM Error_Log__c
            WHERE Id = :err1.Id
            LIMIT 1
        ];

        System.assertEquals('New', err1.Error_Status__c);
        System.assertEquals(EVENT_PUBLISHER, err1.External_System__c);
        System.assertNotEquals(null, err1.Interface_Field_1__c);
        System.assertNotEquals(null, err1.Internal_ID__c);

        Test.stopTest();
    }
}


TestMethod static void test_Error_logFailure(){ 
    Test.startTest();  
    TW_Extraction_Detail__c dummyExt = new TW_Extraction_Detail__c(
        Boomi_Last_Extracted_Timestamp__c = System.now()
    );
    insert dummyExt;
    Error_Log__c Err2 = B2C_UtilityClass.getErrorLog2();
    Err2 = [
        SELECT Error_Description__c, Error_Status__c, Internal_ID__c, External_ID__c,
               Message_Body__c, Interface_Field_2__c, Interface_Field_1__c, External_System__c
        FROM Error_Log__c 
        WHERE Id = :Err2.Id
    ];  
    System.assertEquals('New', Err2.Error_Status__c);
    System.assertEquals(EVENT_PUBLISHER, Err2.External_System__c);
    System.assertEquals(null, Err2.Interface_Field_1__c);
    Test.stopTest();   
}


TestMethod static void test_Error_log1(){ 
    Test.startTest();
    TW_Extraction_Detail__c dummyExt = new TW_Extraction_Detail__c(
        Boomi_Last_Extracted_Timestamp__c = System.now()
    );
    insert dummyExt;
    Error_Log__c Err3 = B2C_UtilityClass.getErrorLog3();
    if (Err3.Id == null) {
        insert Err3;
    }
    Err3 = [
        SELECT Error_Description__c, Error_Status__c, Internal_ID__c, External_ID__c,
               Message_Body__c, Interface_Field_2__c, Interface_Field_1__c, External_System__c
        FROM Error_Log__c
        WHERE Id = :Err3.Id
    ];
    System.assertEquals('New', Err3.Error_Status__c);
    System.assertEquals(EVENT_PUBLISHER, Err3.External_System__c);
    System.assertNotEquals(null, Err3.Interface_Field_1__c);
    Test.stopTest();
}


    //Start-US183811-Bijesh Kumar-PSAP interface error logging
    TestMethod static void test_Error_log_PSAP() {

    User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

    System.runAs(usr) {

        Test.startTest();

        TW_Extraction_Detail__c dummyExt = new TW_Extraction_Detail__c(
            Boomi_Last_Extracted_Timestamp__c = System.now()
        );
        insert dummyExt;

        Error_Log__c err4 = B2C_UtilityClass.getErrorLog4();

        err4 = [
            SELECT Error_Description__c,
                   Error_Status__c,
                   Internal_ID__c,
                   External_ID__c,
                   Message_Body__c,
                   External_System__c
            FROM Error_Log__c
            WHERE Id = :err4.Id
            LIMIT 1
        ];

        System.assertEquals('New', err4.Error_Status__c);
        System.assertEquals('PSAP', err4.External_System__c);

        Test.stopTest();
    }
}

    //End-US183811-Bijesh Kumar-PSAP interface error logging
    
    
    //Start-US183455-Sujit Nirkhe-SAP interface error logging
   TestMethod static void test_Error_log_SAP() {

    User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

    System.runAs(usr) {

        Test.startTest();

        TW_Extraction_Detail__c dummyExt = new TW_Extraction_Detail__c(
            Boomi_Last_Extracted_Timestamp__c = System.now()
        );
        insert dummyExt;

        Error_Log__c err4 = B2C_UtilityClass.getErrorLogSAP();

        err4 = [
            SELECT Error_Description__c,
                   Error_Status__c,
                   Internal_ID__c,
                   External_ID__c,
                   Message_Body__c,
                   External_System__c
            FROM Error_Log__c
            WHERE Id = :err4.Id
            LIMIT 1
        ];

        System.assertEquals('New', err4.Error_Status__c);
        System.assertEquals('SAP', err4.External_System__c);

        Test.stopTest();
    }
}

    //End-US183455-Sujit Nirkhe-SAP interface error logging
    
    //Start-Vishnu Dewarkonda- Method for Error Assessment(US183069)
  TestMethod static void test_Error_Assessment() {

    User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

    System.runAs(usr) {

        Test.startTest();

        TW_Extraction_Detail__c dummyExt = new TW_Extraction_Detail__c(
            Boomi_Last_Extracted_Timestamp__c = System.now()
        );
        insert dummyExt;

        // PSAP error creation
        Error_Log__c err5 = B2C_UtilityClass.getErrorLog4();

        err5 = [
            SELECT Error_Description__c,
                   Error_Status__c,
                   Internal_ID__c,
                   External_ID__c,
                   Message_Body__c,
                   External_System__c
            FROM Error_Log__c
            WHERE Id = :err5.Id
            LIMIT 1
        ];

        System.assertEquals('New', err5.Error_Status__c);
        System.assertEquals('PSAP', err5.External_System__c);

        Test.stopTest();
    }
}

 //END-Vishnu Dewarkonda- Method for Error Assessment(US183069)
  
    
    //Start-US207408-Sujit Nirkhe-MSODB interface error logging
    TestMethod
static void test_Error_log_MSODB_Account() {

    User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

    System.runAs(usr) {

        Test.startTest();

        insert new TW_Extraction_Detail__c(
            Boomi_Last_Extracted_Timestamp__c = System.now()
        );

        Error_Log__c err4 = B2C_UtilityClass.getErrorLogMSODBAccount();

        List<Error_Log__c> recList = [
            SELECT Error_Description__c,
                   Error_Status__c,
                   Internal_ID__c,
                   External_ID__c,
                   Message_Body__c,
                   External_System__c
            FROM Error_Log__c
            WHERE Id = :err4.Id
            LIMIT 1
        ];

        System.assertEquals(1, recList.size(), 'MSODB Error_Log__c record not inserted');
        Error_Log__c rec = recList[0];

        System.assertEquals('New', rec.Error_Status__c);
        System.assertEquals('MSODB', rec.External_System__c);

        Test.stopTest();
    }
}
    //End-US207408-Sujit Nirkhe-MSODB interface error logging
     // US243160 - Anjali Shukla - KM Error Logging & Alerting
  TestMethod
static void test_KMXMLerrors() {

    // Create an active test user for runAs context
    User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

    System.runAs(usr) {

        insert new TW_Extraction_Detail__c(
            Boomi_Last_Extracted_Timestamp__c = System.now()
        );

        Knowledge_Article__kav fakeKA = (Knowledge_Article__kav) 
            JSON.deserialize(
                '{"Title":"Test","Id":"ka123"}',
                Knowledge_Article__kav.class
            );

        List<Knowledge_Article__kav> kaList = new List<Knowledge_Article__kav>{ fakeKA };

        Test.startTest();
            B2C_ErrorLogUtility.KMXMLerrors(kaList, 'List Out of bounds');
        Test.stopTest();

        List<Error_Log__c> logs = [
            SELECT Id, Error_Description__c
            FROM Error_Log__c
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];

        System.assert(!logs.isEmpty(), 'KM XML Error Log was not created.');
    }
}

   
    
    //Start - Srijan Saurya - Test method for TWCaseResponseErrorCheck Method
    @istest static void TWCaseResponseErrorCheckTestMethod(){
        
        TW_CaseDetails__c twcd = new TW_CaseDetails__c();
        twcd.Status__c = 'Received by Trackwise';
        twcd.Description__c = 'Test Description';
        twcd.Boomi_Last_Extracted_CaseTimestamp__c = System.now();
        insert twcd;
        
        TW_Extraction_Detail__c txd = new TW_Extraction_Detail__c();
        txd.Boomi_Last_Extracted_Timestamp__c = twcd.Boomi_Last_Extracted_CaseTimestamp__c;
        insert txd;
        
        String twName = [Select Id, Name From TW_CaseDetails__c Limit 1].Name;
        Error_Log__c err = new Error_Log__c();
        err.Source__c = 'XcellentCare';
        err.External_System__c = 'Trackwise';
        err.Interface_Field_2__c = twName;
        err.External_Status__c = 'true';
        insert err;
        
        Error_Log__c err1 = new Error_Log__c();
        err1.Source__c = 'XcellentCare';
        err1.External_System__c = 'Trackwise';
        err1.Interface_Field_2__c = twName;
        err1.External_Status__c = 'false';
        err1.Error_Description__c = 'Test Description';
        insert err1;
        
        List<Error_Log__c> errList = [Select Id, Source__c, External_System__c, External_Status__c, Error_Description__c, Interface_Field_2__c From Error_Log__c Where Source__c = 'XcellentCare'];
        
        Test.startTest();
        System.assertEquals(err1.Source__c, errList[0].Source__c);
        B2C_ErrorLogUtility.TWCaseResponseErrorCheck(errList);
        Test.stopTest();
    }
    //End - - Srijan Saurya - Test method for TWCaseResponseErrorCheck Method
}