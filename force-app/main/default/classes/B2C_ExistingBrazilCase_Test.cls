@isTest(SeeAllData=false)
public class B2C_ExistingBrazilCase_Test {

    // Constants to avoid duplicate string literals
    private static final String STATUS_WAITING_FOR_CONSUMER = 'Waiting for consumer';
    private static final String CASE_TYPE_PHILIPS_BRAND = 'Philips Brand';
    private static final String CASE_REASON_RECYCLING = 'Recycling queries';

    // ============================================================
    // Test 1: Existing Case Found
    // ============================================================
    @isTest
    static void SendTestMethod() {

        User usr = [Select Id from User where Id = :UserInfo.getUserId()];

        Group grp = new Group(Name='Queue1', Type='Queue');
        insert grp;
        insert new QueueSObject(QueueID = grp.Id, SObjectType = 'Case');

        System.runAs(usr) {

            MessagingChannel mc = new MessagingChannel();
            mc.DeveloperName='WA1';
            mc.MasterLabel='WA1';
            mc.MessageType='WhatsApp';
            mc.ConsentType='ImplicitOptIn';
            mc.IsActive=true;
            mc.RoutingType='OmniQueue';
            mc.TargetQueueId=grp.Id;
            mc.MessagingPlatformKey='whatsapp:+911111111111';
            insert mc;

            MessagingEndUser meu = new MessagingEndUser();
            meu.Name='User1';
            meu.MessagingChannelId = mc.Id;
            meu.MessageType='WhatsApp';
            meu.MessagingConsentStatus='ImplicitlyOptedIn';
            meu.MessagingPlatformKey='whatsapp:+911111111111';
            insert meu;

            MessagingSession ms = new MessagingSession();
            ms.MessagingEndUserId = meu.Id;
            ms.MessagingChannelId = mc.Id;
            ms.Status='Waiting';
            ms.StartTime = System.now().addMinutes(-5);
            ms.EndTime = System.now();
            insert ms;

            Case cs = new Case();
            cs.Status = STATUS_WAITING_FOR_CONSUMER;
            cs.Origin = 'WhatsApp';
            cs.Business_Type__c = 'PH';
            cs.B2C_Messaging_User__c = meu.Id;
            cs.Case_Domain__c='CARE';
            cs.Case_Type__c=CASE_TYPE_PHILIPS_BRAND;
            cs.B2C_Case_Issue__c='Sustainability';
            cs.Case_Reason__c=CASE_REASON_RECYCLING;
            cs.Case_Action_Resolution__c='Referral';
            insert cs;

            B2C_ExistingBrazilCase.OrderDetailsInput input =
                new B2C_ExistingBrazilCase.OrderDetailsInput();
            input.sMessagingId = ms.Id;

            Test.startTest();
            B2C_ExistingBrazilCase.checkWaitingForConsumer(
                new List<B2C_ExistingBrazilCase.OrderDetailsInput>{ input }
            );
            Test.stopTest();
        }
    }

    // ============================================================
    // Test 2: No Existing Case → ELSE branch
    // ============================================================
    @isTest
    static void testNoExistingCase() {

        User usr = [Select Id from User where Id = :UserInfo.getUserId()];

        Group grp = new Group(Name='Queue2', Type='Queue');
        insert grp;
        insert new QueueSObject(QueueID = grp.Id, SObjectType = 'Case');

        System.runAs(usr) {

            MessagingChannel mc = new MessagingChannel();
            mc.DeveloperName='WA2';
            mc.MasterLabel='WA2';
            mc.MessageType='WhatsApp';
            mc.ConsentType='ImplicitOptIn';
            mc.IsActive=true;
            mc.RoutingType='OmniQueue';
            mc.TargetQueueId=grp.Id;
            mc.MessagingPlatformKey='whatsapp:+922222222222';
            insert mc;

            MessagingEndUser meu = new MessagingEndUser();
            meu.Name='User2';
            meu.MessagingChannelId = mc.Id;
            meu.MessageType='WhatsApp';
            meu.MessagingConsentStatus='ImplicitlyOptedIn';
            meu.MessagingPlatformKey='whatsapp:+922222222222';
            insert meu;

            MessagingSession ms = new MessagingSession();
            ms.MessagingEndUserId = meu.Id;
            ms.MessagingChannelId = mc.Id;
            ms.Status='Waiting';
            ms.StartTime = System.now().addMinutes(-10);
            ms.EndTime = System.now();
            insert ms;

            // No case inserted → ELSE path executes

            B2C_ExistingBrazilCase.OrderDetailsInput input =
                new B2C_ExistingBrazilCase.OrderDetailsInput();
            input.sMessagingId = ms.Id;

            Test.startTest();
            B2C_ExistingBrazilCase.checkWaitingForConsumer(
                new List<B2C_ExistingBrazilCase.OrderDetailsInput>{ input }
            );
            Test.stopTest();
        }
    }

    // ============================================================
    // Test 3: Channel Mapping Coverage
    // ============================================================
    @isTest
static void testCoverage_B2CExistingBrazilCase() {

    User usr = [Select Id from User where Id = :UserInfo.getUserId()];

    // 1. Setup objects FIRST (avoids Mixed DML)
    Group grp = new Group(Name='Queue3', Type='Queue');
    insert grp;

    insert new QueueSObject(
        QueueID = grp.Id,
        SObjectType = 'Case'
    );

    System.runAs(usr) {

        //  2. Non-setup objects AFTER setup DML
        wa_Channel_vs_Country__c mapRec = new wa_Channel_vs_Country__c();
        mapRec.Name = 'BrazilChannel';
        mapRec.Country__c = 'BR';
        insert mapRec;

        // Messaging Channel
        MessagingChannel mc = new MessagingChannel();
        mc.DeveloperName='WA3';
        mc.MasterLabel='WA3';
        mc.MessageType='WhatsApp';
        mc.ConsentType='ImplicitOptIn';
        mc.IsActive=true;
        mc.RoutingType='OmniQueue';
        mc.TargetQueueId=grp.Id;
        mc.MessagingPlatformKey='whatsapp:+933333333333';
        insert mc;

        // Messaging End User
        MessagingEndUser meu = new MessagingEndUser();
        meu.Name='User3';
        meu.MessagingChannelId = mc.Id;
        meu.MessageType='WhatsApp';
        meu.MessagingConsentStatus='ImplicitlyOptedIn';
        meu.MessagingPlatformKey='whatsapp:+933333333333';
        insert meu;

        // Messaging Session
        MessagingSession ms = new MessagingSession();
        ms.MessagingEndUserId = meu.Id;
        ms.MessagingChannelId = mc.Id;
        ms.Status='Waiting';
        ms.StartTime = System.now().addMinutes(-5);
        ms.EndTime = System.now();
            insert ms;

        // Existing Case
        Case cs = new Case();
        cs.Status = STATUS_WAITING_FOR_CONSUMER;
        cs.Origin = 'WhatsApp';
        cs.Business_Type__c = 'PH';
        cs.B2C_Messaging_User__c = meu.Id;

        cs.Case_Domain__c='CARE';
        cs.Case_Type__c=CASE_TYPE_PHILIPS_BRAND;
        cs.B2C_Case_Issue__c='Sustainability';
        cs.Case_Reason__c=CASE_REASON_RECYCLING;
        cs.Case_Action_Resolution__c='Referral';
        insert cs;        // Input with Channel Name
        B2C_ExistingBrazilCase.OrderDetailsInput input =
            new B2C_ExistingBrazilCase.OrderDetailsInput();
        input.sMessagingId = ms.Id;
        input.Channel_Name = 'BrazilChannel';

        Test.startTest();
        List<B2C_ExistingBrazilCase.OrderDetailsOutput> result =
            B2C_ExistingBrazilCase.checkWaitingForConsumer(
                new List<B2C_ExistingBrazilCase.OrderDetailsInput>{ input }
            );
        Test.stopTest();

        System.assertEquals(true, result[0].sIsExisting);
    }
}

  @isTest
static void testExistingCase_WithAccount_UpdateBlocks()
{
    User usr = [Select Id from User where Name = 'Integration Agent' limit 1];

    Group grp = new Group(Name='Queue4', Type='Queue');
    insert grp;
    insert new QueueSObject(QueueID = grp.Id, SObjectType = 'Case');

    System.runAs(usr)
    {
        // Create person account instead of using SeeAllData
        Account acc = new Account(
            FirstName='Test',
            LastName='MessagingUser',
            RecordTypeId=[SELECT Id FROM RecordType WHERE SObjectType='Account' AND IsPersonType=true LIMIT 1].Id
        );
        insert acc;
        
        acc = [SELECT Id, PersonContactId FROM Account WHERE Id = :acc.Id];

        // Messaging Channel
        MessagingChannel mc = new MessagingChannel();
        mc.DeveloperName='WA4';
        mc.MasterLabel='WA4';
        mc.MessageType='WhatsApp';
        mc.ConsentType='ImplicitOptIn';
        mc.IsActive=true;
        mc.RoutingType='OmniQueue';
        mc.TargetQueueId=grp.Id;
        mc.MessagingPlatformKey='whatsapp:+944444444444';
        insert mc;

        // Messaging End User
        MessagingEndUser meu = new MessagingEndUser();
        meu.Name='User4';
        meu.MessagingChannelId = mc.Id;
        meu.MessageType='WhatsApp';
        meu.MessagingConsentStatus='ImplicitlyOptedIn';
        meu.MessagingPlatformKey='whatsapp:+944444444444';
        insert meu;

        // Messaging Session
        MessagingSession ms = new MessagingSession();
        ms.MessagingEndUserId = meu.Id;
        ms.MessagingChannelId = mc.Id;
        ms.Status='Waiting';
        ms.StartTime = System.now().addMinutes(-5);
        ms.EndTime = System.now();
        insert ms;

        // Case WITH AccountId + ContactId null → triggers update block
        Case cs = new Case();
        cs.Status = STATUS_WAITING_FOR_CONSUMER;
        cs.Origin = 'WhatsApp';
        cs.Business_Type__c = 'PH';
        cs.B2C_Messaging_User__c = meu.Id;

        cs.AccountId = acc.Id;
        cs.ContactId = acc.PersonContactId;
        
        //cs.WA_Country__c = 'Brazil';

        cs.Case_Domain__c='CARE';
        cs.Case_Type__c=CASE_TYPE_PHILIPS_BRAND;
        cs.B2C_Case_Issue__c='Sustainability';
        cs.Case_Reason__c=CASE_REASON_RECYCLING;
        cs.Case_Action_Resolution__c='Referral';

        insert cs;

        // Input
        B2C_ExistingBrazilCase.OrderDetailsInput input =
            new B2C_ExistingBrazilCase.OrderDetailsInput();
        input.sMessagingId = ms.Id;

        Test.startTest();
        B2C_ExistingBrazilCase.checkWaitingForConsumer(
            new List<B2C_ExistingBrazilCase.OrderDetailsInput>{ input }
        );
        Test.stopTest();
    }
}
}