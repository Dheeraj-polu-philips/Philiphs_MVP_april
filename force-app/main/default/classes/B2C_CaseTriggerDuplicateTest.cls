/**
@Classname :       B2C_CaseTriggerDuplicateTest
@Description :     This test class is a duplicate of B2C_CaseTriggerTest written to cover the new logic of trigger framework logic B2C_CaseTrigger. 
@Author:           Vishal Kashyap
@Last Modified:    5/28/2013
@Last Modified History:      
    22/08/2019 : Rahul - Test Class update for B2C_CaseAssetSerial class 
    14/07/2022 : Dheeraj - Added Test method (updateShipToTest) for Case Field: Ship To - Auto Population 

**/

@isTest(SeeAllData=false)
public class B2C_CaseTriggerDuplicateTest{
    
    /**
@Description: Covers BeforeUpdate/BeforeInsert/AfterUpdate/AfterInsert/BeforeDelete/AfterDelete trigger.
@Param :      Void.
@Return:      Void.
**/
  /**  @isTest
    static void invokeBeforeUpdate() {
        
        List<Case> caseToUpdateList = new List<Case>();
        List<Case> assetToUpdateList = new List<Case>();
        Id caseKMRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByName().get('KM Feedback').getRecordTypeId();
        Id caseB2BPartnerRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByName().get('B2B Partners').getRecordTypeId();
        caseToUpdateList = B2C_TestDataUtility.getCaseData();
        test.startTest();        
        insert caseToUpdateList;
        //B2C_CaseAssetSerial.checkForBlankUpdate(caseToUpdateList);
        caseToUpdateList[1].RecordTypeId = caseB2BPartnerRecordTypeId;
        update caseToUpdateList;
        caseToUpdateList[0].RecordTypeId = caseKMRecordTypeId;
        caseToUpdateList[0].Transaction_Type__c = 'Request Replacement';
        //caseToUpdateList[0].Current_Asset_1__c = 
        caseToUpdateList[1].Transaction_Type__c ='Request Return';
        //caseToUpdateList[1].Current_Asset_1__c = 
        update caseToUpdateList;
        delete caseToUpdateList;
        test.stopTest();
    }
    **/
    /**
@Description: Test method for caseAssetSerial.
@Param :      Void.
@Return:      NA.
**/
    @isTest
    static void caseAssetSerialTest(){
        B2C_CaseTriggerHandler.runTestCode = true;
        //Locale__c loc = [SELECT ID, NAME FROM Locale__c WHERE NAME ='en_US'];
        Locale__c loc = new Locale__c();
        loc.Name='en_US1';
        insert loc;
        Master_Product__c masterProdobj = B2C_TestDatafactoryClass.createmasterProd(true);
        //Product2 prod = new Product2(Medical_Device__c=true,Name ='Test Prod',ProductCode ='test0006',Product_Country__c ='India',LocaleId__c=loc.Id);
        //insert masterProd; 
        Product2 prod1 = B2C_TestDatafactoryClass.createProd(true,masterProdobj.id);
        //insert prod1;
        Account acc = B2C_TestDatafactoryClass.createAccount(true);
        //insert acc;
        Account acc1=[Select id,Name from Account where Id=:acc.id];
        system.assertEquals(acc1.Name,'Onkar11 Raj','Account name matched');
        Asset ast = B2C_TestDatafactoryClass.createAsset(true,acc.id,prod1.id);
        //insert ast;
        // record type 
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        //Case cas = new Case(Subject='Test Cse', Serial_Number_Reason_For_Blank__c = 'Not applicable (NA)', MDReason__c = 'PCKG: Packaging related issue',Status='New',Origin='Email',assetId = ast.Id,recordtypeId=caseProdRecordTypeId);
        Case cas=B2C_TestDatafactoryClass.createCase(true,acc.id,ast.id);
        List<case> casLst = new List<case>();
        casLst.add(cas);
        insert casLst;
        Set<id> astSet = new Set<id>();
        astSet.add(ast.Id);
        //insert astSet;
        test.startTest();
        B2C_CaseAssetSerial.checkForBlank(casLst);
        B2C_UpdateCaseSerial.updateSerial(astSet);
         B2C_CaseAssetSerial.checkForBlankUpdate(casLst);
        test.stopTest();
    }
    @isTest
    static void test_submitReplacementOrder()
    {
        B2C_CaseTriggerHandler.runTestCode = true;
       // Locale__c loc = [SELECT ID, NAME FROM Locale__c WHERE NAME ='en_US'];
         Locale__c loc = new Locale__c();
        loc.Name='en_US3';
        insert loc;
        Master_Product__c masterProd = new Master_Product__c(IsMedicalDevice__c=true,Name ='Test Master Prod');
        //Product2 prod = new Product2(Medical_Device__c=true,Name ='Test Prod',ProductCode ='test0006',Product_Country__c ='India',LocaleId__c=loc.Id);
        insert masterProd; 
        Product2 prod1 = new Product2(Medical_Device__c=true,ProductId__c=masterProd.Id,Name ='Test Prood1',ProductCode ='te6876',LocaleId__c=loc.Id,Product_Country__c ='India',zqu__SKU__c='XYSK');
        insert prod1;
        Account acc = new Account(name ='Test Acc');
        insert acc;
        Asset ast = new Asset(Name='Test',AccountId = acc.Id,product2Id=prod1.Id, SerialNumber = NULL);
        insert ast;
        Account acc1 = B2C_TestDatafactoryClass.createAccount2(true);
        
        /*new Account(name ='Test Acc');
        acc1.RecordTypeId=Schema.SObjectType.Account.getRecordTypeInfosByName().get('Business Account').getRecordTypeId();
        acc1.Type='Workshop';
        acc1.Inactive__c=false;
        insert acc1;*/
        // record type 
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        Case cas = new Case(Subject='Test Cse',Replacement_Order_Status__c='000 - Order Created'  ,Work_Order_Status__c='111 - Order created partly' ,Serial_Number_Reason_For_Blank__c = 'Not applicable (NA)', MDReason__c = 'PCKG: Packaging related issue',Status='New',Origin='Email',assetId = ast.Id,recordtypeId=caseProdRecordTypeId);
        //B2C_CaseOrderServiceClass controller = new B2C_CaseOrderServiceClass();
         List<case> casLst = new List<case>();
        Set<Id> casSet = new Set<Id>();
        casLst.add(cas);
        casSet.add(cas.Id);
        system.debug('casSet-->'+casSet);
        Case cas2 = B2C_TestDatafactoryClass.createCase2(true,acc1.id,ast.id,prod1.id);
        List<Case> testCaseList = new List<Case>();
        testCaseList.add(cas2);
        //insert cas2;
        /*new Case(Subject='Test Cse',
                            Replacement_Order_Status__c='000 - Order Created',
                            Work_Order_Status__c='111 - Order created partly',
                            Serial_Number_Reason_For_Blank__c = 'Not applicable (NA)', 
                            MDReason__c = 'PCKG: Packaging related issue',
                            Status='New',
                            Origin='Email',
                            assetId = ast.Id,
                            RO_Sales_Info__c='Sales Info',
                            Exchange_By_Model__c=prod1.Id,
                            Work_Order_Warranty__c='In Warranty',
                            Workshop__c=acc1.Id,
                            Work_Order_Type__c='Repair',
                            AccountId=acc.Id,
                            recordtypeId=caseProdRecordTypeId);
        
        */
        
         Case cas1 = B2C_TestDatafactoryClass.createCase1(true,acc1.id,ast.id,prod1.id);
         //insert cas1;
         testCaseList.add(cas1);
         /*new Case(Subject='Test Cse',
                            Replacement_Order_Status__c='000 - Order Created',
                            Work_Order_Status__c='111 - Order created partly',
                            Serial_Number_Reason_For_Blank__c = 'Not applicable (NA)', 
                            MDReason__c = 'PCKG: Packaging related issue',
                            Status='New',
                            Origin='Email',
                            assetId = ast.Id,
                            RO_Sales_Info__c='Sales Info',
                            Exchange_By_Model__c=prod1.Id,
                            Work_Order_Type__c='Repair',
                            Work_Order_Warranty__c='Out of Warranty',
                            Workshop__c=acc1.Id,
                            AccountId=acc.Id,
                            recordtypeId=caseProdRecordTypeId);
        
        */

//Custom Setting
        /* B2C_CountrySettings__c cSetting = new B2C_CountrySettings__c();
        cSetting.Name='INTEst';
        cSetting.Order_Interface__c='SAP PIL';
        cSetting.InWarranty_OrderType__c='YBFF';
        cSetting.Conditions_InWarranty__c='|||002||';
        cSetting.InWarranty_StorageLocation__c='SERV';
        cSetting.InWarranty_OTC_Number__c='0000000212';
        insert cSetting;*/
        
        //Custom Setting
        B2C_CountrySettings__c cSetting1 = B2C_TestDatafactoryClass.createCSetting1(true);
        /*cSetting1.Name='BR1';
        cSetting1.Order_Interface__c='SAP PIL';
        cSetting1.OutOfWarranty_orderType__c='YBFF';
        cSetting1.Conditions_OutOfWarranty__c='ZCIP|BAVI|';
        cSetting1.Conditions_InWarranty__c='|||002||';
        cSetting1.Automated_Repl_Order__c='N';
        cSetting1.Default_Currency__c='BRL';
        cSetting1.InWarranty_OrderType__c='YBFF';
        cSetting1.InWarranty_StorageLocation__c='SERV';
        cSetting1.OutOfWarranty_StorageLocation__c='SERV';
        cSetting1.OutOfWarranty_orderType__c='YAOR';
        cSetting1.InWarranty_OTC_Number__c='0000000212';
        cSetting1.OutOfWarranty_OTC_Number__c='0000000213';
        cSetting1.Chat_Transcript_Email_Template__c='test';
        insert cSetting1;  
        */
        
       /* B2C_CountrySettings__c cSetting2 = new B2C_CountrySettings__c();
        cSetting2.Name='NewTEst';
        cSetting2.Order_Interface__c='Test';
        cSetting2.OutOfWarranty_orderType__c='BFF';
        cSetting2.Conditions_OutOfWarranty__c='ZCIP|BAVI|';
        cSetting2.OutOfWarranty_StorageLocation__c='SERV';
        cSetting2.OutOfWarranty_OTC_Number__c='00000002133';
        cSetting2.OutOfWarranty_orderType__c='oofwa';
        insert cSetting2; */
        
        Test.startTest();   
        insert testCaseList;
        List<Case> caseObjList =B2C_CaseDAO.getWorkOrderCase(casSet);
        //B2C_CaseOrderServiceClass controller = new B2C_CaseOrderServiceClass();
       
         B2C_CaseOrderServiceClass.submitRefundOrder(cas.Id);
       
         B2C_CaseOrderServiceClass.updateReplacementOrderStatus(casLst);
         B2C_SubmitReplacement.updateReplacementOrderStatus(casLst);
         B2C_SubmitReplacement.submitReplacementOrder(cas.Id);
        B2C_SubmitReplacement.submitRefundOrder(cas.Id);
        B2C_SubmitReplacement.getFieldsval(cas.Id);
        B2C_SubmitReplacement.sendReplacementOrderRequest(cas.Id);
        
         //B2C_SubmitReplacement.sendReplacementOrderRequest(cas2.Id);
         B2C_SubmitReplacement.sendReplacementOrderRequest(testCaseList[0].Id);
         //B2C_SubmitReplacement.sendReplacementOrderRequest(cas1.Id);
         B2C_SubmitReplacement.sendReplacementOrderRequest(testCaseList[1].Id);
        Test.stopTest();
       
        B2C_CaseOrderServiceClass.submitReplacementOrder(cas.Id);
    }
     static TestMethod void test_submitRefundOrder()
    {
        B2C_CaseTriggerHandler.runTestCode = true;
        //Locale__c loc = [SELECT ID, NAME FROM Locale__c WHERE NAME ='en_US'];
         Locale__c loc = new Locale__c();
        loc.Name='en_US4';
        insert loc;
        Master_Product__c masterProd = new Master_Product__c(IsMedicalDevice__c=true,Name ='Test Master Prod');
        //Product2 prod = new Product2(Medical_Device__c=true,Name ='Test Prod',ProductCode ='test0006',Product_Country__c ='India',LocaleId__c=loc.Id);
        insert masterProd; 
        
        Product2 prod1 = new Product2(Medical_Device__c=true,ProductId__c=masterProd.Id,Name ='Test Prood1',ProductCode ='te6876',LocaleId__c=loc.Id,Product_Country__c ='India',zqu__SKU__c='XYSK');
        insert prod1;
        
        Account acc = new Account(name ='Test Acc');
        insert acc;
        
        Asset ast = new Asset(Name='Test',AccountId = acc.Id,product2Id=prod1.Id, SerialNumber = NULL);
        insert ast;
        
        // record type 
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        
        Case cas = new Case(Subject='Test Cse',Replacement_Order_Status__c='000 - Order Created'  ,Work_Order_Status__c='111 - Order created partly' ,Serial_Number_Reason_For_Blank__c = 'Not applicable (NA)', MDReason__c = 'PCKG: Packaging related issue',Status='New',Origin='Email',assetId = ast.Id,recordtypeId=caseProdRecordTypeId);
        insert cas;
       
        
       
        
        List<case> casLst = new List<case>();
        Set<Id> casSet = new Set<Id>();
        casLst.add(cas);
        casSet.add(cas.Id);
        system.debug('casSet-->'+casSet);
        
                
        List<Case> caseObjList =B2C_CaseDAO.getWorkOrderCase(casSet);
        //B2C_CaseOrderServiceClass controller = new B2C_CaseOrderServiceClass();
       Test.startTest();
         B2C_CaseOrderServiceClass.submitRefundOrder(cas.Id);
       
         B2C_CaseOrderServiceClass.updateReplacementOrderStatus(casLst);
         B2C_SubmitReplacement.updateReplacementOrderStatus(casLst);
         B2C_SubmitReplacement.submitReplacementOrder(cas.Id);
        B2C_SubmitReplacement.submitRefundOrder(cas.Id);
        B2C_SubmitReplacement.getFieldsval(cas.Id);
        B2C_SubmitReplacement.sendReplacementOrderRequest(cas.Id);
        Test.stopTest();
        
    }
    
    static TestMethod void test_submitReplacement()
    {
        B2C_CaseTriggerHandler.runTestCode = true;
        //Locale__c loc = [SELECT ID, NAME FROM Locale__c WHERE NAME ='en_US'];
         Locale__c loc = new Locale__c();
        loc.Name='en_US5';
        insert loc;
        Master_Product__c masterProd = new Master_Product__c(IsMedicalDevice__c=true,Name ='Test Master Prod');
        //Product2 prod = new Product2(Medical_Device__c=true,Name ='Test Prod',ProductCode ='test0006',Product_Country__c ='India',LocaleId__c=loc.Id);
        insert masterProd; 
        
        Product2 prod1 = new Product2(Medical_Device__c=true,ProductId__c=masterProd.Id,Name ='Test Prood1',ProductCode ='te6876',LocaleId__c=loc.Id,Product_Country__c ='IN',zqu__SKU__c='XYSK');
        insert prod1;
        
        Account acc = new Account(name ='Test Acc');
        acc.RecordTypeId=Schema.SObjectType.Account.getRecordTypeInfosByName().get('Business Account').getRecordTypeId();
        acc.Type='Workshop';
        acc.BillingCountry='Brazil';
        acc.Inactive__c=false;
        insert acc;
        
        Asset ast = new Asset(Name='Test',AccountId = acc.Id,product2Id=prod1.Id, SerialNumber = NULL);
        insert ast;
        
        // record type 
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        
        Case cas = new Case(Subject='Test Cse',
                            Replacement_Order_Status__c='000 - Order Created',
                            Work_Order_Status__c='111 - Order created partly',
                            Serial_Number_Reason_For_Blank__c = 'Not applicable (NA)', 
                            MDReason__c = 'PCKG: Packaging related issue',
               
                            Status='New',
                            Origin='Email',
                            assetId = ast.Id,
                            RO_Sales_Info__c='Sales Info',
                            Exchange_By_Model__c=prod1.Id,
                            Work_Order_Warranty__c='In Warranty',
                            Workshop__c=acc.Id,
                            Work_Order_Type__c='Repair',
                            AccountId=acc.Id,
                            recordtypeId=caseProdRecordTypeId);
        insert cas;
        
         Case cas1 = new Case(Subject='Test Cse',
                            Replacement_Order_Status__c='000 - Order Created',
                            Work_Order_Status__c='111 - Order created partly',
                            Serial_Number_Reason_For_Blank__c = 'Not applicable (NA)', 
                            MDReason__c = 'PCKG: Packaging related issue',
                          
                            Status='New',
                            Origin='Email',
                            assetId = ast.Id,
                            RO_Sales_Info__c='Sales Info',
                            Exchange_By_Model__c=prod1.Id,
                            Work_Order_Type__c='Repair',
                            Work_Order_Warranty__c='Out of Warranty',
                            Workshop__c=acc.Id,
                            AccountId=acc.Id,
                            recordtypeId=caseProdRecordTypeId);
        insert cas1;

       
        
      
       
        
        List<case> casLst = new List<case>();
        Set<Id> casSet = new Set<Id>();
        casLst.add(cas);
        casSet.add(cas.Id);
        system.debug('casSet-->'+casSet);
        
        //Custom Setting
        B2C_CountrySettings__c cSetting = B2C_TestDatafactoryClass.createCSetting(true);
        /*new B2C_CountrySettings__c();
        cSetting.Name='INTEst';
        cSetting.Order_Interface__c='SAP PIL';
        cSetting.InWarranty_OrderType__c='YBFF';
        cSetting.Conditions_InWarranty__c='|||002||';
        cSetting.InWarranty_StorageLocation__c='SERV';
        cSetting.InWarranty_OTC_Number__c='0000000212';
        insert cSetting;*/
        
        //Custom Setting
        B2C_CountrySettings__c cSetting1 = B2C_TestDatafactoryClass.createCSetting11(true);
        /*new B2C_CountrySettings__c();
        cSetting1.Name='BRTEst';
        cSetting1.Order_Interface__c='SAP PIL';
        cSetting1.OutOfWarranty_orderType__c='YBFF';
        cSetting1.Conditions_OutOfWarranty__c='ZCIP|BAVI|';
        cSetting1.OutOfWarranty_StorageLocation__c='SERV';
        cSetting1.OutOfWarranty_OTC_Number__c='0000000213';
        insert cSetting1;*/
        
         B2C_CountrySettings__c cSetting2 = B2C_TestDatafactoryClass.createCSetting2(true);
        /*cSetting2.Name='NewTEst';
        cSetting2.Order_Interface__c='Test';
        cSetting2.OutOfWarranty_orderType__c='BFF';
        cSetting2.Conditions_OutOfWarranty__c='ZCIP|BAVI|';
        cSetting2.OutOfWarranty_StorageLocation__c='SERV';
        cSetting2.OutOfWarranty_OTC_Number__c='00000002133';
        cSetting2.OutOfWarranty_orderType__c='oofwa';
        insert cSetting2;*/
        
        Test.startTest();
         B2C_SubmitReplacement.sendReplacementOrderRequest(cas.Id);
         B2C_SubmitReplacement.sendReplacementOrderRequest(cas1.Id);
      
       
           
        Test.stopTest();
        
            }
            
   static TestMethod void test_PASubmitReplacement(){
       	B2C_CaseTriggerHandler.runTestCode = true;
        Account acc1 = new Account();
        acc1.RecordTypeId=Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        acc1.LastName='TestLastN';
        acc1.FirstName='FirstTestN';
        acc1.ShippingStreet='Street 123';
        acc1.ShippingPostalCode='400123';
        acc1.ShippingCity='TestCity';
        acc1.ShippingStatecode='VI';
        acc1.ShippingCountrycode='US';
        acc1.PersonHomePhone='1234567890';
        acc1.Tax_Number__c='123';
        acc1.PersonEmail='test@pemail.com';
        insert acc1;
        
       // Locale__c loc = [SELECT ID, NAME FROM Locale__c WHERE NAME ='en_US'];
        Locale__c loc = new Locale__c();
        loc.Name='en_US7';
        insert loc;
        Master_Product__c masterProd = new Master_Product__c(IsMedicalDevice__c=true,Name ='Test Master ProdPA');
        //Product2 prod = new Product2(Medical_Device__c=true,Name ='Test Prod',ProductCode ='test0006',Product_Country__c ='India',LocaleId__c=loc.Id);
        insert masterProd; 
        
        Product2 prod1 = new Product2(Medical_Device__c=true,ProductId__c=masterProd.Id,Name ='Test Prood1PA',ProductCode ='te6876',LocaleId__c=loc.Id,Product_Country__c ='IN',zqu__SKU__c='XYSK');
        insert prod1;
        
        Asset ast = new Asset(Name='TestPA',AccountId = acc1.Id,product2Id=prod1.Id, SerialNumber = NULL);
        insert ast;
        
        Id caseProdRecordTypeId = Schema.SObjectType.case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        Account businessAccount = B2C_TestDatafactoryClass.createAccount2(true);
        /*businessAccount = B2C_TestDataUtility.getBusinessAccount();
        businessAccount.Type='WorkShop';
        insert businessAccount;*/
        
          Case cas2 = new Case(Subject='Test Cse',
                            Replacement_Order_Status__c='000 - Order Created',
                            Work_Order_Status__c='111 - Order created partly',
                            Workshop__c=businessAccount.id,
                            Serial_Number_Reason_For_Blank__c = 'Not applicable (NA)', 
                            MDReason__c = 'PCKG: Packaging related issue',
                            Status='New',
                            Origin='Email',
                            assetId = ast.Id,
                            RO_Sales_Info__c='Sales Info',
                            Exchange_By_Model__c=prod1.Id,
                            Work_Order_Type__c='Repair',
                            Work_Order_Warranty__c='Out of Warranty',
                           
                            AccountId=acc1.Id,
                            recordtypeId=caseProdRecordTypeId);
        insert cas2;
        
        Test.startTest();
             B2C_SubmitReplacement.sendReplacementOrderRequest(cas2.Id);
        Test.stopTest();
        
        }
        //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: START
        //US2102687 : Added below Test method for Case Field: Ship To - Auto Population Author: Dheeraj
    /*@isTest
    static void updateShipToTest(){
        B2C_CaseTriggerHandler.runTestCode = true;
        List<ServiceContract> serviceContractList = new List<ServiceContract>();
        List<Case>caseList = new List<Case>();
        Account acc = B2C_TestDatafactoryClass.createAccount(true);
        serviceContractList = B2C_UtilityClass.ServiceContractRecord1(acc);
        insert serviceContractList;
         RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Managed_Services' limit 1];
         Case testCase = new Case();
            testCase.accountID=acc.Id;
            testCase.RecordTypeId = mSRecTypID.id;
            testCase.Origin = 'Device Initiated';
            testCase.Case_Domain__c = 'Medical Alert Service'; 
            testCase.Case_Type__c= 'New installation'; 
            testCase.Status = 'New';
            testCase.Case_Reason__c = 'Field technician-rush';
            testCase.isCreatedForPersonAccountUpdate__c= true;
            testCase.Case_Action_Resolution__c = 'Assigned to field technician';
            testCase.Service_Contract__c = serviceContractList[0].Id;
        insert testCase;
        
        RecordType srvcRec = [Select Id From RecordType Where SObjectType ='Service_Role__c' and name = 'Ship To' ];
        List<Service_Role__c> serviceRoleList = new List<Service_Role__c>();
        
        Service_Role__c srvcRole = new Service_Role__c();
        srvcRole.RecordTypeId = srvcRec.Id;
        srvcRole.Person_Account__c = acc.id;
        srvcRole.Service_Agreement__c = serviceContractList[0].id;
        srvcRole.Status__c ='Active';
        insert srvcRole;
        Test.startTest();
        B2C_CaseManagement.updateShipToCase(new List<Case>{testCase});
        Test.stopTest();
        System.assertEquals(acc.Id, testCase.Name__c);
        system.debug('caselist '+testCase.Name__c);
    } */
    //US3947595:Abhinaba Poddar:15-Oct-2025:Commented this code: END
    
    @isTest
    static void updateNPSSCoreAccMethodTest() {
        B2C_CaseTriggerHandler.runTestCode = true;
        Test.startTest();
        B2C_NPS_Metadata__mdt npsData = new B2C_NPS_Metadata__mdt(DeveloperName='NPS',Label='NPS',B2C_Detractors__c='0,1,2,3,4,5,6',B2C_Promotors__c='9,10');
        Id standardProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User'].Id;
        List<User> usrList = new List<User>();
        for(Integer i = 0; i < 2; i++) {
            User usr = new User(
                FirstName = 'Test',
                LastName = 'Demo AdhocUserDemo'+(i+2),
                Email = 'testusrdemor'+(i+2)+'@example.com',
                Username = 'testusrdemor'+(i+2)+'@example.com',
                Alias = 'tusrdmr'+(i+2),
                ProfileId = standardProfileId,
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                TimeZoneSidKey = 'America/Los_Angeles'
            );
            usrList.add(usr);
        }
        insert usrList;
        List<Account> accList = new List<Account>();
        for(Integer i = 0; i < 2; i++) {
            System.debug('usrList-->'+usrList[i].Id);
            Account acc = new Account(
                Name = 'Demo case acc' + (i+1),
                OwnerId = usrList[i].Id // Set the owner of the Account
            );
            accList.add(acc);
        }
        insert accList;
        
        List<Case> csLst = new List<Case>();
        for(Integer i = 0; i < 8; i++) {
            Case cs = new Case();
            cs.Subject = 'Demo case' + (i+1);
            if(i<4){
                cs.AccountId = accList[0].Id;
            }else{
                cs.AccountId = accList[1].Id;
            }
            csLst.add(cs);
        }
        insert csLst;
        for(Integer i = 0; i < csLst.size(); i++) {
            if(i<2){
                csLst[i].B2C_Survey_Agent_Owner__c = usrList[0].Id;
                csLst[i].B2C_NPS_Score__c = 9;
            }else if(i==3){
                csLst[i].B2C_Survey_Agent_Owner__c = usrList[0].Id;
                csLst[i].B2C_NPS_Score__c = 5;
            }else if(i==4){
                csLst[i].B2C_NPS_Score__c = 2;
                csLst[i].B2C_Survey_Agent_Owner__c = usrList[0].Id;
            }
            else if(i==5){
                csLst[i].B2C_NPS_Score__c = 7;
                csLst[i].B2C_Survey_Agent_Owner__c = usrList[0].Id;
            }else if(i==6){
                csLst[i].B2C_NPS_Score__c = 7;
                csLst[i].B2C_Survey_Agent_Owner__c = usrList[0].Id;
            }else{
                csLst[i].B2C_NPS_Score__c = 10;
                csLst[i].B2C_Survey_Agent_Owner__c = usrList[1].Id;
            }
        }
        update csLst;
        Test.stopTest();
    }

}