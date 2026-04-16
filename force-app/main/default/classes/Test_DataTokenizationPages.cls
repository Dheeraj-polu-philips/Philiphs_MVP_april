@isTest
private class Test_DataTokenizationPages {
    
    public static testmethod void test_dataTokenization(){
        DFG_HTTPMocksForTests mock = new DFG_HTTPMocksForTests();

        IntegrationSettingsMaster__c dfgIS =  new IntegrationSettingsMaster__c();
        dfgIs.Name = 'Param';
        dfgIs.EndPoint__c='https://app.dfg152.ru:7084/dfg-test';
        dfgIs.UserName__c ='user';
        dfgIS.Password__c='user';
        insert dfgIs; 

        TokenizationSettings__c ts = new TokenizationSettings__c();
        ts.Name = 'Param';
        ts.CheckToken__c = true;
        ts.FieldForLocalization__c = 'DFGLocal__c';
        ts.NameForLocalization__c = '';
        
        ts.isLocalize__c = true;
        ts.SignLocalization__c = 'Ru';
        ts.NameForTransaction__c = 'MailingCountry';
        ts.isTokenization__c = true;
        
        ts.FieldForLocalizationLead__c = 'Ru';
        ts.NameForLocalizationLead__c = 'MailingCountry';
        
        ts.FieldForLocalizationAcc__c = 'Ru';
        ts.NameForLocalizationAccount__c = 'MailingCountry';
        insert ts; 
         
        List <Account> accounts = new List <Account>();
        Account acc = new Account();
        acc.Name = 'TestAcc';
        accounts.add(acc);
        insert accounts;

        Contact contact = new Contact();
        contact.FirstName='TestName';
        contact.LastName = 'LastName';
        contact.AccountId = accounts[0].id;        
        contact.put(ts.FieldForLocalization__c, 'Ru');      
        insert contact;

        Test.startTest();
        mock.createTokenResponse();
        Test.setMock(HttpCalloutMock.class, mock);      
        mock.createTokenResponse();
        DataTokenizationController dtc = new DataTokenizationController();
        dtc.empty();
        dtc.runBulk();
        dtc.getSOList();
        dtc.getBulkSizeOptions();

        AsyncApexJob job = new AsyncApexJob();
        Batch_ObjectSendToCrypto b=new Batch_ObjectSendToCrypto('Contact');

        DataTokenizationController.BulkJobWrapper blop = new DataTokenizationController.BulkJobWrapper('Batch_ObjectSendToCrypto', job, 'Bulk tokenization of personal data in contact records', 'Records in DB will be tokenized after launch tokenization. The process can take a long time.','1');
        blop.run('Contact');
        dtc.loadBulkProcess();
        Test.stopTest();
        system.debug('AAAA '+[SELECT Id, LastName From Contact where id=:contact.id]); 
    }
    

    public static testmethod void test_dataDeTokenization(){
        DFG_HTTPMocksForTests mock = new DFG_HTTPMocksForTests();

        IntegrationSettingsMaster__c dfgIS =  new IntegrationSettingsMaster__c();
        dfgIs.Name = 'Param';
        dfgIs.EndPoint__c='https://app.dfg152.ru:7084/dfg-test';
        dfgIs.UserName__c ='user';
        dfgIS.Password__c='user';
        insert dfgIs; 


        List <Account> accounts = new List <Account>();
        Account acc = new Account();
        acc.Name = 's$TestAcc$';
        accounts.add(acc);
        insert accounts;

        Contact contact = new Contact();
        contact.FirstName='f$TestName$';
        contact.LastName = 's$LastName$';
        contact.AccountId = accounts[0].id;
        insert contact;

        Test.startTest();
        mock.createTokenResponse();
        Test.setMock(HttpCalloutMock.class, mock);      
        mock.createTokenResponse();
        DataDeTokenizationController dtc = new DataDeTokenizationController();
        dtc.empty();
        dtc.runBulk();
        dtc.getSOList();
        dtc.getBulkSizeOptions();

        AsyncApexJob job = new AsyncApexJob();
        Batch_ObjectGetCrypto b=new Batch_ObjectGetCrypto('Contact');

        DataDeTokenizationController.BulkJobWrapper blop = new DataDeTokenizationController.BulkJobWrapper('Batch_ObjectGetCrypto', job, 'Bulk tokenization of personal data in contact records', 'Records in DB will be tokenized after launch tokenization. The process can take a long time.','1');
        blop.run('Contact');
        dtc.loadBulkProcess();
        dtc.getIsProcess('Batch_ObjectGetCrypto');
        Test.stopTest();
        system.debug('AAAA '+[SELECT Id, LastName From Contact where id=:contact.id]);
    }

}