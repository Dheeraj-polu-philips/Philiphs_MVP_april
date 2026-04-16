/**
@Classname :       B2C_AccountSearchControllerTest
@Description :     This test class is written to cover B2C_AccountSearchController. 
@Author:           Neha Garg
@Last Modified:    07/11/2014

@classname : B2C_AccountSearchController,B2C_AccountSearchControllerLtng,B2C_AccountSearchControllerLtngNew1
@User Story : 3548918
@Description : Improve Code Coverage for Classes/Triggers Part 5
@Author : Vedha S
@Last Modified : 10/02/2025
**/

@isTest(SeeAllData=false)
public class  B2C_AccountSearchControllerTest {
    
    public static final String TEST_UUID ='af8934a6-0de2-4c01-9b3c-649286ff222c';
    public static final String TEST_PRODCODE = '58PFL9956H/12';
    public static final String TEST_URL = 'https://test.janrain.com';
     private class B2C_MockHttpResponseGenerator implements HttpCalloutMock {
        private Integer statusCode;
        private String body;
        
        public B2C_MockHttpResponseGenerator(Integer statusCode, String body) {
            this.statusCode = statusCode;
            this.body = body;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setBody(body);
            return res;
        }
     }
    
    public static string accPersonEmail = 'pooja.muley@gmail.com';
    public static string accPersonEmail2 ='abc@def.com';
    public static string accPersonEmail3 ='partner.abhik.lall@philips.com';
    public static string accPersonPhone = '(743) 436-7432';
    public static string accPersonUUID = '1b9f67c1-9b06-4d55-8e07-3b44937f4d7b';
    public static string caseCustomEmail = 'testcapa@philips.com';
    public static string b2cJainURL= 'https://philips.dev.janraincapture.com/entity.find?type_name=user';
    public static string b2cJainURL2 = 'https://philips.dev.janraincapture.com/entity.find?type_name=user&filter=email=%27abdul.munaff@philips.com%27';
    public static string description = 'I got a burn';
    public static string querySELECT = 'SELECT ';
    public static string productCode=TEST_PRODCODE;
    public static string email360 = 'dummy@email.com';
    public static string accemail = 'mayank.jain2007@gmail.com';
    public static string accphone= '(123)456-7890';
    public static string phone = '123-456789';
    public static string WHEREClause = ' FROM Account WHERE Id = :fieldAccount';
    
    

    static TestMethod void getAccountsTest(){
        List<Account> personAcc = new List<Account>();        
        personAcc = B2C_TestDataUtility.getPersonAccountData();
        PageReference accsearch = Page.B2C_Account_Search;
        Test.setCurrentPage(accsearch); 
        test.startTest();
        personAcc[0].PersonEmail = accPersonEmail;
        personAcc[0].Phone = accPersonPhone;
        personAcc[0].Other_Email__c = accPersonEmail2;
        personAcc[0].AccountNumber = '897654';
        personAcc[0].FirstName = 'abc';
        personAcc[0].PersonMobilePhone = '8907678909';
        personAcc[0].PersonOtherStreet ='Bandra';
        personAcc[0].Home_House_Number__c = '467';
        personAcc[0].PersonOtherPostalCode = '567';
        personAcc[0].BillingPostalCode = '867';
        insert personAcc;
        List<Id> fixedSearchResults= new List<Id>();        
        for(Account accobj: personAcc){
            fixedSearchResults.add(accobj.Id);
        }            
        Test.setFixedSearchResults(fixedSearchResults);
        
        for(Account accobj: personAcc){
            system.assertequals(accobj.LastName,'Harrison');
        }        
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL;
            insert mycs;
        }       
        B2C_AccountSearchController controller = new B2C_AccountSearchController (new ApexPages.StandardController(personAcc[0]));
        controller.accFName = '-James';
        controller.accemail = personAcc[0].PersonEmail;
        controller.accLName = 'Harrison';
        controller.accphone= personAcc[0].Phone;
        controller.accpostalcode = '345';
        controller.bcity = 'Pune';
        controller.accstreet= 'Dadar';
        controller.matchletters=false;
        controller.accnum = '98765';
        controller.timedoutExp = '2015-04-04 14:12:12';
        controller.emailid360 = 'abc@wipro.com';
        
        controller.getAccounts();
        controller.getSearchResultsList();
        controller.getAccountFields();
        controller.reset();
        controller.selectedAccount();
        controller.selectedAccount360();
        controller.associateAccount();
        controller.getJanrainProducts(accPersonUUID, null);
        controller.saveAccount();
        controller.backToSearch();        
        test.stopTest();
    }
    
    static TestMethod void getAccountsLtngNew1Test(){
        List<Account> personAcc = new List<Account>();
        User usr = [Select id from User where id=:userinfo.getUserId()];
         System.RunAs(usr)            
        {
        personAcc = B2C_TestDataUtility.getPersonAccountData();            
        test.startTest();
        personAcc[0].personEmail = accPersonEmail3;
        personAcc[0].Phone =accPersonPhone;
        personAcc[0].Other_Email__c = accPersonEmail2;
        personAcc[0].UUID__c = accPersonUUID;
        personAcc[0].AccountNumber = '897654';
        personAcc[0].FirstName = 'abc';
        personAcc[0].personMobilePhone = '8907678909';
        personAcc[0].personOtherStreet ='Bandra';
        personAcc[0].Home_House_Number__c = '467';
        personAcc[0].personOtherPostalCode = '567';
        personAcc[0].BillingPostalCode = '867';
        insert personAcc;
        
        
        Case oppty = new Case();
        oppty.AccountId = personAcc[0].Id;
        oppty.status = 'New';        
        oppty.Origin = 'Chat';
        oppty.caseCustomEmail__c = caseCustomEmail;
        oppty.Description = description;
        insert oppty;
        
        // Step : Retrieve fieldset fields
        Schema.FieldSet fieldSet = Schema.SObjectType.Account.FieldSets.B2C_Account_Address_Information;
        List<String> fieldNames = new List<String>();
        for (Schema.FieldSetMember f : fieldSet.getFields()) {
            fieldNames.add(f.getFieldPath());
        }
        string fieldAccount = personAcc[0].Id;
        // Step : Dynamically query fields
        String query = querySELECT + String.join(fieldNames, ',') + WHEREClause;
        Account queriedRecord = Database.query(query);      
        system.assertNotEquals(queriedRecord,null);
        
        List<Id> fixedSearchResults= new List<Id>();        
        for(Account accobj: personAcc){
            fixedSearchResults.add(accobj.Id);
        }            
        Test.setFixedSearchResults(fixedSearchResults);
        
        for(Account accobj: personAcc){
            system.assertequals(accobj.LastName,'Harrison');
        }
        
        List<B2C_JanRainSetting__c> lstofJanRain = new List<B2C_JanRainSetting__c>();
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL;
            
            lstofJanRain.add(mycs);
            insert lstofJanRain;
        }       
        
        String jsonResponse = JSON.serialize(lstofJanRain);        
        B2C_AccountSearchControllerLtngNew1.getAccounts(accPersonEmail,accPersonPhone,true);
        B2C_AccountSearchControllerLtngNew1.account360(accPersonEmail,accPersonPhone);
        B2C_AccountSearchControllerLtngNew1.searchString360(accPersonEmail,accPersonPhone);
        B2C_AccountSearchControllerLtngNew1.retrieveAccountFields();
        B2C_AccountSearchControllerLtngNew1.getFieldSet('B2C_Account_Address_Information', 'Account');
        B2C_AccountSearchControllerLtngNew1.associateAccountToCase(oppty.Id,'Case',personAcc[0].Id);
        B2C_AccountSearchControllerLtngNew1.associateAccount360ToCase(oppty.Id,'Case',accPersonUUID,jsonResponse);
        Test.StopTest();
        }
    }
    
    
    static TestMethod void associateAccount360ToCaseLtngNew1Test(){
        List<Account> personAcc = new List<Account>();   
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr)            
        {
        personAcc = B2C_TestDataUtility.getPersonAccountData();            
        test.startTest();
        personAcc[0].PersonEmail = accPersonEmail3;
        personAcc[0].Phone = accPersonPhone;
        personAcc[0].Other_Email__c = accPersonEmail2;
        personAcc[0].UUID__c = accPersonUUID;
        personAcc[0].AccountNumber = '897654';
        personAcc[0].FirstName = 'abc';
        personAcc[0].PersonMobilePhone = '8907678909';
        personAcc[0].PersonOtherStreet ='Bandra';
        personAcc[0].Home_House_Number__c = '467';
        personAcc[0].PersonOtherPostalCode = '567';
        personAcc[0].BillingPostalCode = '867';
        insert personAcc;
        Product2 productRecord = new Product2(Name=productCode,ProductCode=productCode);
        insert productRecord;
        
        Case oppty = new Case();
        oppty.AccountId = personAcc[0].Id;
        oppty.status = 'New';       
        oppty.Origin = 'Chat';
        oppty.caseCustomEmail__c = caseCustomEmail;
        oppty.Description = description;
        insert oppty;
        
        
        // Step : Retrieve fieldset fields
        Schema.FieldSet fieldSet = Schema.SObjectType.Account.FieldSets.B2C_Account_Address_Information;
        List<String> fieldNames = new List<String>();
        for (Schema.FieldSetMember f : fieldSet.getFields()) {
            fieldNames.add(f.getFieldPath());
        }
        string fieldAccount = personAcc[0].Id;
        // Step : Dynamically query fields
        String query = querySELECT + String.join(fieldNames, ',') + WHEREClause;
        Account queriedRecord = Database.query(query);       
        system.assertNotEquals(queriedRecord,null);
        List<Id> fixedSearchResults= new List<Id>();        
        for(Account accobj: personAcc){
            fixedSearchResults.add(accobj.Id);
        }            
        Test.setFixedSearchResults(fixedSearchResults);
        
        for(Account accobj: personAcc){
            system.assertequals(accobj.LastName,'Harrison');
        }
        
        List<B2C_JanRainSetting__c> lstofJanRain = new List<B2C_JanRainSetting__c>();
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL;
            lstofJanRain.add(mycs);
            insert lstofJanRain;
        }       
        
        String jsonResponse = JSON.serialize(lstofJanRain);        
        B2C_AccountSearchControllerLtngNew1.B2C_360AccountSearch accSearchWrapper = new B2C_AccountSearchControllerLtngNew1.B2C_360AccountSearch();
        accSearchWrapper.uuid360 = accPersonUUID;
        accSearchWrapper.mobile360 = '1234567890';
        accSearchWrapper.givenname360 ='name';
        accSearchWrapper.LastName360 = 'last';
        accSearchWrapper.gender360 ='Male';
        accSearchWrapper.email360 = email360;
        accSearchWrapper.city360= 'pune';
        accSearchWrapper.primaryAddress1360 = 'address';
        accSearchWrapper.zip360 = '411057';
        accSearchWrapper.givenname360 ='gvnname';
        accSearchWrapper.state360 = 'maharashtra';
        accSearchWrapper.country360 = 'India';
        B2C_AccountSearchControllerLtngNew1.getAccounts(accPersonEmail,accPersonPhone,true);
        B2C_AccountSearchControllerLtngNew1.account360(accPersonEmail,accPersonPhone);
        B2C_AccountSearchControllerLtngNew1.searchString360(accPersonEmail,accPersonPhone);
        B2C_AccountSearchControllerLtngNew1.retrieveAccountFields();
        B2C_AccountSearchControllerLtngNew1.getFieldSet('B2C_Account_Address_Information', 'Account');
        B2C_AccountSearchControllerLtngNew1.associateAccountToCase(oppty.Id,'Case',personAcc[0].Id);
        B2C_AccountSearchControllerLtngNew1.associateAccount360ToCase(oppty.Id,'Case',null,jsonResponse);
        Test.StopTest();
        }
    }
    
    static TestMethod void associateAcc360ToCasewitoutuuidLtngNew1Test(){
        List<Account> personAcc = new List<Account>();      
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr)            
        {
        personAcc = B2C_TestDataUtility.getPersonAccountData();            
        test.startTest();
        personAcc[0].PersonEmail = accPersonEmail3;
        personAcc[0].Phone = '7434367432';
        personAcc[0].Other_Email__c = accPersonEmail2;
        personAcc[0].AccountNumber = '897654';
        personAcc[0].FirstName = 'abc';
        personAcc[0].PersonMobilePhone = '8907678909';
        personAcc[0].PersonOtherStreet ='Bandra';
        personAcc[0].Home_House_Number__c = '467';
        personAcc[0].PersonOtherPostalCode = '567';
        personAcc[0].BillingPostalCode = '867';
        insert personAcc;
        Product2 productRecord = new Product2(Name=productCode,ProductCode=productCode);
        insert productRecord;
        
        Case oppty = new Case();
        oppty.AccountId = personAcc[0].Id;
        oppty.status = 'New';
        oppty.Origin = 'Chat';
        oppty.caseCustomEmail__c = caseCustomEmail;
        oppty.Description = description;
        insert oppty;
        
        
        // Step : Retrieve fieldset fields
        Schema.FieldSet fieldSet = Schema.SObjectType.Account.FieldSets.B2C_Account_Address_Information;
        List<String> fieldNames = new List<String>();
        for (Schema.FieldSetMember f : fieldSet.getFields()) {
            fieldNames.add(f.getFieldPath());
        }
        string fieldAccount = personAcc[0].Id;
        // Step : Dynamically query fields
        String query = querySELECT + String.join(fieldNames, ',') + WHEREClause;
        Account queriedRecord = Database.query(query);      
        system.assertNotEquals(queriedRecord,null);

        List<Id> fixedSearchResults= new List<Id>();        
        for(Account accobj: personAcc){
            fixedSearchResults.add(accobj.Id);
        }            
        Test.setFixedSearchResults(fixedSearchResults);
        
        for(Account accobj: personAcc){
            system.assertequals(accobj.LastName,'Harrison');
        }
        
        List<B2C_JanRainSetting__c> lstofJanRain = new List<B2C_JanRainSetting__c>();
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL;
            lstofJanRain.add(mycs);
            insert lstofJanRain;
        }       
        
        String jsonResponse = JSON.serialize(lstofJanRain);        
        B2C_AccountSearchControllerLtngNew1.B2C_360AccountSearch accSearchWrapper = new B2C_AccountSearchControllerLtngNew1.B2C_360AccountSearch();
        accSearchWrapper.mobile360 = '1234567890';
        accSearchWrapper.givenname360 ='name';
        accSearchWrapper.LastName360 = 'last';
        accSearchWrapper.gender360 ='Male';
        accSearchWrapper.email360 = email360;
        accSearchWrapper.city360= 'pune';
        accSearchWrapper.primaryAddress1360 = 'address';
        accSearchWrapper.zip360 = '411057';
        accSearchWrapper.givenname360 ='gvnname';
        accSearchWrapper.state360 = 'maharashtra';
        accSearchWrapper.country360 = 'India';
        B2C_AccountSearchControllerLtngNew1.getAccounts(accPersonEmail,'7434367432',false);
        B2C_AccountSearchControllerLtngNew1.account360(accPersonEmail,accPersonPhone);
        B2C_AccountSearchControllerLtngNew1.searchString360(accPersonEmail,accPersonPhone);
        B2C_AccountSearchControllerLtngNew1.retrieveAccountFields();
        B2C_AccountSearchControllerLtngNew1.getFieldSet('B2C_Account_Address_Information', 'Account');
        B2C_AccountSearchControllerLtngNew1.associateAccountToCase(oppty.Id,'Case',personAcc[0].Id);
        B2C_AccountSearchControllerLtngNew1.associateAccount360ToCase(oppty.Id,'Case',null,jsonResponse);
        Test.StopTest();
        }
    }
    
    static TestMethod void getAccountsTest_2() {
        Account acc = new Account();
        List<Account> personAcc = new List<Account>();
        personAcc = B2C_TestDataUtility.getPersonAccountData();
        PageReference accsearch = Page.B2C_Account_Search;
        Test.setCurrentPage(accsearch); 
        test.startTest();
        Case cs = new Case(Origin='Phone', Status='Open', Priority='Medium',No_Info_Account__c = true);
        personAcc[0].PersonEmail = accPersonEmail;
        personAcc[0].Phone = '09876543234';
        insert personAcc ;
        List<Id> fixedSearchResults= new List<Id>();        
        for(Account accobj: personAcc){
            fixedSearchResults.add(accobj.Id);
        }
        insert cs ;
        for(Account accobj: personAcc){
            system.assertequals(accobj.LastName,'Harrison');
        }
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL;
            insert mycs;
        }       
        
        ApexPages.currentPage().getParameters().put('id',cs.id); 
        B2C_AccountSearchController controller = new B2C_AccountSearchController (new ApexPages.StandardController(acc));
        controller.accemail = '';
        controller.accLName = '';
        controller.accphone= '';
        controller.accpostalcode = '';
        controller.bcity = '';
        controller.accstreet= '';
        controller.matchletters=true;
        controller.getAccounts();
        controller.reset();
        controller.getSearchResultsList();
        controller.getAccountFields();
        controller.selectedAccount();
        controller.selectedAccount360();
        controller.associateAccount();
        controller.getJanrainProducts(accPersonUUID, null);
        controller.saveAccount();
        controller.backToSearch();       
        test.stopTest();
    }
    
    static TestMethod void getAccountsTest2() {
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL2;
            insert mycs;
        }   
        Account acc = new Account(); 
        List<Account> personAcc = new List<Account>();
        personAcc = B2C_TestDataUtility.getPersonAccountData();
        PageReference accsearch = Page.B2C_Account_Search;
        Test.setCurrentPage(accsearch); 
        test.startTest();
        insert personAcc ;
        List<Id> fixedSearchResults= new List<Id>();        
        for(Account accobj: personAcc){
            fixedSearchResults.add(accobj.Id);
        }
        B2C_AccountSearchController controller = new B2C_AccountSearchController (new ApexPages.StandardController(acc));
        controller.accFName = 'James';
        controller.accemail = accemail;
        controller.accLName = 'Harrison';
        controller.accphone= accphone;
        controller.accpostalcode = '345';
        controller.bcity = 'Pune';
        controller.accstreet= 'Da dar';
        controller.accnum = '98765';
        controller.matchletters=false;
        controller.getAccounts();
        controller.reset();
        controller.getSearchResultsList();
        controller.getAccountAddressFields();
        controller.createNewAccount();
        test.stopTest();
    }
    
    static TestMethod void selectedAccount() {
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL2;
            insert mycs;
        } 
        Account acc = new Account();
        acc= B2C_TestDataUtility.getPersonAccount();
        PageReference accsearch = Page.B2C_Account_Search;
        Test.setCurrentPage(accsearch); 
        test.startTest();
        acc.PersonEmail = accPersonEmail;
        acc.Phone = '123-45679';
        insert acc;
        
        B2C_AccountSearchController controller = new B2C_AccountSearchController (new ApexPages.StandardController(acc));
        Test.setCurrentPage(accsearch); 
        controller.selectedAccount();
        controller.accemail = acc.PersonEmail;
        controller.accphone= acc.Phone;
        test.stopTest();
    }
    
    static TestMethod void selectedAccount360() {
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL2;
            insert mycs;
        } 
        Account acc = new Account();
        acc= B2C_TestDataUtility.getPersonAccount();
        PageReference accsearch = Page.B2C_Account_Search;
        Test.setCurrentPage(accsearch); 
        test.startTest();
        acc.PersonEmail = accPersonEmail;
        acc.Phone = '23456790';
        insert acc;
        List<Id> fixedSearchResults= new List<Id>();        
        fixedSearchResults.add(acc.Id);
        B2C_AccountSearchController controller = new B2C_AccountSearchController (new ApexPages.StandardController(acc));
        Test.setCurrentPage(accsearch); 
        controller.selectedAccount360();
        controller.accemail = acc.PersonEmail;
        controller.accphone= acc.Phone;
        test.stopTest();
    }
    
    static TestMethod void associateAccountTest(){        
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL2;
            insert mycs;
        }       
        
        Account acc = new Account();
        Case cs = new Case(Origin='Phone', Status='Open', Priority='Medium',No_Info_Account__c = true);
        acc= B2C_TestDataUtility.getPersonAccount();
        PageReference accsearch = Page.B2C_Account_Search;
        Test.setCurrentPage(accsearch);
        test.startTest();
        acc.PersonEmail = accPersonEmail;
        acc.Phone = '12345679';
        insert acc;
        
        insert cs;
        ApexPages.currentPage().getParameters().put('id',cs.id); 
        B2C_AccountSearchController controller = new B2C_AccountSearchController (new ApexPages.StandardController(acc));
        controller.accountId = acc.id;
        controller.associateAccount();
        controller.accemail = acc.PersonEmail;
        controller.accphone= acc.Phone;
        test.stopTest();
    } 
    
    static TestMethod void associateAccount360Test(){        
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL2;
            insert mycs;
        }
        
        Account acc = new Account();
        Product2 productRecord = new Product2(Name=productCode,ProductCode=productCode);
        Case cs = new Case(Origin='Phone', Status='Open', Priority='Medium',No_Info_Account__c = true);
        acc= B2C_TestDataUtility.getPersonAccount();
        PageReference accsearch = Page.B2C_Account_Search;
        Test.setCurrentPage(accsearch);
        test.startTest();
        acc.PersonEmail = accPersonEmail;
        acc.Phone = '09876543223';
        insert acc;
        insert productRecord;
        insert cs;
        ApexPages.currentPage().getParameters().put('id',cs.id); 
        B2C_AccountSearchController controller = new B2C_AccountSearchController (new ApexPages.StandardController(acc));
        B2C_AccountSearchController.B2C_360AccountSearch accSearchWrapper = new B2C_AccountSearchController.B2C_360AccountSearch();
        accSearchWrapper.uuid360 = accPersonUUID;
        accSearchWrapper.mobile360 = '1234567890';
        accSearchWrapper.givenname360 ='name';
        accSearchWrapper.LastName360 = 'last';
        accSearchWrapper.gender360 ='Male';
        accSearchWrapper.email360 = email360;
        accSearchWrapper.city360= 'pune';
        accSearchWrapper.primaryAddress1360 = 'address';
        accSearchWrapper.zip360 = '411057';
        accSearchWrapper.givenname360 ='gvnname';
        accSearchWrapper.state360 = 'maharashtra';
        accSearchWrapper.country360 = 'India';
        controller.search360List.add(accSearchWrapper);
        controller.uuid= accPersonUUID;
        controller.associateAccount360();
        controller.accemail = acc.PersonEmail;
        controller.accphone= acc.Phone;
        controller.getJanrainProducts(accPersonUUID, null);
        
        test.stopTest();
    }
    
    static TestMethod void getSaveAccountTest(){
        
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL2;
            insert mycs;
        }       
        
        Account acc = new Account();
        Case cs = new Case(Origin='Phone', Status='Open', Priority='Medium',No_Info_Account__c = true);
        acc= B2C_TestDataUtility.getPersonAccount();
        PageReference accsearch = Page.B2C_Account_Search;
        Test.setCurrentPage(accsearch);
        test.startTest();
        acc.PersonEmail = accPersonEmail;
        acc.Phone = '1234567234';
        insert acc;
        insert cs;
        ApexPages.currentPage().getParameters().put('id',cs.id); 
        B2C_AccountSearchController controller = new B2C_AccountSearchController (new ApexPages.StandardController(acc));
        controller.accFName = 'James';
        controller.accLName = 'lates';
        controller.accemail = accemail;
        controller.accphone= '1234567890';
        controller.accpostalcode = '345';
        controller.bcity = 'Pune';
        controller.accstreet= 'Dadar';
        controller.matchletters=True;
        controller.accnum = '98765';
        controller.accountId = acc.id;
        controller.account = acc;
        controller.account360(accemail,'1234567890');
        controller.saveAccount();
        controller.backToSearch();
        test.stopTest();
    }
    
    static TestMethod void associateAccount360Test_test2()
    {        
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL2;
            insert mycs;
        }       
        
        Account acc = new Account();
        Case cs = new Case(Origin='Phone', Status='Open', Priority='Medium',No_Info_Account__c = true);
        acc= B2C_TestDataUtility.getPersonAccount();
        acc.PersonEmail = accPersonEmail;
        acc.Phone = phone;
        PageReference accsearch = Page.B2C_Account_Search;
        Test.setCurrentPage(accsearch);
        test.startTest();
        insert acc;
        List<Id> fixedSearchResults= new List<Id>();        
        
        fixedSearchResults.add(acc.Id);
        Test.setFixedSearchResults(fixedSearchResults);  
        cs.AccountId = acc.Id;
        insert cs;
        ApexPages.currentPage().getParameters().put('id',cs.id); 
        B2C_AccountSearchController controller = new B2C_AccountSearchController (new ApexPages.StandardController(acc));
        controller.getAccounts();
        controller.uuid= '1b9f67c1-9b06-4d55-8e07-3b44937f4d7g';
        controller.associateAccount360();
        controller.accemail = accPersonEmail; 
        controller.accphone= phone; 
        test.stopTest();
    }
    
    static TestMethod void getAccountsLtngTest(){
        List<Account> personAcc = new List<Account>();
         User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr)            
        {
        personAcc = B2C_TestDataUtility.getPersonAccountData();
        PageReference accsearch = Page.B2C_Account_Search;
        Test.setCurrentPage(accsearch); 
        test.startTest();
        personAcc[0].PersonEmail = accPersonEmail;
        personAcc[0].Phone = accPersonPhone;
        personAcc[0].Other_Email__c = accPersonEmail2;
        personAcc[0].AccountNumber = '897654';
        personAcc[0].FirstName = 'abc';
        personAcc[0].PersonMobilePhone = '8907678909';
        personAcc[0].PersonOtherStreet ='Bandra';
        personAcc[0].Home_House_Number__c = '467';
        personAcc[0].PersonOtherPostalCode = '567';
        personAcc[0].BillingPostalCode = '867';
        insert personAcc;
        List<Id> fixedSearchResults= new List<Id>();        
        for(Account accobj: personAcc){
            fixedSearchResults.add(accobj.Id);
        }            
        Test.setFixedSearchResults(fixedSearchResults);
        
        for(Account accobj: personAcc){
            system.assertequals(accobj.LastName,'Harrison');
        }
        
        //////////////////////////////
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL;
            insert mycs;

        }       
        //////////////////////////////////////////
        B2C_AccountSearchControllerLtng controller = new B2C_AccountSearchControllerLtng (new ApexPages.StandardController(personAcc[0]));
        controller.accFName = '-James';
        controller.accemail = personAcc[0].PersonEmail;
        controller.accLName = 'Harrison';
        controller.accphone= personAcc[0].Phone;
        controller.accpostalcode = '345';
        controller.bcity = 'Pune';
        controller.accstreet= 'Dadar';
        controller.matchletters=false;
        controller.accnum = '98765';
        controller.timedoutExp = '2015-04-04 14:12:12';
        controller.emailid360 = 'abc@wipro.com';
        
        controller.getAccounts();
        controller.getSearchResultsList();
        controller.getAccountFields();
        controller.reset();
        controller.selectedAccount();
        controller.selectedAccount360();
        controller.associateAccount();
        controller.getJanrainProducts(accPersonUUID, null);
        controller.saveAccount();
        test.stopTest();
        }
    }       
    
    static TestMethod void getAccountsLtngTest_2() {
        Account acc = new Account();
        List<Account> personAcc = new List<Account>();
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr)            
        {
        personAcc = B2C_TestDataUtility.getPersonAccountData();
        PageReference accsearch = Page.B2C_Account_Search;
        Test.setCurrentPage(accsearch); 
        test.startTest();
        Case cs = new Case(Origin='Phone', Status='Open', Priority='Medium',No_Info_Account__c = true);
        personAcc[0].PersonEmail = accPersonEmail;
        personAcc[0].Phone = '09876543234';
        insert personAcc ;
        List<Id> fixedSearchResults= new List<Id>();        
        for(Account accobj: personAcc){
            fixedSearchResults.add(accobj.Id);
        }
        insert cs ;
        for(Account accobj: personAcc){
            system.assertequals(accobj.LastName,'Harrison');
        }
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL;
            insert mycs;
        }       
        ApexPages.currentPage().getParameters().put('id',cs.id); 
        B2C_AccountSearchControllerLtng controller = new B2C_AccountSearchControllerLtng (new ApexPages.StandardController(acc));
        controller.accemail = '';
        controller.accLName = '';        
        controller.accphone= '';
        controller.accpostalcode = '';
        controller.bcity = '';
        controller.accstreet= '';
        controller.matchletters=true;
        controller.getAccounts();
        controller.reset();
        controller.getSearchResultsList();
        controller.getAccountFields();
        controller.selectedAccount();
        controller.selectedAccount360();
        controller.associateAccount();
        controller.getJanrainProducts(accPersonUUID, null);           
        controller.saveAccount();
        test.stopTest();
        }
    }
    
    static TestMethod void getAccountsLtngTest2() {
        Account acc = new Account();
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr)            
        {
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL2;
            insert mycs;
        }    
        List<Account> personAcc = new List<Account>();
        personAcc = B2C_TestDataUtility.getPersonAccountData();
        PageReference accsearch = Page.B2C_Account_Search;
        Test.setCurrentPage(accsearch); 
        test.startTest();
        insert personAcc ;
        List<Id> fixedSearchResults= new List<Id>();        
        for(Account accobj: personAcc){
            fixedSearchResults.add(accobj.Id);
        }
        B2C_AccountSearchControllerLtng controller = new B2C_AccountSearchControllerLtng (new ApexPages.StandardController(acc));
        controller.accFName = 'James';
        controller.accemail = accemail;
        controller.accLName = 'Harrison';
        controller.accphone= accphone;
        controller.accpostalcode = '345';
        controller.bcity = 'Pune';
        controller.accstreet= 'Da dar';
        controller.accnum = '98765';
        controller.matchletters=false;
        controller.getAccounts();
        controller.reset();
        controller.getSearchResultsList();
        controller.getAccountAddressFields();
        controller.createNewAccount();
        controller.account360(accemail,accphone);
        test.stopTest();
        }
    }
    
    static TestMethod void selectedAccountLtng() {
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr)            
        {
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL2;
            insert mycs;
        } 
        Account acc = new Account();
        acc= B2C_TestDataUtility.getPersonAccount();
        PageReference accsearch = Page.B2C_Account_Search;
        Test.setCurrentPage(accsearch); 
        test.startTest();
        acc.PersonEmail = accPersonEmail;
        acc.Phone = '123-45679';
        insert acc;
        
        B2C_AccountSearchControllerLtng controller = new B2C_AccountSearchControllerLtng (new ApexPages.StandardController(acc));
        Test.setCurrentPage(accsearch); 
        controller.selectedAccount();
        controller.accemail = acc.PersonEmail;
        controller.accphone= acc.Phone;
        test.stopTest();
        }
    }
    
    static TestMethod void selectedAccount360Ltng() {
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr)            
        {
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL2;
            insert mycs;
        } 
        Account acc = new Account();
        acc= B2C_TestDataUtility.getPersonAccount();
        PageReference accsearch = Page.B2C_Account_Search;
        Test.setCurrentPage(accsearch); 
        test.startTest();
        acc.PersonEmail = accPersonEmail;
        acc.Phone = '23456790';
        insert acc;
        List<Id> fixedSearchResults= new List<Id>();        
        fixedSearchResults.add(acc.Id);
        B2C_AccountSearchControllerLtng controller = new B2C_AccountSearchControllerLtng (new ApexPages.StandardController(acc));
        Test.setCurrentPage(accsearch); 
        controller.selectedAccount360();
        controller.accemail = acc.PersonEmail;
        controller.accphone= acc.Phone;
        test.stopTest();
        }
    }
    
    static TestMethod void associateAccountLtngTest(){
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr)            
        {
        if(mycs == null) { 
            mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
            mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
            mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
            mycs.B2C_URL__c= b2cJainURL2;
            insert mycs;
        }       
        //////////////////////////////////////////
        Account acc = new Account();
        Case cs = new Case(Origin='Phone', Status='Open', Priority='Medium',No_Info_Account__c = true);
        acc= B2C_TestDataUtility.getPersonAccount();
        PageReference accsearch = Page.B2C_Account_Search;
        Test.setCurrentPage(accsearch);
        test.startTest();
        acc.PersonEmail = accPersonEmail;
        acc.Phone = '12345679';
        insert acc;
        
        insert cs;
        ApexPages.currentPage().getParameters().put('id',cs.id); 
        B2C_AccountSearchControllerLtng controller = new B2C_AccountSearchControllerLtng (new ApexPages.StandardController(acc));
        controller.accountId = acc.id;
        controller.associateAccount();
        controller.accemail = acc.PersonEmail;
        controller.accphone= acc.Phone;
        test.stopTest();
        }
    } 
    
    static TestMethod void associateAccount360TestLtng(){
        User usr = [Select id from User where id=:userinfo.getUserId()];
		System.RunAs(usr)            
        	{
            B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
            if(mycs == null) { 
                mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
                mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
                mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
                mycs.B2C_URL__c= b2cJainURL2;
                insert mycs;
            }
            //////////////////////////////////////////
            Account acc = new Account();
            Product2 productRecord = new Product2(Name=productCode,ProductCode=productCode);
            Case cs = new Case(Origin='Phone', Status='Open', Priority='Medium',No_Info_Account__c = true);
            acc= B2C_TestDataUtility.getPersonAccount();
            PageReference accsearch = Page.B2C_Account_Search;
            Test.setCurrentPage(accsearch);
            test.startTest();
            acc.PersonEmail = accPersonEmail;
            acc.Phone = '09876543223';
            insert acc;
            insert productRecord;
            insert cs;
            ApexPages.currentPage().getParameters().put('id',cs.id); 
            B2C_AccountSearchControllerLtng controller = new B2C_AccountSearchControllerLtng (new ApexPages.StandardController(acc));
            B2C_AccountSearchControllerLtng.B2C_360AccountSearch accSearchWrapper = new B2C_AccountSearchControllerLtng.B2C_360AccountSearch();
            accSearchWrapper.uuid360 = accPersonUUID;
            accSearchWrapper.mobile360 = '1234567890';
            accSearchWrapper.givenname360 ='name';
            accSearchWrapper.LastName360 = 'last';
            accSearchWrapper.gender360 ='Male';
            accSearchWrapper.email360 = email360;
            accSearchWrapper.city360= 'pune';        
            accSearchWrapper.primaryAddress1360 = 'address';
            accSearchWrapper.zip360 = '411057';
            accSearchWrapper.givenname360 ='gvnname';
            accSearchWrapper.state360 = 'maharashtra';
            accSearchWrapper.country360 = 'India';
            controller.search360List.add(accSearchWrapper);
            controller.uuid= accPersonUUID;
            controller.associateAccount360();
            controller.accemail = acc.PersonEmail;
            controller.accphone= acc.Phone;
            controller.getJanrainProducts(accPersonUUID, null);        
            test.stopTest();
            }
    }
    
    static TestMethod void getSaveAccountLtngTest()
    {      
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr)            
        {
            B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
            if(mycs == null) { 
                mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
                mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
                mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
                mycs.B2C_URL__c= b2cJainURL2;
                insert mycs;
            }       
            //////////////////////////////////////////
            Account acc = new Account();
            Case cs = new Case(Origin='Phone', Status='Open', Priority='Medium',No_Info_Account__c = true);
            acc= B2C_TestDataUtility.getPersonAccount();
            PageReference accsearch = Page.B2C_Account_Search;
            Test.setCurrentPage(accsearch);
            test.startTest();
            acc.PersonEmail = accPersonEmail;
            acc.Phone = '1234567234';
            insert acc;
            insert cs;
            ApexPages.currentPage().getParameters().put('id',cs.id); 
            B2C_AccountSearchControllerLtng controller = new B2C_AccountSearchControllerLtng (new ApexPages.StandardController(acc));
            controller.accFName = 'James';
            controller.accLName = 'lates';
            controller.accemail = accemail;
            controller.accphone= '1234567890';
            controller.accpostalcode = '345';
            controller.bcity = 'Pune';
            controller.accstreet= 'Dadar';
            controller.matchletters=True;
            controller.accnum = '98765';
            controller.accountId = acc.id;
            controller.account = acc;
            controller.saveAccount();
            test.stopTest();
        }
    }
    
    static TestMethod void associateAccount360Test_test2Ltng()
    {
        //////////////////////////////
        B2C_JanRainSetting__c  mycs = B2C_JanRainSetting__c.getValues('JanRainSetting'); 
        User usr = [Select id from User where id=:userinfo.getUserId()];
        System.RunAs(usr)            
        {
            if(mycs == null) { 
                mycs = new B2C_JanRainSetting__c(Name= 'JanRainSetting');
                mycs.B2C_ID__c ='a6424v37rky827mn22ht7byaswxw3ns5';
                mycs.B2C_Secret__c='mynnvbjstc4pnymeprv4utgk3vbx34w4';
                mycs.B2C_URL__c= b2cJainURL2;
                insert mycs;
            }       
            //////////////////////////////////////////
            Account acc = new Account();
            Case cs = new Case(Origin='Phone', Status='Open', Priority='Medium',No_Info_Account__c = true);
            acc= B2C_TestDataUtility.getPersonAccount();
            acc.PersonEmail = accPersonEmail;
            acc.Phone = phone;
            PageReference accsearch = Page.B2C_Account_Search;
            Test.setCurrentPage(accsearch);
            test.startTest();
            insert acc;
            List<Id> fixedSearchResults= new List<Id>();        
            
            fixedSearchResults.add(acc.Id);
            Test.setFixedSearchResults(fixedSearchResults);   
            cs.AccountId = acc.Id;
            insert cs;
            ApexPages.currentPage().getParameters().put('id',cs.id); 
            B2C_AccountSearchControllerLtng controller = new B2C_AccountSearchControllerLtng (new ApexPages.StandardController(acc));
            controller.getAccounts();
            controller.uuid= '1b9f67c1-9b06-4d55-8e07-3b44937f4d7g';
            controller.associateAccount360();
            controller.accemail = accPersonEmail; 
            controller.accphone= phone; 
            test.stopTest();
        }
    }
@isTest
static void testWarrantyInMonths_Null() {
    User usr = [Select id from User where id=:userinfo.getUserId()];        
    System.RunAs(usr){
    B2C_JanRainSetting__c setting = new B2C_JanRainSetting__c(
        Name = 'JanRainSetting', B2C_ID__c = 'id', B2C_Secret__c = 'secret', B2C_URL__c = 'https://test.com'
    );
    insert setting;
    Case cs = new Case(Status = 'New', Origin = 'Web');
    insert cs;
    ApexPages.currentPage().getParameters().put('id', cs.Id);

    B2C_AccountSearchController controller = new B2C_AccountSearchController(new ApexPages.StandardController(new Account()));
    B2C_AccountSearchController.B2C_360AccountSearch search360 = new B2C_AccountSearchController.B2C_360AccountSearch();
    search360.uuid360 = TEST_UUID; // UUID from hardcoded JSON
    controller.search360List.add(search360);

    Test.startTest();
    controller.getJanrainProducts(TEST_UUID, null);
    Test.stopTest();

    // The value will be null because the JSON has warrantyInMonths:null
    System.assertEquals(null, controller.consumerProductsList[0].warrantyInMonths, 'warrantyInMonths should be null as per test JSON');
    }}
  @isTest
static void testInvalidEmailFormat() {
    User usr = [Select id from User where id=:userinfo.getUserId()];        
    System.RunAs(usr){
    B2C_JanRainSetting__c setting = new B2C_JanRainSetting__c(
        Name = 'JanRainSetting',
        B2C_ID__c = 'testId',
        B2C_Secret__c = 'testSecret',
        B2C_URL__c = TEST_URL
    );
    insert setting;

    Case cs = new Case(Status = 'New', Origin = 'Web');
    insert cs;
    ApexPages.currentPage().getParameters().put('id', cs.Id);

    // Initialize controller
    B2C_AccountSearchController controller = new B2C_AccountSearchController(new ApexPages.StandardController(new Account()));
    
    // Set invalid email
    controller.accemail = 'invalid-email'; // Missing @ and domain
    controller.accphone = ''; // Leave phone empty

    Test.startTest();
    controller.getAccounts();
    Test.stopTest();

    // Assertions
    System.assert(controller.errorFlag, 'Error flag should be true for invalid email');
    System.assert(controller.messageString.contains('Please enter a valid Email'), 'Expected email validation error message');
    }}
@isTest
static void testAssociateAccount_EmailUUIDMapBranch() {
	User usr = [Select id from User where id=:userinfo.getUserId()];        
    System.RunAs(usr){
    B2C_JanRainSetting__c setting = new B2C_JanRainSetting__c(
        Name = 'JanRainSetting',
        B2C_ID__c = 'testId',
        B2C_Secret__c = 'testSecret',
        B2C_URL__c = TEST_URL
    );
    insert setting;

    // Create test Account with known email
    Id personAccountRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
    Account acc = new Account(
        FirstName = 'Test',
        LastName = 'User',
        PersonEmail = 'coverme@test.com',
        RecordTypeId = personAccountRT
    );
    insert acc;

    // Create test case
    Case cs = new Case(Origin='Phone', Status='Open', Priority='Medium', No_Info_Account__c = true);
    insert cs;
    ApexPages.currentPage().getParameters().put('id', cs.Id);

    // Initialize controller and set up accEmailUUIDMap
    B2C_AccountSearchController controller = new B2C_AccountSearchController(new ApexPages.StandardController(acc));
    controller.accountId = acc.Id;
    controller.accEmailUUIDMap = new Map<String, String>{'coverme@test.com' => 'uuid-branch-test'};

    Test.startTest();
    PageReference result = controller.associateAccount();
    Test.stopTest();

    // Assert Account's UUID__c is updated
    Account updatedAcc = [SELECT UUID__c FROM Account WHERE Id = :acc.Id];
    System.assertEquals('uuid-branch-test', updatedAcc.UUID__c, 'UUID__c should be updated from accEmailUUIDMap');
    System.assertNotEquals(null, result, 'Should return a PageReference');
    }}
@isTest
static void testAssociateAccount_CaseUpdateBlock() {
	User usr = [Select id from User where id=:userinfo.getUserId()];        
    System.RunAs(usr){
    B2C_JanRainSetting__c setting = new B2C_JanRainSetting__c(
        Name = 'JanRainSetting',
        B2C_ID__c = 'testId',
        B2C_Secret__c = 'testSecret',
        B2C_URL__c = TEST_URL
    );
    insert setting;

    // Create test Account WITHOUT UUID and not in accEmailUUIDMap
    Id personAccountRT = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
    Account acc = new Account(
        FirstName = 'Test',
        LastName = 'User',
        PersonEmail = 'notmapped@test.com',
        RecordTypeId = personAccountRT
    );
    insert acc;

    // Create test Case
    Case cs = new Case(Origin='Phone', Status='Open', Priority='Medium', No_Info_Account__c=true);
    insert cs;
    ApexPages.currentPage().getParameters().put('id', cs.Id);

    // Initialize controller (no accEmailUUIDMap entry for this email)
    B2C_AccountSearchController controller = new B2C_AccountSearchController(new ApexPages.StandardController(acc));
    controller.accountId = acc.Id;

    Test.startTest();
    PageReference result = controller.associateAccount();
    Test.stopTest();

    // Assert the case is now linked to the account and No_Info_Account__c is false
    Case updatedCase = [SELECT AccountId, No_Info_Account__c, ContactId FROM Case WHERE Id = :cs.Id];
    System.assertEquals(acc.Id, updatedCase.AccountId, 'Case should be linked to account');
    System.assertEquals(false, updatedCase.No_Info_Account__c, 'No_Info_Account__c should be set to false');
    System.assertNotEquals(null, result, 'Should return a PageReference');
    }}
@isTest
static void testAccount360_HttpCalloutLine() {
    User usr = [Select id from User where id=:userinfo.getUserId()];        
    System.RunAs(usr){
    B2C_JanRainSetting__c setting = new B2C_JanRainSetting__c(
        Name = 'JanRainSetting', 
        B2C_ID__c = 'testId', 
        B2C_Secret__c = 'testSecret', 
        B2C_URL__c = TEST_URL
    );
    insert setting;

    // Insert a Case
    Case cs = new Case(Status = 'New');
    insert cs;
    ApexPages.currentPage().getParameters().put('id', cs.Id);

    // Mock HTTP response (simple, valid JSON)
    Test.setMock(HttpCalloutMock.class, new B2C_MockHttpResponseGenerator(200, 
        '{"result_count":1,"results":[{"email":"test@example.com","uuid":"test-uuid"}]}'
    ));

    B2C_AccountSearchController controller = new B2C_AccountSearchController(new ApexPages.StandardController(new Account()));

    Test.startTest();
    controller.account360('test@example.com', '1234567890');
    Test.stopTest();

    }}
@isTest
static void testConsumerProductsFieldsAssignment() {
    User usr = [Select id from User where id=:userinfo.getUserId()];        
    System.RunAs(usr){
    B2C_JanRainSetting__c setting = new B2C_JanRainSetting__c(
        Name = 'JanRainSetting',
        B2C_ID__c = 'testId',
        B2C_Secret__c = 'testSecret',
        B2C_URL__c = TEST_URL
    );
    insert setting;

    Case cs = new Case(Status = 'New');
    insert cs;
    ApexPages.currentPage().getParameters().put('id', cs.Id);

    B2C_AccountSearchController controller = new B2C_AccountSearchController(new ApexPages.StandardController(new Account()));
    B2C_AccountSearchController.B2C_360AccountSearch search360 = new B2C_AccountSearchController.B2C_360AccountSearch();
    search360.uuid360 = TEST_UUID; // Matches controller's test JSON
    search360.email360 = 'test@example.com';
    search360.givenname360 = 'Test';
    search360.LastName360 = 'User';
    controller.search360List.add(search360);

    Test.startTest();
    controller.getJanrainProducts(TEST_UUID, null);
    Test.stopTest();

    System.assert(!controller.consumerProductsList.isEmpty(), 'consumerProductsList should not be empty');
    
    B2C_AccountSearchController.B2C_ConsumerProducts firstProduct = controller.consumerProductsList[0];
    
    System.assertEquals(TEST_PRODCODE, firstProduct.deviceName, 'deviceName mismatch');
    System.assertEquals('58PFL9956H_12_GB_CONSUMER', firstProduct.productId, 'productId mismatch');
    System.assertEquals(TEST_PRODCODE, firstProduct.productModelNumber, 'productModelNumber mismatch');
}
}
@isTest
static void testAccphoneWithoutDashAssignment() {
	 User usr = [Select id from User where id=:userinfo.getUserId()];        
    System.RunAs(usr){
    B2C_JanRainSetting__c setting = new B2C_JanRainSetting__c(
        Name = 'JanRainSetting',
        B2C_ID__c = 'testId',
        B2C_Secret__c = 'testSecret',
        B2C_URL__c = TEST_URL,
        B2C_JanrainURLProductData__c = 'https://test.janrain.com/products',
        B2C_JanrainTimeout__c = '30'
    );
    insert setting;

    Account acc = new Account(
        LastName = 'Test',
        Phone = '1234567890',
        RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId()
    );
    insert acc;

    // Mock SOSL results
    Test.setFixedSearchResults(new List<Id>{acc.Id});

    B2C_AccountSearchController controller = new B2C_AccountSearchController(new ApexPages.StandardController(new Account()));
    controller.accphone = '1234567890'; // No dashes

    Test.startTest();
    controller.getAccounts();
    Test.stopTest();

    System.assert(controller.searchAccountSet.size() > 0, 'Should find account by phone without dashes');
}
}





}