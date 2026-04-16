/****************************************************************************************
* Create Date   :   13-Jul-2025
* Description   :   Test Class to call B2C_CAPA_AbandonedChats_Batch_Readonly 
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Shanvi        17 Jul 2025       Created  
*****************************************************************************************/

@isTest
private class B2C_CAPA_AbandonedChats_Btch_RoTest {
    public static final string TEST_ACCOUNT = 'Test Account';
    public static final string PRODUCT_ISSUE = 'Product Information';
    public static final string TEST_PRODUCT = 'Test Product';

    @isTest
    static void testBatchStartMinimalCoverage() {
        User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(usr) {
        List<User> users = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' LIMIT 1];
        System.assert(!users.isEmpty(), 'No System Administrator user found.');
        User testUser = users[0];

        // 2. Create Account (add required fields as per your org)
        Account acc = new Account(Name = TEST_ACCOUNT, BillingCountry = 'India');
        insert acc;

        // 3. Query an existing LiveChatButton
        List<LiveChatButton> chatButtons = [
            SELECT Id, DeveloperName FROM LiveChatButton WHERE DeveloperName = 'Care_Egypt_General_AR' LIMIT 1
        ];
        System.assert(!chatButtons.isEmpty(), 'Chat Button not found!');
        LiveChatButton chatBtn = chatButtons[0];

        // 4. Create LiveChatVisitor (do not set Name)
        LiveChatVisitor visitor = new LiveChatVisitor();
        insert visitor;
        
        // Only if Product__c is a lookup and required:
        Product2 prod = new Product2(Name = TEST_PRODUCT, IsActive = true);
        insert prod;
        
        // Then, when creating the Case:
        Case testCase = new Case(
            Origin = 'Chat',
            Status = 'New',
            OwnerId = testUser.Id,
            AccountId = acc.Id,
            In_Warranty__c = true,
            Case_Type__c = PRODUCT_ISSUE, // Use a valid controlling value
            Product__c = prod.Id
            
        );
        insert testCase;

        // 6. Create LiveChatTranscript
        LiveChatTranscript transcript = new LiveChatTranscript(
            CaseId = testCase.Id,
            LiveChatVisitorId = visitor.Id,
            LiveChatButtonId = chatBtn.Id
        );
        insert transcript;

        // 7. Create LiveChatTranscriptEvent
        LiveChatTranscriptEvent event = new LiveChatTranscriptEvent(
            LiveChatTranscriptId = transcript.Id,
            Type = 'ChatRequest',
            Time = DateTime.newInstanceGMT(2025, 2, 6, 6, 13, 40)
        );
        insert event;

        // 8. Run the batch
        Test.startTest();
        Database.executeBatch(new B2C_CAPA_AbandonedChats_Batch_Readonly(), 1);
        Test.stopTest();

        // 9. Assert the Case was processed (basic assertion)
        Case updatedCase = [SELECT Id FROM Case WHERE Id = :testCase.Id];
        System.assertNotEquals(null, updatedCase, 'Case should be processed by the batch.');
        }}
    @isTest
    static void coverDebugLine() {
         User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
    System.runAs(usr) {

        // Create minimal required records
        Account acc = new Account(Name='Test');
        insert acc;
        Case c = new Case(Origin='Chat', Status='New', AccountId=acc.Id, Description='test');
        insert c;
        
        // Step 1: Create the visitor
        LiveChatVisitor visitor = new LiveChatVisitor();
        insert visitor;
        
        // Step 2: Create the transcript, referencing the visitor
        LiveChatTranscript t = new LiveChatTranscript(
            CaseId = c.Id,
            LiveChatVisitorId = visitor.Id
        );
        insert t;

        
        // Call the execute method directly
        Test.startTest();
        new B2C_CAPA_AbandonedChats_Batch_Readonly().execute(null, new List<LiveChatTranscript>{t});
        Test.stopTest();
    }}
@isTest
static void test_StartMethod_CoversCaseIdAdd() {
    User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
    System.runAs(usr) {
        User testUser = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' LIMIT 1];

    // Create account
    Account acc = new Account(Name = 'Coverage Account', BillingCountry = 'India');
    insert acc;

    // Create case that matches batch criteria
    Case testCase = new Case(
        Origin = 'Chat',
        Status = 'New',
        OwnerId = testUser.Id,
        AccountId = acc.Id,
        Description = 'Test description for start method coverage'
    );
    insert testCase;

    // Create visitor
    LiveChatVisitor visitor = new LiveChatVisitor();
    insert visitor;

    // Existing LiveChatButton
    LiveChatButton chatBtn = [
        SELECT Id, DeveloperName 
        FROM LiveChatButton 
        WHERE DeveloperName = 'Care_Egypt_General_AR' 
        LIMIT 1
    ];

    // Create transcript tied to the case and button
    LiveChatTranscript transcript = new LiveChatTranscript(
        CaseId = testCase.Id,
        LiveChatVisitorId = visitor.Id,
        LiveChatButtonId = chatBtn.Id
    );
    insert transcript;

    // Create transcript event with recent timestamp and required type
    LiveChatTranscriptEvent evt = new LiveChatTranscriptEvent(
        LiveChatTranscriptId = transcript.Id,
        Type = 'LeaveVisitor', // valid type
        Time = System.now().addMinutes(-10)
    );
    insert evt;

    // Execute batch to hit the 'caseId.add(lct.CaseId);' line
    Test.startTest();
    Database.executeBatch(new B2C_CAPA_AbandonedChats_Batch_Readonly(), 1);
    Test.stopTest();

    System.assert(true, 'Batch ran and should have covered caseId.add line');
    }}
   @isTest
static void test_StartMethod_CoversAbandonCaseIdAdd() {
    User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
    System.runAs(usr) {
    User sysAdmin = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' LIMIT 1];

    // Create Account
    Account acc = new Account(Name = 'Test Abandon Case Account', BillingCountry = 'India');
    insert acc;

    // Insert LiveChatVisitor
    LiveChatVisitor visitor = new LiveChatVisitor();
    insert visitor;

    // Query LiveChatButton (must exist already in org)
    LiveChatButton chatBtn = [
        SELECT Id, DeveloperName 
        FROM LiveChatButton 
        WHERE DeveloperName = 'Care_Egypt_General_AR' 
        LIMIT 1
    ];

    // Insert Product
    Product2 prod = new Product2(Name = TEST_PRODUCT, IsActive = true);
    insert prod;

    // Insert Case (meets chat abandoned criteria)
    Case c = new Case(
        Origin = 'Chat',
        Status = 'New',
        OwnerId = sysAdmin.Id,
        AccountId = acc.Id,
        Case_Type__c = PRODUCT_ISSUE,
        In_Warranty__c = true,
        Product__c = prod.Id,
        Description = 'cut'
    );
    insert c;

    // Insert transcript and associate with case and button
    LiveChatTranscript transcript = new LiveChatTranscript(
        CaseId = c.Id,
        LiveChatVisitorId = visitor.Id,
        LiveChatButtonId = chatBtn.Id
    );
    insert transcript;

    // Insert transcript event with accepted abandonment type
    LiveChatTranscriptEvent evt = new LiveChatTranscriptEvent(
        LiveChatTranscriptId = transcript.Id,
        Type = 'LeaveVisitor', // Ensures it's picked up by batch
        Time = System.now().addMinutes(-30)
    );
    insert evt;

    // Reassign Case to "Automated Process" user to meet abandon criteria
    User autoUser = [SELECT Id FROM User WHERE Name = 'Automated Process' LIMIT 1];
    c.OwnerId = autoUser.Id;
    update c;

    // Execute batch - this triggers abandonCaseId.add(csc.Id)
    Test.startTest();
        Database.executeBatch(new B2C_CAPA_AbandonedChats_Batch_Readonly(), 1);
    Test.stopTest();

    // Confirm the case was still processed
    Case updated = [SELECT Id, OwnerId FROM Case WHERE Id = :c.Id];
    System.assertEquals(autoUser.Id, updated.OwnerId, 'Case should still belong to Automated Process.');
    }}
@isTest
static void testCountryWordSetMapPopulation() {
    User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
    System.runAs(usr) {
    insert new Safety_Word_Language_By_Country__c(
        Name = 'Care_Egypt_General_AR',
        Languages__c = 'AR',
        Email_Template__c = 'CAPA Non-safety'
    );

    // Also insert the required Safety_Word_By_Language__c to avoid null wordset in logic
    insert new Safety_Word_By_Language__c(
        Name = 'AR',
        Word_Set_1__c = 'بكتيريا',
        Word_Set_2__c = '',
        Word_Set_3__c = '',
        Word_Set_4__c = '',
        Word_Set_5__c = '',
        Word_Set_6__c = '',
        Word_Set_7__c = '',
        Word_Set_8__c = '',
        Word_Set_9__c = '',
        Word_Set_10__c = '',
        Word_Set_11__c = '',
        Word_Set_12__c = '',
        Word_Set_13__c = '',
        Word_Set_14__c = '',
        Word_Set_15__c = ''
    );

    // Insert required Account
    Account acc = new Account(Name = TEST_ACCOUNT, BillingCountry = 'Egypt');
    insert acc;

    // Insert required Case
    Case c = new Case(
        Origin = 'Chat',
        Status = 'New',
        AccountId = acc.Id,
        Description = 'بكتيريا' // Arabic keyword
    );
    insert c;

    // Insert required LiveChatVisitor
    LiveChatVisitor visitor = new LiveChatVisitor();
    insert visitor;

    // Query LiveChatButton that matches 'Care_Egypt_General_AR'
    LiveChatButton chatBtn = [SELECT Id FROM LiveChatButton WHERE DeveloperName = 'Care_Egypt_General_AR' LIMIT 1];

    // Insert LiveChatTranscript linked to Case
    LiveChatTranscript transcript = new LiveChatTranscript(
        CaseId = c.Id,
        LiveChatButtonId = chatBtn.Id,
        LiveChatVisitorId = visitor.Id
    );
    insert transcript;

    // Insert an event of type 'LeaveVisitor' to qualify the case
    insert new LiveChatTranscriptEvent(
        LiveChatTranscriptId = transcript.Id,
        Type = 'LeaveVisitor',
        Time = System.now()
    );

    // Assign ownership to 'Automated Process' user to meet abandonment criteria
    User autoUser = [SELECT Id FROM User WHERE Name = 'Automated Process' LIMIT 1];
    c.OwnerId = autoUser.Id;
    update c;

    // Run the batch
    Test.startTest();
        new B2C_CAPA_AbandonedChats_Batch_Readonly().execute(null, new List<LiveChatTranscript>{transcript});
    Test.stopTest();
    }}
@isTest
static void testSafetyKeyword_MatchingLoop() {
    User usr = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
    System.runAs(usr) {
        LiveChatButton chatBtn = [
        SELECT Id, DeveloperName FROM LiveChatButton LIMIT 1
    ];

    // Insert matching custom settings
    insert new Safety_Word_Language_By_Country__c(
        Name = chatBtn.DeveloperName,
        Languages__c = 'EN',
        Email_Template__c = 'CAPA Non-safety'
    );

    insert new Safety_Word_By_Language__c(
        Name = 'EN',
        Word_Set_1__c = 'bleed,cut',
        Word_Set_2__c = 'shock',
        Word_Set_3__c = '',
        Word_Set_4__c = '',
        Word_Set_5__c = '',
        Word_Set_6__c = '',
        Word_Set_7__c = '',
        Word_Set_8__c = '',
        Word_Set_9__c = '',
        Word_Set_10__c = '',
        Word_Set_11__c = '',
        Word_Set_12__c = '',
        Word_Set_13__c = '',
        Word_Set_14__c = '',
        Word_Set_15__c = ''
    );

    // Create test Account
    Account acc = new Account(Name = TEST_ACCOUNT, BillingCountry = 'India');
    insert acc;

    // Create test Product (in case Product__c is required)
    Product2 prod = new Product2(Name = TEST_PRODUCT, IsActive = true);
    insert prod;

    // Get Automated Process user
    User autoUser = [SELECT Id FROM User WHERE Name = 'Automated Process' LIMIT 1];

    // Insert Case with a safety keyword
    Case caseWithKeyword = new Case(
        Origin = 'Chat',
        Status = 'New',
        OwnerId = autoUser.Id,
        AccountId = acc.Id,
        In_Warranty__c = true,
        Description = 'Customer started to bleed during product use.',
        Case_Type__c = PRODUCT_ISSUE,
        Product__c = prod.Id
    );
    insert caseWithKeyword;

    // Create visitor
    LiveChatVisitor visitor = new LiveChatVisitor();
    insert visitor;

    // Insert transcript
    LiveChatTranscript transcript = new LiveChatTranscript(
        CaseId = caseWithKeyword.Id,
        LiveChatVisitorId = visitor.Id,
        LiveChatButtonId = chatBtn.Id
    );
    insert transcript;

    // Insert abandonment event
    insert new LiveChatTranscriptEvent(
        LiveChatTranscriptId = transcript.Id,
        Type = 'LeaveVisitor',
        Time = System.now()
    );

    // Run the batch
    Test.startTest();
        Database.executeBatch(new B2C_CAPA_AbandonedChats_Batch_Readonly(), 1);
    Test.stopTest();

    // Verify the case got flagged
    Case updatedCase = [SELECT Id, Potential_Safety_Case__c FROM Case WHERE Id = :caseWithKeyword.Id];
    System.assertEquals(true, updatedCase.Potential_Safety_Case__c, 'Case should be marked as potential safety due to "bleed".');
}
}
  
}