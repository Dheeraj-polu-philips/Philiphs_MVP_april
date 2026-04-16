/** Modification Log ===================================================================================================
   Date                       Author                           Modification description 
07 Oct 2019                 Ravi Kant                           Enhancing the test coverage.
15-5-2025                   Shanvi                              Increased code coverage to above 75.
**/
@isTest
global class Test_TriggerHelperD {
  
  public static testmethod void dotest(){
      Test.startTest();
      
       TriggerHelperD.checkPersonalRFBefore(new Contact(FirstName='n$ame$',LastName='rf'), new Set<String> {'LastName'}, 'RF', new Contact(LastName='rf'));
       TriggerHelperD.checkNotRFAfter(new Contact(FirstName='n$ame$',LastName='rf'), new Set<String> {'LastName'}, 'RF', new Contact(LastName='canada'));
       Boolean result = TriggerHelperD.checkBoolean(new User(isActive=TRUE), new Set<String>{'isActive'});
       
      system.debug('result = ' + result);
      System.assertEquals(true, result);
      Test.stopTest();
  
  }
    @testSetup static void methodName() {
        ObjectSettings__c obAccount = new ObjectSettings__c();
        obAccount.Name = 'Account';
        obAccount.Active__c = true;
        obAccount.FieldName__c = 'FirstName,LastName';
        
        ObjectSettings__c obContact = new ObjectSettings__c();
        obContact.Name = 'Contact';
        obContact.Active__c = true;
        obContact.FieldName__c = 'FirstName,LastName';
        
        list<ObjectSettings__c>lstObjectSetting = new list<ObjectSettings__c>();
        lstObjectSetting.add(obAccount);
        lstObjectSetting.add(obContact);
        insert lstObjectSetting;
        
        TokenizationSettings__c ts = new TokenizationSettings__c();
        ts.Name = 'Param';
        ts.CheckToken__c = true;
        ts.FieldForLocalizationAcc__c = 'PersonOtherCountryCode';
        ts.FieldForLocalization__c = 'MailingCountryCode';
        ts.FieldForLocalizationLead__c = 'DFGLocal__c';
        ts.NameForLocalizationAccount__c = 'RU';
        ts.NameForLocalization__c = 'RU';
        ts.NameForLocalizationLead__c = 'RU';
        ts.NameForTransaction__c = 'DFGTransactionId__c';
        ts.isLocalize__c = true;
        
        list<TokenizationSettings__c> lstTokenization = new list<TokenizationSettings__c>();
        lstTokenization.add(ts);
        insert lstTokenization;
        
        IntegrationSettingsMaster__c ism = new IntegrationSettingsMaster__c();
        ism.Name = 'Param';
        ism.EndPoint__c = 'xyz';
        ism.Password__c = 'xxx';
        ism.UserName__c = 'xxx';
        insert ism;
        
        Id devRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business_Account').getRecordTypeId();
        Account a0 = new Account();
        a0.recordTypeId = devRecordTypeId;
        //a0.FirstName = 'TestAccounta0';
        a0.Name = 'TestAccountLastNameA0';
        a0.Email_Address__c = 'a0@test.com';
        insert a0;
        
        Contact c0 = new Contact();
        c0.LastName = 'TestLastNameC1';
        c0.AccountId = a0.Id;
        c0.Email = 'c0@test.com';
        insert c0;
        
        Lead l2 = new Lead();
        l2.FirstName = 'TestLeadFirstNameL2';
        l2.LastName = 'TestLastNameL2';
        l2.Email = 'l2@test.com';
        l2.Opt_Out_All__c = true;
        l2.Status = 'New Lead';
        l2.HasSingleLeadAssessmentRecord__c = true;
        l2.DFGLocal__c = 'RU';
        //l2.RecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get('Master').getRecordTypeId();
        
        insert l2;
        l2.Status = 'Ordered';
        l2.Lead_Outcomes__c = 'DME Verified Order';
        update l2;
    }
    @isTest
    private static void testcheckDFGForObject(){
        User usr = [Select id from User where id=:userinfo.getUserId()];        
        System.RunAs(usr){
        Test.startTest();
            Boolean result = TriggerHelperD.checkDFGForObject('Account');
            System.debug('--testcheckDFGForObject---'+result);
            System.assertEquals(true, result);
        Test.stopTest();
    }
    }
    
    @isTest
    private static void testgetObjectFieldsT(){
        Test.startTest();
            String[] strs = TriggerHelperD.getObjectFieldsT('Contact');
            System.debug('--testgetObjectFieldsT---'+strs);
        Test.stopTest();
    }
    @isTest
    private static void test1(){
        Id devRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account a1 = new Account();
        a1.recordTypeId = devRecordTypeId;
        a1.FirstName = 'TestAccounta1';
        a1.LastName = 'TestAccountLastNameA1';
        a1.Email_Address__c = 'a1@test.com';
        insert a1;
        
        Contact c1 = new Contact();
        c1.LastName = 'TestLastNameC1';
        insert c1;
        
        Lead l1 = new Lead();
        l1.FirstName = 'TestLeadFirstNameL1demo';
        l1.LastName = 'Testdemo';
        l1.Email = 'l1demo@test.com';
        l1.Opt_Out_All__c = true;
        insert l1;
        
    }
    
    @isTest
    private static void testConvertationForLead(){
        
        list<Lead>newLeadList = new list<Lead>();
        map<id,Lead>oldLeadMap = new map<id,Lead>();
        Lead oldLead = [Select id,FirstName,LastName,Email,Opt_Out_All__c,DFGLocal__c,ConvertedContactId from Lead 
                            where FirstName='TestLeadFirstNameL2' AND
                           LastName='TestLastNameL2' AND
                           Email='l2@test.com'];
        Contact conOLd = [Select id,Name from Contact where name='TestLastNameC1'];
        Account accOld = [Select id,Name from Account where Name='TestAccountLastNameA0'];
            oldLeadMap.put(oldLead.id,oldLead);
            oldLead.Lead_Outcomes__c = 'DME Verified Order';
            Database.LeadConvert lc = new database.LeadConvert();
            lc.setLeadId(oldLead.id);
            lc.setContactId(conOld.Id);
            lc.setAccountId(accOld.Id);
            lc.setDoNotCreateOpportunity(false);
            lc.setConvertedStatus('Ordered');
            
            Database.LeadConvertResult lcr = Database.convertLead(lc);
            System.assert(lcr.isSuccess());
        Test.startTest();
            Test.setMock(HttpCalloutMock.class, new B2C_HTTPMockHelperD());
            HelperD.authorizationMasterIS();
            newLeadList = [Select id,FirstName,LastName,Email,Opt_Out_All__c,ConvertedContactId,DFGLocal__c from Lead 
                            where FirstName='TestLeadFirstNameL2' AND
                           LastName='TestLastNameL2' AND
                           Email='l2@test.com' AND
                          IsConverted=true];
            TriggerHelperD.convertationForLead(newLeadList, oldLeadMap);
        Test.stopTest();
    }
    
    /**test case when userproperty is false**/
    @isTest
    private static void testConvertationForLead_falseUserProp(){
        TokenizationSettings__c tkSet = [Select id,isUserProperty__c from TokenizationSettings__c where Name='param' limit 1];
        tkSet.isUserProperty__c = false;
        update tkSet;
        
        list<Lead>newLeadList = new list<Lead>();
        map<id,Lead>oldLeadMap = new map<id,Lead>();
        Lead oldLead = [Select id,FirstName,LastName,Email,Opt_Out_All__c,DFGLocal__c,ConvertedContactId from Lead 
                            where FirstName='TestLeadFirstNameL2' AND
                           LastName='TestLastNameL2' AND
                           Email='l2@test.com'];
        Contact conOLd = [Select id,Name from Contact where name='TestLastNameC1'];
        Account accOld = [Select id,Name from Account where Name='TestAccountLastNameA0'];
            oldLeadMap.put(oldLead.id,oldLead);
            oldLead.Lead_Outcomes__c = 'DME Verified Order';
            Database.LeadConvert lc = new database.LeadConvert();
            lc.setLeadId(oldLead.id);
            lc.setContactId(conOld.Id);
            lc.setAccountId(accOld.Id);
            lc.setDoNotCreateOpportunity(false);
            lc.setConvertedStatus('Ordered');
            
            Database.LeadConvertResult lcr = Database.convertLead(lc);
            System.assert(lcr.isSuccess());
        Test.startTest();
            Test.setMock(HttpCalloutMock.class, new B2C_HTTPMockHelperD());
            HelperD.authorizationMasterIS();
            newLeadList = [Select id,FirstName,LastName,Email,Opt_Out_All__c,ConvertedContactId,DFGLocal__c from Lead 
                            where FirstName='TestLeadFirstNameL2' AND
                           LastName='TestLastNameL2' AND
                           Email='l2@test.com' AND
                          IsConverted=true];
            TriggerHelperD.convertationForLead(newLeadList, oldLeadMap);
        Test.stopTest();
    }
    @isTest
static void testFieldChange() {
    User usr = [Select id from User where id=:userinfo.getUserId()];        
    System.RunAs(usr){

    ObjectSettings__c objSetting = new ObjectSettings__c(
        Name = 'Account', Active__c = true, FieldName__c = 'Phone'
    );
    insert objSetting;
    
    Account acc = B2C_TestDataUtility.getPersonAccount1();
    insert acc;
    
    // Update Phone to trigger field change
    acc.Phone = '9876543210';
    update acc;
    
    Test.startTest();
    TriggerHelperD.checkCommit2(
        new List<Account>{acc}, 
        'Account', 
        new Map<Id, Account>{acc.Id => acc}
    );
    Test.stopTest();
    
    }}

}