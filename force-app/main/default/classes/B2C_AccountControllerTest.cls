/***************************************************************************************************************************
Name: B2C_AccountControllerTest
Copyright © Philips
============================================================================================================================
Purpose: This is the Test class for B2C_AccountController
============================================================================================================================
Test Class:  B2C_AccountControllerTest
History
 
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula	     19/Feb/2024      This is the Test class for B2C_AccountController
 
***************************************************************************************************************************/

@isTest
public class B2C_AccountControllerTest {

     @testSetup
   public static void createData(){
     String accRecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
     Account acc = new Account();
     acc.LastName = 'Test';
     acc.FirstName = 'Account';
     acc.PersonMobilePhone = '908908909';
     acc.PersonOtherCountry = 'India';
     acc.PersonEmail = 'Test123@gmail.com';
     acc.RecordTypeId = accRecordTypeID;
     insert acc;
     
     Product2 testProduct = new Product2(
         Name = 'Test Product',
         Group_Code__c = 'Test Group',
         Category_Code__c = 'Category',
         SubCategory_Code__c = 'Test Subcategory',
         isActive = true,
         Product_Country__c = 'US'
     );
     insert testProduct;
       
     Case ca = new Case();
     ca.Subject = 'Subject Te';
     ca.AccountId = acc.Id;
     ca.Product__c = testProduct.id;
     ca.Phone_Number__c = '4567888999';
     insert ca;
      }
 @isTest
 public static void getAccountTest(){
     Account a = [SELECT id FROM Account Limit 1];
     Case c = [SELECT Id FROM Case Limit 1];
     B2C_AccountController.getAccount(c.Id, 'Case');
     B2C_AccountController.getAccountRecord(a.Id);
     
     LiveChatVisitor visitor = new LiveChatVisitor();
     insert visitor;
     LiveChatTranscript lct = new LiveChatTranscript(FirstName__c = 'Test Name', LiveChatVisitorId = visitor.id, caseId = c.Id);
        insert lct;
     B2C_AccountController.getAccount(lct.Id, 'LiveChatTranscript');
     B2C_AccountController.assignAccountId(c.Id, a.id,'Case');
 }
 
 @isTest
 static void testGetProductRecord() {
     // Test data setup
     Product2 testProduct = new Product2(
         Name = 'Test Product',
         Group_Code__c = 'Test Group',
         Category_Code__c = 'Test Category',
         SubCategory_Code__c = 'Test Subcategory',
         isActive = true,
         Product_Country__c = 'US',
         Medical_Device__c = true,
         Locale__c = 'en_US'
     );
     insert testProduct;

     Test.startTest();
     B2c_AccountController.getProductRecord('Test Product');
     Test.stopTest();
 }
    @isTest
    static void testCreateAsset() {
     B2C_AccountController.AssetWrapper accAssert = new B2C_AccountController.AssetWrapper();
     accAssert.contractNumber= '123456';
     accAssert.deviceId= '123456';
     accAssert.extendedWarranty= '123456';
     accAssert.id = '123456';
     accAssert.productId = '123456';
     accAssert.productCatalogLocaleId= '123456';
     accAssert.productModelNumber ='Test Product';
     accAssert.PurchaseDate ='2009/12/13';
     accAssert.productRegistrationID ='124';
     accAssert.productSerialNumber ='124';
     accAssert.purchasePlace ='124';
     accAssert.registrationChannel ='124';
     accAssert.registrationDate ='2009/12/13';
     accAssert.status ='Active';
      accAssert.userUUID ='124';
     accAssert.uuid ='124';
     accAssert.warrantyInMonths ='124';
     List<B2C_AccountController.AssetWrapper> assertList = new List<B2C_AccountController.AssetWrapper>();
     assertList.add(accAssert);
     Account acc = new Account(Name ='Test Account');
     insert acc;
     Product2 Prod1 = new Product2(Name ='Test Product', isActive= True, Product_Country__c= 'US');
     insert Prod1;
     
     Case ca = new Case();
     ca.Subject = 'Test Case';
     insert ca;
        
        
     B2C_AccountController.attachToCase(ca.Id, 'Case', acc.Id, Prod1.Name, null);
     test.startTest(); 
     //B2C_AccountController.getMedicalReason(ca.Id, 'Case', Prod1.Name);
     LiveChatVisitor visitor = new LiveChatVisitor();
     insert visitor;
     LiveChatTranscript lct = new LiveChatTranscript(FirstName__c = 'Test Name', LiveChatVisitorId = visitor.id, caseId = ca.Id);
     insert lct;
     B2C_AccountController.attachToCase(lct.Id, 'LiveChatTranscript', acc.Id, Prod1.Name, null);
     test.stopTest();
 }

  @isTest
 static void testGetSFAccountWithPhone() {
     
     Account testAccount = new Account(
         FirstName = 'John',
         LastName = 'Doe',
         PersonMobilePhone = '1234567890',
         RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId()
     );
     insert testAccount;

     Test.startTest();
     B2C_AccountController.checkPhoneFormat('+1234567890');
     B2C_AccountController.getSFAccountWithPhone('1234567890', null);
     
     B2C_AccountController.getSFAccountWithPhone(null, 'swetapandit527@gmail.com');
     Test.stopTest();
     
 }
    @isTest
    public static void associateCaseTest(){
     	Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
     	Product2 p2 = new product2();
       	p2.name='Test';
        p2.Language__c = 'AEN';
        p2.Product_Country__c = 'US';
        p2.IsActive = true;
        insert p2;  
        
        Product2 p3 = new product2();
       	p3.name='Test';
        p3.Language__c = 'AEN';
        p3.Product_Country__c = 'IN';
        p3.IsActive = true;
        insert p3; 
        
        // Create a test account
        Account testAcct = new Account();
     	testAcct.FirstName = 'Account';
        testAcct.LastName = 'My Test Account';
        testAcct.RecordTypeId = accountRecordTypeId;
        insert testAcct;
        
        //Create a test case  
        Case testCase = new Case();      
        testCase.Origin = 'Phone';
        testCase.Status = 'New';
        testCase.Order_Number__c = '1234'; 
        insert testCase;
        
        //Create test Locale  
        Locale__c loc = new Locale__c();     
        loc.Name = 'en_US';
        loc.CCR_Language_Code__c = 'AEN';
        loc.Language__c = 'en';
        loc.Language_Name__c = 'English';
        insert loc;
        
        B2C_AccountController.WrapperProdDetailsController prodWrap = new B2C_AccountController.WrapperProdDetailsController('Test',2,'Test','Test','Test','Test');
        B2C_AccountController.WrapperOrderDetailsController orderWrap = new B2C_AccountController.WrapperOrderDetailsController('Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test','Test',null,null,null);
        string s2 = '[{"OrderNumber":"1234","DatePlaced":"2017/03/03","OrderStatus":"New","OrderAmount":"2500","Store":"Test","Site":"Test","OrderDiscount":"10","DelName":"ABC","DelAddress":"Test Add","DelCode":"Code","DelCity":"City","DelUUID":"123456","DelPhone":"8889894563","DelCountry":"US","DelState":"US","DelFirstName":"XYZ","DelLastName":"LName","uEmail":"xyz@gmail.com","promotions":["Data1","Data2"],"vouchers":["Voucher1","Voucher2"],"prodDetailsList":[{"prodName":"Test","quantity":2,"Status":"New","statusDate":"2017/04/04","track":"Test Track","trackUrl":"trackur123"}]}]';
        
        Test.startTest();
        
        B2C_AccountController.associateCaseNew(testCase.id,s2,'Test');

        Account testAcct1 = new Account();
     	testAcct1.FirstName = 'Account';
        testAcct1.LastName = 'My Test Account';
        testAcct1.PersonMobilePhone = '8889894563';
        testAcct1.PersonEmail = 'xyz@gmail.com';
        testAcct1.RecordTypeId = accountRecordTypeId;
        insert testAcct1;
        testCase.accountId=testAcct.Id;
        update testCase;
        B2C_AccountController.associateCaseNew(testCase.id,s2,'Test');
        
            
        Test.stopTest();                        
        
        
    }
    @isTest
    public static void associateCaseTest2(){
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
       Product2 p3 = new product2();
       	p3.name='Test';
        p3.Language__c = 'AEN';
        p3.Product_Country__c = 'IN';
        p3.IsActive = true;
        insert p3; 
        
        string s3 = '[{"OrderNumber":"1234542","DatePlaced":"2017/03/04","OrderStatus":"New","OrderAmount":"3500","Store":"Test","Site":"Test","OrderDiscount":"10","DelName":"ABC1","DelAddress":"Test Add1","DelCode":"Code1","DelCity":"City1","DelUUID":"232123456","DelPhone":"7779894563","DelCountry":"US","DelState":"US","DelFirstName":"XYZ","DelLastName":"LName","uEmail":"xyz123@gmail.com","promotions":["Data1","Data2"],"vouchers":["Voucher1","Voucher2"],"prodDetailsList":[{"prodName":"Test","quantity":2,"Status":"New","statusDate":"2017/04/04","track":"Test Track","trackUrl":"trackur123"}]}]';
    	Case testCase1 = new Case();      
        testCase1.Origin = 'Phone';
        testCase1.Status = 'New';
        insert testCase1;
        
		Account testAcct2 = new Account();
     	testAcct2.FirstName = 'Account1';
        testAcct2.LastName = 'My Test Account1';
        testAcct2.PersonMobilePhone = '7779894563';
        testAcct2.PersonEmail = 'xyz123@gmail.com';
        testAcct2.RecordTypeId = accountRecordTypeId;
        insert testAcct2;
        Test.startTest();
		B2C_AccountController.associateCaseNew(testCase1.id,s3,'Test');
        Test.stopTest(); 
    }
    
    @isTest
    public static void getMsgSessionRecordsTest(){
        
        // Create test Group and GroupMember records
        Group careGroup = new Group(Name = 'CareQueue', Type = 'Queue');
        insert careGroup;

        Group onlineShopGroup = new Group(Name = 'OnlineShopQueue', Type = 'Queue');
        insert onlineShopGroup;
		
        // Create a unique username
        String uniqueUsername = 'testuser' + DateTime.now().getTime() + '@example.com';
        
        // Create a test user
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Username = uniqueUsername,
            Email = 'testuser@example.com',
            Alias = 'tuser',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = p.Id,
            LanguageLocaleKey = 'en_US'
        );
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert testUser;
        }
        
        GroupMember careGroupMember = new GroupMember(GroupId = careGroup.Id, UserOrGroupId = testUser.Id);

        
        
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert careGroupMember;
        }
        
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Case testCase = new Case(AccountId = testAccount.Id, Subject = 'Test Case');
        insert testCase;

        MessagingChannel mc1 = new MessagingChannel();
        MessagingEndUser objMsgUser1 = new MessagingEndUser();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            mc1.DeveloperName='WhatsappChannel90';
            mc1.ConsentType='ImplicitOptIn';
            mc1.IsActive=true;
            mc1.RoutingType='OmniQueue';
            mc1.MasterLabel='WhatsappChannel';
            mc1.InitialResponse='Dear customer, thank you for reaching out to us. We will reply to your message within opening hours.';
            mc1.IsoCountryCode='IN';
            mc1.MessageType='WhatsApp';
            mc1.TargetQueueId=careGroup.id;
            mc1.MessagingPlatformKey='whatsapp:+919000001237';
            Insert mc1; 
        
        
            objMsgUser1.MessagingChannelId = mc1.id;
            objMsgUser1.MessagingConsentStatus = 'ImplicitlyOptedIn';
            objMsgUser1.MessageType = 'WhatsApp';
            objMsgUser1.MessagingPlatformKey = 'whatsapp:+919000001236';
            objMsgUser1.Name = 'TestWhatsapp';
            insert objMsgUser1; 
        }
        
        MessagingSession onlineShopSession = new MessagingSession(
            CaseId = testCase.Id,
            Status = 'Ended',
            StartTime = Datetime.now() - 25,
            EndTime = Datetime.now(),
            MessagingChannelId = mc1.Id,
            MessagingEndUserId = objMsgUser1.id
        );
        
        insert onlineShopSession;
        test.startTest();
            B2C_AccountController.getMsgSessionRecords(testCase.id, null,'WhatsApp');
        test.stopTest();

    }
}