@isTest
private class B2C_CreateFormControllerTest {
    
    @isTest
    static void testCreateAssetMethod() {
        Test.startTest();
        Id personAccRecTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account testAccount = new Account(FirstName='Test', LastName ='Demo2', PersonOtherPhone ='+91878765446', RecordTypeId = personAccRecTypeId);
        insert testAccount;
        System.assertNotEquals(null, testAccount.Id);
        Product2 testProduct = new Product2(Name='Test Product2', Group_Code__c='Group', Category_Code__c='Category', SubCategory_Code__c='SubCategory', Medical_Device__c=false);
        insert testProduct;
        System.assertNotEquals(null, testProduct.Id);
        String purchDate = '2024-01-01';
        Asset ast = new Asset();
        ast.Product2Id = testProduct.Id;
        ast.Name = testProduct.Name+' ['+system.now().format()+']';
        ast.AccountId = testAccount.Id;
        ast.PurchaseDate = Date.valueOf(purchDate);
        ast.SerialNumber = 'HD12345';
        insert ast;
        System.assertNotEquals(null, ast.Id);
        B2C_CreateFormController.pageRefDataWrap result;
        Asset assetData;
        assetData = B2C_CreateFormController.getAsetCheckMethod(NULL, String.ValueOf(testAccount.Id), testProduct.Id, 'HD12345');
        assetData = B2C_CreateFormController.getAsetCheckMethod(ast.PurchaseDate, String.ValueOf(testAccount.Id), testProduct.Id, NULL);
        result = B2C_CreateFormController.accBasedOnPageRefId(String.ValueOf(ast.Id), String.ValueOf(testProduct.Id), purchDate, ast.SerialNumber);
        result = B2C_CreateFormController.accBasedOnPageRefId(String.ValueOf(testAccount.Id), String.ValueOf(testProduct.Id), purchDate, ast.SerialNumber);
        Test.stopTest();
    }
   
    @isTest
    static void testCreateCaseMethod() {
        Test.startTest();
        Case cs = new Case();
        cs.subject = 'Demo';
        cs.status = 'New';
        Id csRes = B2C_CreateFormController.createCaseActionMethod(JSON.serialize(cs));
        Test.stopTest();
        System.assertNotEquals(null, csRes);
    }
    
    @isTest
    static void testMethodToCoverNullValues() {
        Test.startTest();
        B2C_CreateFormController.createCaseMethod(NULL);
        B2C_CreateFormController.getObjectTypeName(NULL);
        B2C_CreateFormController.accBasedOnPageRefId(NULL, NULL, NULL, NULL);
        B2C_CreateFormController.validDateFormat(NULL);
        B2C_CreateFormController.convertToDateMethod(NULL);
        B2C_CreateFormController.getAsetCheckMethod(NULL, NULL, NULL, NULL);
        Test.stopTest();
    }
    @isTest
    static void timeTrackerSummaryCalc() {
        Test.startTest();
        Product2 testProduct = new Product2(Name='Test Product22', Group_Code__c='Group', Category_Code__c='Category', SubCategory_Code__c='SubCategory', Medical_Device__c=false);
        insert testProduct;
        Case cs = new Case();
        cs.subject = 'Tracker Summary';
        cs.status = 'New';
        cs.Origin = 'Phone';
        cs.Case_Domain__c = 'CARE';
        cs.Case_Type__c = 'Feedback/Complaint';
        cs.Case_Reason__c = 'Feedback';
        insert cs;
        System.assertNotEquals(null, cs);
        cs.Status = 'In Progress';
        update cs;
        System.assertEquals('In Progress', cs.Status);
        cs.Status = 'Recall';
        update cs;
        System.assertEquals('Recall', cs.Status);
        cs.Status = 'Waiting for consumer';
        cs.Case_Domain__c = 'CARE';
        cs.Case_Type__c = 'Philips Brand';
        cs.Case_Reason__c = 'Recycling queries';
        cs.B2C_Case_Issue__c = 'Sustainability';
        cs.Case_Action_Resolution__c='Referral';
        update cs;
        System.assertEquals('Waiting for consumer', cs.Status);
        cs.Status = 'Escalated';
        cs.Escalation_Type__c = 'Other';
        update cs;
        System.assertEquals('Escalated', cs.Status);
        cs.Status = 'To Be Assigned';
        update cs;
        System.assertEquals('To Be Assigned', cs.Status);
        cs.Status = 'Closed';
        cs.No_Info_Account__c = true;
        cs.Product__c = testProduct.Id;
        update cs;
        System.assertEquals('Closed', cs.Status);
        Test.stopTest();
    }
    @isTest
    static void caseDomainFromKey() {
        Test.startTest();
        B2C_Domain_Key__mdt domKeyData = new B2C_Domain_Key__mdt(DeveloperName='CC',Label='CC',B2C_Case_Domain__c='CARE');
        B2C_CreateFormController.getCaseDomainFromKey('CC');
        Test.stopTest();
    }
    
}