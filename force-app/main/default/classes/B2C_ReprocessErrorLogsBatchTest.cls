/*****
ClassName:     B2C_ReprocessErrorLogsBatchTest 
Description:   This class is written for test coverage on B2C_ReprocessErrorLogsBatch class
Author:        Ajay Chandraferi
Last Modified: 06th Jan 2016
*****/


@isTest
public class B2C_ReprocessErrorLogsBatchTest {
    public static testMethod void testgetCaseRecords()
    {
        Map<String,ID> profiles = new Map<String,ID>();
        List<Profile> prof = [select Id, name from Profile where name = 'Integration Agent'];
          for(Profile p : prof){
             profiles.put(p.name, p.id);
          }
         User integrationagentUsr = new User(alias = 'stand',
          email='integrationagentUser@testorg.com',
          emailencodingkey='UTF-8',
          lastname='Testing02', languagelocalekey='en_US',
          localesidkey='en_US',
          profileid = profiles.get('Integration Agent'),
          timezonesidkey='America/Los_Angeles',
          username='integrationagentUser02@testorg.com');
        
        insert integrationagentUsr;
        TokenizationSettings__c ts = new TokenizationSettings__c();
        ts.Name = 'Param';
        ts.CheckToken__c = true;
        ts.FieldForLocalization__c = 'DFGLocal__c';
        ts.NameForLocalization__c = '';
        ts.isLocalize__c = true;
        ts.SignLocalization__c = 'Ru';
        ts.NameForTransaction__c = 'MailingCountry';
        ts.isTokenization__c = false;
        ts.FieldForLocalizationLead__c = 'Ru';
        ts.NameForLocalizationLead__c = 'MailingCountry';
        ts.FieldForLocalizationAcc__c = 'Ru';
        ts.NameForLocalizationAccount__c = 'MailingCountry';
        ts.NameForTransaction__c = 'phone';
        insert ts;
        
    
    system.runas(integrationagentUsr){
        
        
        Test.StartTest();
        //Creating Account    
        List <Account> accounts = new List <Account>();
        Account acc = new Account();
        acc.Name = 'TestAcc';
        acc.Type ='Workshop';
        accounts.add(acc);
        insert accounts;
        
        //Creating Contact
        Contact contact = new Contact();
        contact.FirstName='$TestName$';
        contact.LastName = '$LastName$';
        contact.AccountId = accounts[0].id;
        contact.put(ts.FieldForLocalization__c, 'Ru'); 
        contact.phone = '1234';      
        insert contact;
        
        //Creating Product    
        Product2 ps = new Product2();
        ps.ProductCode='Test product';
        ps.Name  ='In test class';
        insert ps;
        
        //Creating Asset    
        Asset ast = new Asset();
        ast.AccountId = accounts[0].id;
        ast.Product2Id = ps.id;
        ast.Price = 300;
        ast.Status = 'Purchased';
        ast.Description = 'Allocated Spaces';
        ast.Name = 'Membership Inclusive Training';
        insert ast;
            
        //Creating Cases    
        List<Case> lstcase = new List<Case>();
        Case    cs1 =new Case();
        cs1.Account =accounts[0];
        cs1.Accountid=accounts[0].id;   
        cs1.Work_Order_Type__c ='Repair';
        cs1.Workshop__c = accounts[0].id;
        cs1.Contact=contact;
        cs1.AssetId=ast.id;
        cs1.External_Work_Order_Number__c ='test1001';
        
        Case    cs2 =new Case();
        cs2.Account =accounts[0];
        cs2.Accountid=accounts[0].id;   
        cs2.Work_Order_Type__c ='Repair';
        cs2.Workshop__c = accounts[0].id;
        cs2.Contact=contact;
        cs2.AssetId=ast.id;
        
        lstcase.add(cs1);
        lstcase.add(cs2);
                
        insert lstcase;
        
        List<Case> lstCases =  [Select id, CaseNumber, External_Work_Order_Number__c from Case where id in:lstcase];        
        //Creating Error log    
        List<Error_Log__c> lstErrorlogc = new List<Error_Log__c>();
        Error_Log__c errorlog1 = new Error_Log__c ();
        errorlog1.Error_Description__c ='#1-System.DmlException: Update failed. First exception on row 0 with id 001w000001Jr0yeAAB; first error: UNABLE_TO_LOCK_ROW, unable to obtain exclusive access to this record: []';
        errorlog1.Direction__c='Inbound';
        errorlog1.Country_Code__c ='NL';
        errorlog1.Error_Status__c ='New';
        errorlog1.External_Status__c='141 - Order closed';
        errorlog1.Internal_ID__c =lstCases[1].CaseNumber;
        errorlog1.Message_Body__c ='WorkOrderWrapperObject:[apex_schema_type_info=(http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, false, false), billingDataCurrency=null, billingDataCurrency_type_info=(billingDataCurrency, http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, null,';
        errorlog1.Operation_Type__c ='ORU';
        errorlog1.Source__c = 'E-care';
        
        Error_Log__c errorlog2 = new Error_Log__c ();
        errorlog2.Error_Description__c ='#2-System.DmlException: Update failed. First exception on row 0 with id 001w000001Jr0yeAAB; first error: UNABLE_TO_LOCK_ROW, unable to obtain exclusive access to this record: []';
        errorlog2.Direction__c='Inbound';
        errorlog2.Country_Code__c ='NL';
        errorlog2.Error_Status__c ='New';
        errorlog2.External_Status__c='141 - Order closed';
        errorlog2.External_ID__c =lstCases[0].External_Work_Order_Number__c ;
        errorlog2.Message_Body__c ='WorkOrderWrapperObject:[apex_schema_type_info=(http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, false, false), billingDataCurrency=null, billingDataCurrency_type_info=(billingDataCurrency, http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, null,';
        errorlog2.Operation_Type__c ='ORU';
        errorlog2.Source__c = 'E-care';
            
        Error_Log__c errorlog3 = new Error_Log__c ();
        errorlog3.Error_Description__c ='#3-System.DmlException: Update failed. First exception on row 0 with id 001w000001Jr0yeAAB; first error: UNABLE_TO_LOCK_ROW, unable to obtain exclusive access to this record: []';
        errorlog3.Direction__c='Inbound';
        errorlog3.Country_Code__c ='NL';
        errorlog3.Error_Status__c ='New';
        errorlog3.External_Status__c='141 - Order closed';
        errorlog3.External_ID__c =lstCases[0].External_Work_Order_Number__c ;
        errorlog3.Internal_ID__c =lstCases[0].CaseNumber;
        errorlog3.Message_Body__c ='WorkOrderWrapperObject:[apex_schema_type_info=(http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, false, false), billingDataCurrency=null, billingDataCurrency_type_info=(billingDataCurrency, http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, null,';
        errorlog3.Operation_Type__c ='ORU';
        errorlog3.Source__c = 'E-care'; 
            
        Error_Log__c errorlog4 = new Error_Log__c ();
        errorlog4.Error_Description__c ='#4-System.DmlException: Update failed. First exception on row 0 with id 001w000001Jr0yeAAB; first error: UNABLE_TO_LOCK_ROW, unable to obtain exclusive access to this record: []';
        errorlog4.Direction__c='Inbound';
        errorlog4.Country_Code__c ='NL';
        errorlog4.Error_Status__c ='New';
        errorlog4.External_Status__c='141 - Order closed';
        errorlog4.External_ID__c ='hn394838';
        errorlog4.Message_Body__c ='WorkOrderWrapperObject:[apex_schema_type_info=(http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, false, false), billingDataCurrency=null, billingDataCurrency_type_info=(billingDataCurrency, http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, null,';
        errorlog4.Operation_Type__c ='ORU';
        errorlog4.Source__c = 'E-care';
            
        Error_Log__c errorlog5 = new Error_Log__c ();
        errorlog5.Error_Description__c ='#5-System.DmlException: Update failed. First exception on row 0 with id 001w000001Jr0yeAAB; first error: UNABLE_TO_LOCK_ROW, unable to obtain exclusive access to this record: []';
        errorlog5.Direction__c='Inbound';
        errorlog5.Country_Code__c ='NL';
        errorlog5.Error_Status__c ='New';
        errorlog5.External_Status__c='141 - Order closed';
        errorlog5.Internal_ID__c =lstCases[1].CaseNumber;
        errorlog5.Message_Body__c ='WorkOrderWrapperObject:[apex_schema_type_info=(http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, false, false), billingDataCurrency=null, billingDataCurrency_type_info=(billingDataCurrency, http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, null,';
        errorlog5.Operation_Type__c ='ORU';
        errorlog5.Source__c = 'E-care';
        
        Error_Log__c errorlog6 = new Error_Log__c ();
        errorlog6.Error_Description__c ='#6-System.DmlException: Update failed. First exception on row 0 with id 001w000001Jr0yeAAB; first error: UNABLE_TO_LOCK_ROW, unable to obtain exclusive access to this record: []';
        errorlog6.Direction__c='Inbound';
        errorlog6.Country_Code__c ='NL';
        errorlog6.Error_Status__c ='New';
        errorlog6.External_Status__c='141 - Order closed';
        errorlog6.External_ID__c =lstCases[0].External_Work_Order_Number__c;
        errorlog6.Message_Body__c ='WorkOrderWrapperObject:[apex_schema_type_info=(http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, false, false), billingDataCurrency=null, billingDataCurrency_type_info=(billingDataCurrency, http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, null,';
        errorlog6.Operation_Type__c ='ORU';
        errorlog6.Source__c = 'E-care';
            
        lstErrorlogc.add(errorlog1); 
        lstErrorlogc.add(errorlog2); 
        lstErrorlogc.add(errorlog3);    
        lstErrorlogc.add(errorlog4);
        lstErrorlogc.add(errorlog5);  
        lstErrorlogc.add(errorlog6);
        insert lstErrorlogc; 
        
        
        B2C_ReprocessErrorLogsBatch batch = new B2C_ReprocessErrorLogsBatch();
        ID batchprocessid = Database.executeBatch(batch);
        
        Test.stopTest();
            
        //Assert Checks
        for(Error_Log__c updatedCaseRecord :[Select id,Error_Status__c from Error_Log__c where id in:lstErrorlogc]){
            if(updatedCaseRecord.id == errorlog4.id){
               System.assertEquals('New', updatedCaseRecord.Error_Status__c); 
            }
            else{
               System.assertEquals('Closed', updatedCaseRecord.Error_Status__c); 
            }
        }
        for(Case updatedCase :[Select id,Work_Order_Status_Consumer__c from Case where id in:lstcase]){
            System.assertEquals('Order closed', updatedCase.Work_Order_Status_Consumer__c); 
        }
        
    }       
    }
    
    public static testMethod void testRunAsAdmin()
    {
        Map<String,ID> profiles = new Map<String,ID>();
       
        TokenizationSettings__c ts = new TokenizationSettings__c();
        ts.Name = 'Param';
        ts.CheckToken__c = true;
        ts.FieldForLocalization__c = 'DFGLocal__c';
        ts.NameForLocalization__c = '';
        ts.isLocalize__c = true;
        ts.SignLocalization__c = 'Ru';
        ts.NameForTransaction__c = 'MailingCountry';
        ts.isTokenization__c = false;
        ts.FieldForLocalizationLead__c = 'Ru';
        ts.NameForLocalizationLead__c = 'MailingCountry';
        ts.FieldForLocalizationAcc__c = 'Ru';
        ts.NameForLocalizationAccount__c = 'MailingCountry';
        ts.NameForTransaction__c = 'phone';
        insert ts;
                
        Test.StartTest();
        //Creating Account    
        List <Account> accounts = new List <Account>();
        Account acc = new Account();
        acc.Name = 'TestAcc';
        acc.Type ='Workshop';
        accounts.add(acc);
        insert accounts;
        
        //Creating Contact
        Contact contact = new Contact();
        contact.FirstName='$TestName$';
        contact.LastName = '$LastName$';
        contact.AccountId = accounts[0].id;
        contact.put(ts.FieldForLocalization__c, 'Ru'); 
        contact.phone = '1234';      
        insert contact;
        
        //Creating Product    
        Product2 ps = new Product2();
        ps.ProductCode='Test product';
        ps.Name  ='In test class';
        insert ps;
        
        //Creating Asset    
        Asset ast = new Asset();
        ast.AccountId = accounts[0].id;
        ast.Product2Id = ps.id;
        ast.Price = 300;
        ast.Status = 'Purchased';
        ast.Description = 'Allocated Spaces';
        ast.Name = 'Membership Inclusive Training';
        insert ast;
            
        //Creating Cases    
        Case    cs1 =new Case();
        cs1.Account =accounts[0];
        cs1.Accountid=accounts[0].id;   
        cs1.Work_Order_Type__c ='Repair';
        cs1.Workshop__c = accounts[0].id;
        cs1.Contact=contact;
        cs1.AssetId=ast.id;
        cs1.External_Work_Order_Number__c ='test1001';
        
       
                
        insert cs1;
        
        List<Case> lstCases =  [Select id, CaseNumber, External_Work_Order_Number__c from Case where id =:cs1.id];        
        //Creating Error log    
        List<Error_Log__c> lstErrorlogc = new List<Error_Log__c>();
        Error_Log__c errorlog1 = new Error_Log__c ();
        errorlog1.Error_Description__c ='#1-System.DmlException: Update failed. First exception on row 0 with id 001w000001Jr0yeAAB; first error: UNABLE_TO_LOCK_ROW, unable to obtain exclusive access to this record: []';
        errorlog1.Direction__c='Inbound';
        errorlog1.Country_Code__c ='NL';
        errorlog1.Error_Status__c ='New';
        errorlog1.External_Status__c='141 - Order closed';
        errorlog1.Internal_ID__c =lstCases[0].CaseNumber;
        errorlog1.Message_Body__c ='WorkOrderWrapperObject:[apex_schema_type_info=(http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, false, false), billingDataCurrency=null, billingDataCurrency_type_info=(billingDataCurrency, http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, null,';
        errorlog1.Operation_Type__c ='ORU';
        errorlog1.Source__c = 'E-care';
        
       
        Error_Log__c errorlog3 = new Error_Log__c ();
        errorlog3.Error_Description__c ='#3-System.DmlException: Update failed. First exception on row 0 with id 001w000001Jr0yeAAB; first error: UNABLE_TO_LOCK_ROW, unable to obtain exclusive access to this record: []';
        errorlog3.Direction__c='Inbound';
        errorlog3.Country_Code__c ='NL';
        errorlog3.Error_Status__c ='New';
        errorlog3.External_Status__c='141 - Order closed';
        errorlog3.External_ID__c =lstCases[0].External_Work_Order_Number__c ;
        errorlog3.Internal_ID__c =lstCases[0].CaseNumber;
        errorlog3.Message_Body__c ='WorkOrderWrapperObject:[apex_schema_type_info=(http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, false, false), billingDataCurrency=null, billingDataCurrency_type_info=(billingDataCurrency, http://XC3_RepairOrder2Shops_MM/XC3_RepairOrders2Shops, null,';
        errorlog3.Operation_Type__c ='ORU';
        errorlog3.Source__c = 'E-care'; 
            
       
        
            
        lstErrorlogc.add(errorlog1);
        lstErrorlogc.add(errorlog3); 
        insert lstErrorlogc; 
        
        
        B2C_ReprocessErrorLogsBatch batch = new B2C_ReprocessErrorLogsBatch();
        ID batchprocessid = Database.executeBatch(batch);
        
        Test.stopTest();
            
             
    }
    public static testMethod void testScheduleBatch()
    {
        Test.StartTest();
        B2C_ReprocessErrorLogsBatch batch = new B2C_ReprocessErrorLogsBatch();
        ID schId = system.schedule('TesTJobs'+System.now(), '0 0 0 1 4 ?', batch);
        Test.stopTest();
        System.assertNotEquals(null, schId);                     
    }

}