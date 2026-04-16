@isTest
global class Test_ContactProcess{
    public static testmethod void dotest(){
    	
    ObjectSettings__c objSet = new  ObjectSettings__c();
    objSet.Name = 'Contact';
    objSet.FieldName__c = 'LastName,FirstName';
    objSet.Active__c = true;
    insert objSet;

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
    acc.Name = 's$TestAcc$';
    accounts.add(acc);
    insert accounts;
    
    Contact contact = new Contact();
    contact.FirstName='f$TestName$';
    contact.LastName = 's$LastName$';
    contact.AccountId = accounts[0].id;
    insert contact;
    List <Contact> cons = [Select Id, FirstName, LastName from Contact where id=:contact.id];
    system.debug('Con '+cons[0]);
    system.assertequals(cons[0].FirstName,'f$TestName$');
    
    system.assertequals(cons[0].LastName,'s$LastName$');
    }
}