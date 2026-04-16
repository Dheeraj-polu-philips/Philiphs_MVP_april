/*===================================================================================
* Class        : WC_claimscreen_utlityClassTest
* Author       : Thanusha Malave
* Version      : 1.0
* Description  : Test Class for WC_claimscreen_utlityClass.
* Created Date : 17-Sep-2024
* Iteration    : 1
* Date Modified             Modified By             Description of the update
==================================================================================*/
@isTest
public class WC_claimscreen_utlityClassTest {
    public static account businessAct;
    public static account partnerAct;
    public static account claimerAct;
    public static account claimerAct2;
    public static WC_Sales_Area__c salesArea;
    public static Master_Product__c masterProduct;
    public static String qrSymptomCode;
    public static wc_Claim__c clm;
    public static wc_Claim__c clmR;
    public static WC_Price_Sales_Area__c priceSalesArea;
    public static User testCommunityUser;
    public static WC_Claimer_Configuration__c testClaimeConfig;
    public static WC_Voucher__c voucher1;
    public static String email='testuser@example.com';
    
 /**
 * @description: Setuptest data for Account WC_claimscreen_utlityClass class
 */
   @TestSetup
    static void testWC_MSPCalloutClass(){
        //Create Account Record of Patner record Type
        List<wc_Claim__c> clm=new List<wc_Claim__c>();
        clm=WC_TestDataFactory.createClaim(True,1);
        //Create Callout Configuration Records
        List<WC_CalloutConfigurations__c> lstCC=new List<WC_CalloutConfigurations__c>();
        lstCC=WC_TestDataFactory.createCalloutConfig(True);
        //Create Associted Product Group Record
        List<WC_Associated_Product_Group__c> lstAPG=new List<WC_Associated_Product_Group__c>();
        lstAPG=WC_TestDataFactory.createAssociateProdGrp(True,1);
        
        qrSymptomCode= clm[0].WC_Q_R_Symptom_Coding_Id__c;
        priceSalesArea = WC_TestDataFactory.createPriceSalesArea(true,1)[0];
        
        Contact testContact = new Contact(FirstName='Test', LastName='User', Email=email, AccountId=clm[0].Account__c);
        insert testContact;
        
        
		List<wc_Claim__c> lstClaimRecs=[Select id,Name,Account__c,WC_Dealer_Ship_To_Identification__c,WC_Dealer_Sold_To_Identification__c,WC_Internal_Claimer_Acc__c,
            WC_Exchange_by_Product__c,WC_Product_Model__c,WC_Product_Model__r.Name,WC_Q_R_Symptom_Coding_Id__c FROM wc_Claim__c limit 1];
          
        voucher1 = new WC_Voucher__c(
            WC_Product_Name__c = lstClaimRecs[0].WC_Product_Model__r.Name,
            WC_Claim_Number__c = null,
            WC_Voucher_Number__c = 'VOUCH12345',
            WC_Serial_number__c = 'SN001',
            WC_Expiration_Date__c = Date.today().addDays(10),
            WC_Issued_Date__c =  Date.today().addDays(-110)
        );
        insert voucher1;
        
    }
 /**
 * @description: This method to test fetchSoldToAccountDetails method of WC_claimscreen_utlityClass class
 */
    @isTest
    public static void testFetchSoldToAccountDetails() {
      
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.startTest();
            List<wc_Claim__c> lstClaimRecs=[Select id,Name,Account__c,WC_Dealer_Ship_To_Identification__c,WC_Dealer_Sold_To_Identification__c,WC_Internal_Claimer_Acc__c,WC_Dealer_Sold_To_Identification__r.RecordType.Name,WC_Dealer_Ship_To_Identification__r.RecordType.Name,
            WC_Exchange_by_Product__c,WC_Product_Model__c,WC_Q_R_Symptom_Coding_Id__c,Account__r.Recordtype.Name FROM wc_Claim__c limit 1];
            lstClaimRecs[0].WC_Dealer_Sold_To_Identification__r.Recordtype.Name ='Business Account';
           System.debug('## lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c==>'+lstClaimRecs[0].WC_Dealer_Sold_To_Identification__r.Recordtype.Name);
           System.debug('## lstClaimRecs[0].Account__c==>'+lstClaimRecs[0].Account__r.Recordtype.Name);
            WC_claimscreen_utlityClass.fetchRecordType(lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c);
            WC_claimscreen_utlityClass.fetchRecordType(lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c);
            WC_claimscreen_utlityClass.fetchRecordType(lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c);
            WC_claimscreen_utlityClass.accountWrapper result = WC_claimscreen_utlityClass.fetchSoldToAccountDetails(lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c);
            WC_claimscreen_utlityClass.accountWrapper result2 = WC_claimscreen_utlityClass.fetchSoldToAccountDetails(lstClaimRecs[0].Account__c);
            WC_claimscreen_utlityClass.accountWrapper result3 = WC_claimscreen_utlityClass.fetchSoldToAccountDetails(lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c);
            System.assertEquals(result != null,true);
            System.assertEquals(result2 != null,true);
            System.assertEquals(result3 != null,true);
            Test.stopTest();
        }
    }
    
  /**
 * @description: This method to test fetchSoldToAccountDetails method of WC_claimscreen_utlityClass class for community
 */
   
   @isTest
    public static void testFetchSoldToAccountDetailsAys() {
        
        List<wc_Claim__c> lstClaimRecs=[Select id,Name,Account__c,WC_Dealer_Ship_To_Identification__c,WC_Dealer_Sold_To_Identification__c,WC_Internal_Claimer_Acc__c,
            WC_Exchange_by_Product__c,WC_Product_Model__c,WC_Q_R_Symptom_Coding_Id__c FROM wc_Claim__c limit 1];
   		Contact testContact = new Contact(FirstName='Test', LastName='User', Email=email, AccountId=lstClaimRecs[0].Account__c);
        insert testContact;
        testCommunityUser = new User(
            Username = email,
            Email = email,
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
        System.debug('## testCommunityUser==>'+testCommunityUser);
        
        user testuser=[Select Id, Name,Contact.Account.RecordType.Name from user where Id=:UserInfo.getUserID()];
        System.debug('## testCommunityUser==>'+testCommunityUser);
        System.runAs(testCommunityUser){
            Test.startTest();
             
            WC_claimscreen_utlityClass.fetchRecordType(lstClaimRecs[0].Account__c);
            WC_claimscreen_utlityClass.fetchRecordType(lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c);
            WC_claimscreen_utlityClass.fetchRecordType(lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c);
            System.debug('## lstClaimRecs[0].Account__c==>'+lstClaimRecs[0].Account__c);
            WC_claimscreen_utlityClass.accountWrapper result = WC_claimscreen_utlityClass.fetchSoldToAccountDetails(lstClaimRecs[0].Account__c);
            WC_claimscreen_utlityClass.accountWrapper result2 = WC_claimscreen_utlityClass.fetchSoldToAccountDetails(lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c);
            WC_claimscreen_utlityClass.accountWrapper result3 = WC_claimscreen_utlityClass.fetchSoldToAccountDetails(lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c);
            System.assertEquals(result != null,true);
            System.assertEquals(result2 != null,true);
            System.assertEquals(result3 != null,true);
            Test.stopTest();
        }
    }
    
 /**
 * @description: This method to test saveClaim,editClaim method of WC_claimscreen_utlityClass class for community
 */
    
    @isTest
    public static void claimWrappermethod() {
         List<wc_Claim__c> lstClaimRecs=[Select id,Name,Account__c,WC_Dealer_Ship_To_Identification__c,WC_Dealer_Sold_To_Identification__c,WC_Internal_Claimer_Acc__c,
                                         WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c,WC_Product_Model__r.Business_Group_Code__c,
            WC_Exchange_by_Product__c,WC_Product_Model__c,WC_Q_R_Symptom_Coding_Id__c,WC_Product_Model__r.Name FROM wc_Claim__c limit 1];
        
        WC_claimscreen_utlityClass.ClaimWrapper clmwrapper = new WC_claimscreen_utlityClass.ClaimWrapper();
        clmwrapper.consentsurvey = false;
        clmwrapper.typeofClaim = 'A';
        clmwrapper.Withreturn = true;
        clmwrapper.returnType = 'Dropoff';
        clmwrapper.packageType = 'Lbs';
        clmwrapper.SoldToId = lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c;
        clmwrapper.soldtoName = 'MCKEON, JENIFER';
        clmwrapper.SoldtoStreet = '37 North St';
        clmwrapper.SoldtoCity = 'Jefferson';
        clmwrapper.SoldtoCountry = 'United States';
        clmwrapper.SoldtoZipCode = '01522-1613';
        clmwrapper.ShiptoId =  lstClaimRecs[0].WC_Dealer_Ship_To_Identification__c;
        clmwrapper.shiptoName = 'MCKEON, JENIFER';
        clmwrapper.ShiptoStreet = '37 North St';
        clmwrapper.ShiptoCity = 'Jefferson';
        clmwrapper.ShiptoCountry = 'United States';
        clmwrapper.ShiptoZipCode = '01522-1613';
        clmwrapper.ClaimerId = lstClaimRecs[0].WC_Internal_Claimer_Acc__c;
        clmwrapper.BusinessPartnerClaimerId = lstClaimRecs[0].WC_Internal_Claimer_Acc__c;
        clmwrapper.VendorSAP = '65678';
        clmwrapper.reference = 'eysa';
        clmwrapper.product = lstClaimRecs[0].WC_Product_Model__c;
        clmwrapper.exbyproduct = lstClaimRecs[0].WC_Product_Model__c;
        clmwrapper.MSPCalloutResponse = true;
        clmwrapper.WC_Availability_Quantity = 126;
        clmwrapper.WC_Availability_Date = Date.newInstance(2024, 10, 22);
        clmwrapper.WC_FCP_Plus_Price = 19.39;
        clmwrapper.WC_Product_Net_Price = 209.99;
        clmwrapper.WC_Credit_Domain = 'U_S_A';
        clmwrapper.WC_Return_Domain = null;
        clmwrapper.serialNumber = '423';
        clmwrapper.serialNum ='443';
        clmwrapper.ServiceLocation ='W';
        clmwrapper.productionDate = Date.newInstance(2024, 6, 9);
        clmwrapper.purchaseDate = Date.newInstance(2024, 10, 5);
        clmwrapper.repairtype = 'SR02';
        clmwrapper.DOAConsumer = Date.newInstance(2024, 10, 12);
        clmwrapper.DOAServiceDesk = Date.newInstance(2024, 10, 21);
        clmwrapper.RepairCompDt = Date.newInstance(2024, 10, 21);
        clmwrapper.summary = 'scsdlkcms';
        clmwrapper.symptomCoding1 = 'SP0001';
        clmwrapper.symptomCoding2 = 'SP0001';
        clmwrapper.symptomCoding3 = 'SP0003';
        clmwrapper.ConName='Test Consumer';
        clmwrapper.ConAddress = 'Street 123';
        clmwrapper.ConPincode = '532-189';
        clmwrapper.ConCountry = 'US';
        clmwrapper.ConCity = 'New York';
        clmwrapper.ConPhone = '987654321';
        clmwrapper.ConExtended = 'Uedc231!m';
        clmwrapper.ConEmail = 'test@gmail.com';
        clmwrapper.weight = 12;
        clmwrapper.isCommunityUser = true;
        clmwrapper.exIdentification = 'ID109';
        System.debug('## 154 clmwrapper==>'+clmwrapper);
        WC_claimscreen_utlityClass.ClaimWrapper clmwrapper2 = new WC_claimscreen_utlityClass.ClaimWrapper();
        clmwrapper2.consentsurvey = false;
        clmwrapper2.typeofClaim = 'R';
        clmwrapper2.Withreturn = true;
        clmwrapper2.returnType = 'Dropoff';
        clmwrapper2.packageType = 'Lbs';
        clmwrapper2.SoldToId = lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c;
        clmwrapper2.soldtoName = 'MCKEON, JENNIFER';
        clmwrapper2.SoldtoStreet = '38 North St';
        clmwrapper2.SoldtoCity = 'Jefferson';
        clmwrapper2.SoldtoCountry = 'United States';
        clmwrapper2.SoldtoZipCode = '01522-1513';
        clmwrapper2.ShiptoId = lstClaimRecs[0].WC_Dealer_Ship_To_Identification__c;
        clmwrapper2.shiptoName = 'MCKEON, JENNIFER';
        clmwrapper2.ShiptoStreet = '38 North St';
        clmwrapper2.ShiptoCity = 'Jefferson';
        clmwrapper2.ShiptoCountry = 'United States';
        clmwrapper2.ShiptoZipCode = '01522-1513';
        clmwrapper2.ClaimerId = lstClaimRecs[0].WC_Internal_Claimer_Acc__c;
        clmwrapper2.reference = 'eysa';
        clmwrapper2.product =  lstClaimRecs[0].WC_Product_Model__c;
        clmwrapper2.exbyproduct =  lstClaimRecs[0].WC_Product_Model__c;
        clmwrapper2.MSPCalloutResponse = false;
        clmwrapper2.MSPCalloutError = 'Erororr ';
        clmwrapper2.WC_Availability_Quantity = 126;
        clmwrapper2.WC_Availability_Date = Date.newInstance(2024, 10, 22);
        clmwrapper2.WC_FCP_Plus_Price = 19.39;
        clmwrapper2.WC_Product_Net_Price = 209.99;
        clmwrapper2.WC_Credit_Domain = 'U_S_A';
        clmwrapper2.WC_Return_Domain = null;
        clmwrapper2.serialNumber = '423';
        clmwrapper2.productionDate = Date.newInstance(2024, 6, 9);
        clmwrapper2.purchaseDate = Date.newInstance(2024, 10, 5);
        clmwrapper2.repairtype = 'None';
        clmwrapper2.DOAConsumer = Date.newInstance(2024, 10, 12);
        clmwrapper2.DOAServiceDesk = Date.newInstance(2024, 10, 21);
        clmwrapper2.summary = 'scsdlkcms';
        clmwrapper2.symptomCoding1 = 'SP0001';
        clmwrapper2.symptomCoding2 = 'SP0001';
        clmwrapper2.symptomCoding3 = 'SP0003';
        clmwrapper2.weight = 12;
        clmwrapper2.WC_12_CN_Number = '000000222000213';
        clmwrapper2.extendedWarranty = true;
        clmwrapper2.warrantyEndDate = Date.newInstance(2025, 12, 31);
        clmwrapper2.isCommunityUser = false;
        clmwrapper2.ConName='Test Consumer';
        clmwrapper2.ConAddress = 'Street 123';
        clmwrapper2.ConPincode = '532-189';
        clmwrapper2.ConCountry = 'US';
        clmwrapper2.ConCity = 'New York';
        clmwrapper2.ConPhone = '987654321';
        clmwrapper2.ConEmail = 'test@gmail.com';
        clmwrapper2.ConExtended = 'Uedc231!m';
        clmwrapper2.SellingShipToName = 'Selling Dealer TestName';
        clmwrapper2.SellingShipToAddress= 'Selling Dealer Test Address';
        clmwrapper2.SellingShipToZipCode= '123454';
        clmwrapper2.SellingShipToCity= 'Selling Dealer Test City';
        clmwrapper2.SellingShipToCountry= 'US';
        clmwrapper2.SellingShipToSAP= '100744455';
        clmwrapper2.SellingSoldToName = 'Selling Dealer sold Name';
        clmwrapper2.SellingSoldToAddress= 'Selling Dealer sold Add';
        clmwrapper2.SellingSoldToZipCode= '123454';
        clmwrapper2.SellingSoldToCity= 'Selling Dealer sold city';
        clmwrapper2.SellingSoldToCountry= 'US';
        clmwrapper2.SellingSoldToSAP= '100744455';
        clmwrapper2.symptomCode='114';
        clmwrapper2.sectionCode='1';
        clmwrapper2.defectCode='CTR';
        clmwrapper2.repairCode='1';
        clmwrapper2.conditionCode='C';
        clmwrapper2.BatchIdentification ='Batch12';
        clmwrapper2.ClaimIdentification ='ClaimId12';
        WC_claimscreen_utlityClass.SparePartWrapper sparePart = new WC_claimscreen_utlityClass.SparePartWrapper();
    	sparePart.PartNumber = 'ABC123';
    	sparePart.Quantity = 1;
        sparePart.claimable = true;
        sparePart.PartNumberDes = 'ABC123';
        sparePart.Position = '1';
        sparePart.Section = 'ABC123';
        sparePart.Defect = 'ABC123';
        sparePart.Repair = 'ABC123';
        sparePart.CurrencyIsoCode = 'USD';
        
    	clmwrapper2.spareParts = new List<WC_claimscreen_utlityClass.SparePartWrapper>{ sparePart };
        
        WC_claimscreen_utlityClass.additonalcostWrapper additonalcost = new WC_claimscreen_utlityClass.additonalcostWrapper();
        additonalcost.WC_Associated_Product_Group = '1';
        additonalcost.WC_Max_No_of_Units = 1;
        additonalcost.WC_Additional_Cost_Category = 'SC02';
        additonalcost.CurrencyIsoCode = 'USD';
        additonalcost.WC_Charging_Amount_Per_Unit = 2.9;
        additonalcost.WC_Quantity = 1;
        
        List<WC_claimscreen_utlityClass.additonalcostWrapper> acclst = new List<WC_claimscreen_utlityClass.additonalcostWrapper>{ additonalcost };
    	
        

        
        
        
        Test.startTest();
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            clm = WC_claimscreen_utlityClass.saveClaim(clmwrapper);
            System.assertEquals(clm != null,true);
            
            clmR = WC_claimscreen_utlityClass.saveClaim(clmwrapper2);
            System.assertEquals(clm != null,true);
            
            wc_Claim__c cm = WC_claimscreen_utlityClass.editClaim(clm.id);
            System.assertEquals(cm != null,true);
            
            string str = WC_claimscreen_utlityClass.updateClaim(clm.id,clmwrapper,'SaveCalled');
            System.assertEquals(str != null,true);
            string str2 = WC_claimscreen_utlityClass.updateClaim(clm.id,clmwrapper2,'SaveCalled');
            System.assertEquals(str2 != null,true);
            string str3 = WC_claimscreen_utlityClass.updateClaim(clm.id,clmwrapper,null);
            System.assertEquals(str3 != null,true);
            
            List<Q_R_Symptom_Coding__c> qrlst = WC_claimscreen_utlityClass.getQRSymptomCodingWithMAGC('5010');
            System.assertEquals(qrlst.size() == 0,true);
            
            string eml = WC_claimscreen_utlityClass.fetchJanrainConsumerData('Vinod3343@gmail.com',lstClaimRecs[0].WC_Product_Model__r.Name);
            System.assertEquals(eml != null,true);
            
            
            Master_Product__c mp = WC_claimscreen_utlityClass.msterproductDetails(lstClaimRecs[0].WC_Product_Model__c);
            System.assertEquals(mp != null,true);
            
            List<Q_R_Symptom_Coding__c> qrlstt = WC_claimscreen_utlityClass.getQRSymptomCodingRecords(lstClaimRecs[0].WC_Product_Model__c);
            System.assertEquals(qrlstt.size() == 0,true);
            
            User loggedUser = WC_claimscreen_utlityClass.fetchUser();
            System.assertEquals(loggedUser != null,true); 
            
            List<Account> claimerAccounts = WC_claimscreen_utlityClass.fetchClaimer1(lstClaimRecs[0].WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c);
            System.assertEquals(claimerAccounts.size() != 0,true); 
            
            List<Account> claimerAccountRecords = WC_claimscreen_utlityClass.fetchClaimer();
            System.assertEquals(claimerAccountRecords.size() != 0,true);
            
            List<Master_product__c> productRecords = WC_claimscreen_utlityClass.fetchProducts(lstClaimRecs[0].WC_Product_Model__r.Name);
            System.assertEquals(productRecords.size() != 0,true);
            
            List<Master_product__c> exchangeProducts = WC_claimscreen_utlityClass.fetchProductsExch(lstClaimRecs[0].WC_Product_Model__r.Name, lstClaimRecs[0].WC_Product_Model__r.Business_Group_Code__c);
            
            List<Map<String, String>> countryRecords = WC_claimscreen_utlityClass.fetchCountry();
            System.assertEquals(countryRecords.size() != 0,true);
            
			List<WC_Price_Sales_Area__c> priceSalesAreaRecord = WC_claimscreen_utlityClass.getPriceSalesAreas('IN','78');
           
            List<Map<String, String>> fetchAssProGrp1 = WC_claimscreen_utlityClass.fetchAssProGrp(lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c,lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c,'US',clm.WC_claimtype__c,lstClaimRecs[0].WC_Product_Model__c);
            
            List<Map<String, String>> fetchAssProGrp2 = WC_claimscreen_utlityClass.fetchAssProGrp(lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c,lstClaimRecs[0].WC_Dealer_Sold_To_Identification__c,'US',clmR.WC_claimtype__c,lstClaimRecs[0].WC_Product_Model__c);
            
            List<WC_Contact_Us__mdt> fetchContactUs = WC_claimscreen_utlityClass.fetchContactUsData();
            
            boolean safetycheckValue = WC_claimscreen_utlityClass.safetycheck('Pain','EN');
            System.assertEquals(safetycheckValue,false);
            
            String actId = WC_claimscreen_utlityClass.fetchActId();            
            List<WC_Claim_Additional_Cost_Category__c> add = WC_claimscreen_utlityClass.saveCostCategories(acclst,clm.Id, '');            
            List<WC_Voucher__c> voucherRecords = WC_claimscreen_utlityClass.fetchVoucher('000');
            WC_claimscreen_utlityClass.createRecords(clm, true);
            map<String,object> claimDetail = WC_claimscreen_utlityClass.claimDetails(clm.Id);
            List<String> claimIds = new List<String>{clm.Id};
			WC_claimscreen_utlityClass.updateCaseIdsonClaim(claimIds);

            
        }
        Test.stopTest();
    }
}