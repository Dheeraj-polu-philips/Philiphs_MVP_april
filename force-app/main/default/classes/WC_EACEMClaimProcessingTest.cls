/*===================================================================================
* Class        : WC_EACEMClaimProcessingTest
* Author       : Thanusha Malave
* Version      : 1.0
* Description  : Test Class for WC_EACEMClaimProcessing.
* Created Date : 17-Apr-2025
* Iteration    : 1
* Date Modified             Modified By             Description of the update
==================================================================================*/
@isTest
public class WC_EACEMClaimProcessingTest {
    public static account businessAct;
    public static account partnerAct;
    public static account claimerAct;
    public static WC_Sales_Area__c salesArea;
    public static Master_Product__c masterProduct;
    public static Q_R_Symptom_Coding__c qrSymptomCode;
    public static wc_Claim__c clm;
    public static wc_Claim__c clmR;
    public static WC_Price_Sales_Area__c priceSalesArea;
    public static User testCommunityUser;
    public static WC_Claimer_Configuration__c testClaimeConfig;
    public static WC_Voucher__c voucher1;
    
 /**
 * @description: Setuptest data for Account WC_EACEMClaimProcessing class
 */
    public static void setupTestData() {
        masterProduct	= WC_TestDataFactory.createMasterProd(true,1)[0];
        qrSymptomCode	= WC_TestDataFactory.createSymptomCoding(true,1)[0];
        businessAct = WC_TestDataFactory.createAccountForBusAccRT(true,1)[0];
        priceSalesArea = WC_TestDataFactory.createPriceSalesArea(true,1)[0];
        
        salesArea = WC_TestDataFactory.createSalesArea(false,1)[0];
        salesArea.WC_Customer_Id__c = businessAct.id;
        insert salesArea;
        
        partnerAct = WC_TestDataFactory.createAccountForPartnerRT(false,1)[0];
        partnerAct.WC_Partner_Function__c = 'WE';
        partnerAct.WC_Customer_Name__c = businessAct.id;
        partnerAct.WC_Sales_Area__c = salesArea.id;
        insert partnerAct;
        
        claimerAct = WC_TestDataFactory.createAccountForClaimerRT(false,1)[0];
        claimerAct.WC_Customer__c = businessAct.id;
        claimerAct.WC_Ship_To_Partner__c = partnerAct.Id;
        claimerAct.WC_Sales_Area__c = partnerAct.WC_Sales_Area__c;
        claimerAct.WC_Claimer_Reference_Id__c = '2449724';
        insert claimerAct;
        
        Contact testContact = new Contact(FirstName='Test', LastName='User', Email='testuser12@example.com', AccountId=claimerAct.Id);
        insert testContact;
        
        testCommunityUser = new User(
            Username = 'testuser@example.com',
            Email = 'testuser@example.com',
            Alias = 'tuser',
            LastName='Test User',
            ProfileId = [SELECT Id FROM Profile WHERE Name='WC Finance' LIMIT 1].Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ContactId = testContact.Id
        );
        insert testCommunityUser;
        
        testClaimeConfig = new WC_Claimer_Configuration__c(
            WC_Country__c = 'IN',
            WC_Account_Claimer__c = claimerAct.Id,
            WC_Claimer_Class__c = '999999',
            WC_Physical_Exchange_allowed__c=true,
            WC_Credit_Exchange_allowed__c = true,
            WC_Return_Process__c = true,
            WC_Refund_Allowed__c = true,
            WC_Repair__c = true,
            WC_Transport__c = true,
            WC_Collection_Point_Allowed__c = true
        );
        insert testClaimeConfig;
        
        voucher1 = new WC_Voucher__c(
            //Name = 'Test Voucher 1',
            WC_Product_Name__c = masterProduct.Name,
            WC_Claim_Number__c = null,
            WC_Voucher_Number__c = 'VOUCH12345',
            WC_Serial_number__c = 'SN001',
            WC_Expiration_Date__c = Date.today().addDays(10),
            WC_Issued_Date__c =  Date.today().addDays(-110)
        );
        insert voucher1;
        
        
    }
    
  /**
 * @description: This method to test createClaim method of WC_EACEMClaimProcessing class
 */
    
    @isTest
    public static void testUploadClaim() {
        setupTestData();
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        // Prepare JSON input (same as provided)
         String jsonInput = '[{' +
            '"origin":"EACEM",' +
            '"fileName":"Repair sit.txt",' +
            '"batchId":"PH_ID1101",' +
            '"claimerId":"2449724",' +
            '"currencyIsoCode":"EUR",' +
            '"claimId":"Srl-123",' +
            '"claimType":"R",' +
            '"consumerRecvDate":"2025-03-20",' +
            '"repairCompleteDate":"2025-03-20",' +
            '"location":"F",' +
            '"repairerRecvDate":"2025-03-20",' +
            '"repairStock":"","name":"QA_Consumer Name",' +
            '"address":"QA_Address",' +
            '"address2":"QA_Address 2",' +
            '"phoneNumber":"9890822743",' +
            '"zipcode":"Z1P",' +
            '"city":"Milan",' +
            '"country":"IT",' +
            '"prodNumber":"2409",' +
            '"prodModelNumber":"HX6871/47",' +
            '"purchaseDate":"2024-08-30",' +
            '"extWarrantyId":"","shipToName":"","shipToAddress":"","shipToZipCode":"","shipToCity":"","shipToIdentification":"100504800","shipToCountry":"","consumerDistrict":""'+
             ',"consumerRegion":"","condition":"1","symptom":"130","defect":"12","repair":"D1","section":"G68",' +
            '"RepairData":[{"identifier":"Srl-123","positionId":"SET","condition":"2","symptom":"187","iRISFlag":"","defect":"A1","repair":"AN","section":"RHD","pcb":"","sparePartNo":'+
             '"300005868481","partPrice":"","quantity":"01"}],' +
            '"CostCategory":[{"identifier":"CO64706437","chargingType":"TU","quantity":"1","unitPrice":"9"}],' +
            '"repairDesc":"QA_This is Repair Desc - Check field. (Within Limit)",' +
            '"miscellaneous":"QA_This is Repair - Misc Description - Check field (Within Limit)",' +
            '"email":"","description":"QA_Repair - Description 07-01 Pos - Add.CC - Invalid","voucherId":"","exchangeProdNumber":"","provenPurchaseDate":"","dealerSoldToId":"","dealerShipToId":"'+
             partnerAct.WC_SAP_Identification__c+'","reference":"QA_123_03-Ref Id"}]';

        String jsonInput1 = '[{' +
            '"origin":"EACEM",' +
            '"fileName":"Repair sit1.txt",' +
            '"batchId":"PH_ID1101",' +
            '"claimerId":"2474",' +
            '"currencyIsoCode":"EUR",' +
            '"claimId":"Srl-123",' +
            '"claimType":"R",' +
            '"consumerRecvDate":"2025-03-20",' +
            '"repairCompleteDate":"2025-03-20",' +
            '"location":"F",' +
            '"repairerRecvDate":"2025-03-20",' +
            '"repairStock":"","name":"QA_Consumer Name",' +
            '"address":"QA_Address",' +
            '"address2":"QA_Address 2",' +
            '"phoneNumber":"9890822743",' +
            '"zipcode":"Z1P",' +
            '"city":"Milan",' +
            '"country":"IT",' +
            '"prodNumber":"2409",' +
            '"prodModelNumber":"HX6871/47",' +
            '"purchaseDate":"2024-08-30",' +
            '"extWarrantyId":"","shipToName":"","shipToAddress":"","shipToZipCode":"","shipToCity":"","shipToIdentification":"100504800","shipToCountry":"","consumerDistrict":"",'+
            '"consumerRegion":"","condition":"1","symptom":"130","defect":"12","repair":"D1","section":"G68",' +
            '"RepairData":[{"identifier":"Srl-123","positionId":"SET","condition":"2","symptom":"187","iRISFlag":"","defect":"A1","repair":"AN","section":"RHD","pcb":"",'+
            '"sparePartNo":"300005868481","partPrice":"","quantity":"01"}],' +
            '"CostCategory":[{"identifier":"CO64706437","chargingType":"TU","quantity":"1","unitPrice":"9"}],' +
            '"repairDesc":"QA_This is Repair Desc - Check field. (Within Limit)",' +
            '"miscellaneous":"QA_This is Repair - Misc Description - Check field (Within Limit)",' +
            '"email":"","description":"QA_Repair - Description 07-01 Pos - Add.CC - Invalid","voucherId":"","exchangeProdNumber":"","provenPurchaseDate":"","dealerSoldToId":"",'+
            '"dealerShipToId":"","reference":"QA_123_03-Ref Id"}]';
        
        String jsonInput2 = '[{' +
            '"origin":"EACEM",' +
            '"fileName":"Repair sit.txt",' +
            '"batchId":"PH_ID1101",' +
            '"claimerId":"2449724",' +
            '"currencyIsoCode":"EUR",' +
            '"claimId":"Srl-123",' +
            '"claimType":"R",' +
            '"consumerRecvDate":"2025-03-20",' +
            '"repairCompleteDate":"2025-03-20",' +
            '"location":"F",' +
            '"repairerRecvDate":"2025-03-20",' +
            '"repairStock":"","name":"QA_Consumer Name",' +
            '"address":"QA_Address",' +
            '"address2":"QA_Address 2",' +
            '"phoneNumber":"9890822743",' +
            '"zipcode":"Z1P",' +
            '"city":"Milan",' +
            '"country":"IT",' +
            '"prodNumber":"2409",' +
            '"prodModelNumber":"HX6871/47",' +
            '"purchaseDate":"2024-08-30",' +
            '"extWarrantyId":"","shipToName":"","shipToAddress":"","shipToZipCode":"","shipToCity":"","shipToIdentification":"100504800","shipToCountry":"","consumerDistrict":""'+
             ',"consumerRegion":"","condition":"1","symptom":"130","defect":"12","repair":"D1","section":"G68",' +
            '"RepairData":[{"identifier":"Srl-123","positionId":"SET","condition":"2","symptom":"187","iRISFlag":"","defect":"A1","repair":"AN","section":"RHD","pcb":"","sparePartNo":'+
             '"300005868481","partPrice":"","quantity":"01"}],' +
            '"CostCategory":[{"identifier":"CO64706437","chargingType":"TU","quantity":"1","unitPrice":"9,2"}],' +
            '"repairDesc":"QA_This is Repair Desc - Check field. (Within Limit)",' +
            '"miscellaneous":"QA_This is Repair - Misc Description - Check field (Within Limit)",' +
            '"email":"","description":"QA_Repair - Description 07-01 Pos - Add.CC - Invalid","voucherId":"","exchangeProdNumber":"","provenPurchaseDate":"","dealerSoldToId":"100165871","dealerShipToId":"100165871"'+
             partnerAct.WC_SAP_Identification__c+'","reference":"QA_123_03-Ref Id"}]';

        Blob fileBlob = Blob.valueOf('Sample content');
        System.runAs(testuser){
         	Test.startTest();
            List<User> userList = WC_EACEMClaimProcessing.getClaimerInfo();
            System.debug('## userList==> '+ userList);
        	Boolean result = WC_EACEMClaimProcessing.createClaim(jsonInput, fileBlob, 'Repair sit.txt');
            System.assertEquals(result,true);
            
        	Boolean result1 = WC_EACEMClaimProcessing.createClaim(jsonInput1, fileBlob, 'Repair sit1.txt');
            System.assertEquals(result1,true);
            
            Boolean result2 = WC_EACEMClaimProcessing.createClaim(jsonInput2, fileBlob, 'Repair sit1.txt');
            System.assertEquals(result2,false);
            Test.stopTest();
        }
    }
    
    @isTest
    public static void testUploadClaim2() {
       setupTestData();
       user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
       String jsonInput = '[{' +
            '"origin":"EACEM",' +
            '"fileName":"Repair sit.txt",' +
            '"batchId":"PH_ID1101",' +
            '"claimerId":"2449724",' +
            '"currencyIsoCode":"EUR",' +
            '"claimId":"Srl-124",' +
            '"claimType":"R",' +
            '"consumerRecvDate":"2025-03-20",' +
            '"repairCompleteDate":"2025-03-20",' +
            '"location":"F",' +
            '"repairerRecvDate":"2025-03-20",' +
            '"repairStock":"","name":"QA_Consumer Name",' +
            '"address":"QA_Address",' +
            '"address2":"QA_Address 2",' +
            '"phoneNumber":"9890822743",' +
            '"zipcode":"Z1P",' +
            '"city":"Milan",' +
            '"country":"IT",' +
            '"prodNumber":"2409",' +
            '"prodModelNumber":"HX6871/47",' +
            '"purchaseDate":"2024-08-30",' +
            '"extWarrantyId":"","shipToName":"","shipToAddress":"","shipToZipCode":"","shipToCity":"","shipToIdentification":"100504800","shipToCountry":"","consumerDistrict":""'+
             ',"consumerRegion":"","condition":"1","symptom":"130","defect":"12","repair":"D1","section":"G68",' +
            '"RepairData":[{"identifier":"Srl-124","positionId":"SET","condition":"2","symptom":"187","iRISFlag":"","defect":"A1","repair":"AN","section":"RHD","pcb":"","sparePartNo":'+
             '"300005868481","partPrice":"","quantity":"01"}],' +
            '"CostCategory":[{"identifier":"Srl-124","chargingType":"TQ","quantity":"1","unitPrice":"9"}],' +
            '"repairDesc":"QA_This is Repair Desc - Check field. (Within Limit)",' +
            '"miscellaneous":"QA_This is Repair - Misc Description - Check field (Within Limit)",' +
            '"email":"","description":"QA_Repair - Description 07-01 Pos - Add.CC - Invalid","voucherId":"","exchangeProdNumber":"","provenPurchaseDate":"","dealerSoldToId":"","dealerShipToId":"'+
             partnerAct.WC_SAP_Identification__c+'","reference":"QA_123_03-Ref Id"}]';

        Blob fileBlob = Blob.valueOf('Sample content');
        	System.runAs(testuser){
         	Test.startTest();
            List<User> userList = WC_EACEMClaimProcessing.getClaimerInfo();
            System.debug('## userList==> '+ userList);
        	Boolean result = WC_EACEMClaimProcessing.createClaim(jsonInput, fileBlob, 'Repair sit.txt');
            System.assertEquals(result,true);
            Test.stopTest();
        }
    }
}