@isTest
public class B2C_CreateFormPageCtrlTest { 
    @testSetup static void dataSetMethod() {
        List<AppDefinition> appDefinitionLst = new List<AppDefinition>();
        appDefinitionLst = [SELECT DurableId, Label FROM AppDefinition Limit 1]; 
        if(!appDefinitionLst.isEmpty()){
            UserAppInfo app = new UserAppInfo(AppDefinitionId = appDefinitionLst[0].DurableId, UserId = UserInfo.getUserId(), FormFactor = 'Small');
            insert app;   
        }
    }
    
    @isTest
    static void testPagePhoneInfo() {
        Test.StartTest(); 
        List<Case> casList = new List<Case>();
        Case cas = new Case();
        cas.subject = 'test';
        casList.add(cas);
        PageReference pageRef = Page.B2C_CreateCasePage;
        pageRef.getParameters().put('phKey','test');
        Test.setCurrentPage(pageRef);
        ApexPages.StandardSetController sc = new ApexPages.StandardSetController(casList);
        B2C_CreateFormPageCtrl ac = new B2C_CreateFormPageCtrl(sc);
        ac.appNameMethod();
        Test.StopTest(); 
    }
    
     @isTest
    static void testCreateAssetMethod() {
        Test.startTest();
        Id personAccRecTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        Account testAccount = new Account(FirstName='Test', LastName ='Demo23', PersonOtherPhone ='+919878786786', RecordTypeId = personAccRecTypeId);
        insert testAccount;
        System.assertNotEquals(null, testAccount.Id);
        Product2 testProduct = new Product2(Name='Test Product2', Group_Code__c='Group', Category_Code__c='Category', SubCategory_Code__c='SubCategory', Medical_Device__c=false);
        insert testProduct;
        System.assertNotEquals(null, testProduct.Id);
        String accountJSON = JSON.serialize(testAccount);
        String prodJSON = JSON.serialize(testProduct);
        String assetPurchDate = '2024-01-02';
        String assetSerialNo = 'HD12346';
        String pageRefId = null;
        Asset ast = new Asset();
        ast.Product2Id = testProduct.Id;
        ast.Name = testProduct.Name+' ['+system.now().format()+']';
        ast.AccountId = testAccount.Id;
        ast.PurchaseDate = Date.valueOf('2024-01-01');
        ast.SerialNumber = 'HD12345';
        insert ast;
        System.assertNotEquals(null, ast.Id);
        List<Case> casList = new List<Case>();
        Case cas = new Case();
        cas.subject = 'test';
        casList.add(cas);
        PageReference pageRef = Page.B2C_CreateCasePage;
        pageRef.getParameters().put('id', String.valueOf(ast.Id));
        Test.setCurrentPage(pageRef);
        ApexPages.StandardSetController sc = new ApexPages.StandardSetController(casList);
        B2C_CreateFormPageCtrl ac = new B2C_CreateFormPageCtrl(sc);
        ac.appNameMethod();
        Test.stopTest();
    }
    
    @isTest
    static void testAccountAsPageRef() {
        // Test case for accountAssetCapture method where account already exists
        Test.StartTest(); 
        Account testAccount = new Account(Name='Test Account1');
        insert testAccount;
        List<Case> casList = new List<Case>();
        Case cas = new Case();
        cas.subject = 'test2';
        casList.add(cas);
        PageReference pageRef = Page.B2C_CreateCasePage;
        pageRef.getParameters().put('id', testAccount.id);
        Test.setCurrentPage(pageRef);
        ApexPages.StandardSetController sc = new ApexPages.StandardSetController(casList);
        B2C_CreateFormPageCtrl ac = new B2C_CreateFormPageCtrl(sc);
        ac.appNameMethod();
        Test.stopTest();
    }
    
    @isTest
    static void testNewAppWithPhoneFunct() {
        Test.StartTest(); 
        List<Case> casList = new List<Case>();
        Case cas = new Case();
        cas.subject = 'test2';
        casList.add(cas);
        PageReference pageRef = Page.B2C_CreateCasePage;
        pageRef.getParameters().put('phKey','test');
        pageRef.getParameters().put('domKey', 'B2C-UK-CC-Phone');
        Test.setCurrentPage(pageRef);
        ApexPages.StandardSetController sc = new ApexPages.StandardSetController(casList);
        B2C_CreateFormPageCtrl ac = new B2C_CreateFormPageCtrl(sc);
        ac.isNewApp = true;
        ac.appNameMethod();
        Test.stopTest();
    }
    
    @isTest
    static void testNewAppWithAccFunct() {
        Test.StartTest();
        Account testAccount = new Account(Name='Test Account3');
        insert testAccount;
        List<Case> casList = new List<Case>();
        Case cas = new Case();
        cas.subject = 'test2';
        casList.add(cas);
        PageReference pageRef = Page.B2C_CreateCasePage;
        pageRef.getParameters().put('id', testAccount.id);
        Test.setCurrentPage(pageRef);
        ApexPages.StandardSetController sc = new ApexPages.StandardSetController(casList);
        B2C_CreateFormPageCtrl ac = new B2C_CreateFormPageCtrl(sc);
        ac.isNewApp = true;
        ac.appNameMethod();
        Test.stopTest();
    }
    
}