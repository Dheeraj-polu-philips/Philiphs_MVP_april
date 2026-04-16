/*===================================================================================================================
*Class			  :  B2C_DA_Utility
*Author           :  Abhinaba Poddar
*Version		  :	 1.0
*Description      :  US869859 - This class is written to create test data for B2C_DA test classes
*Created Date     :  12-Oct-2020
*Date Modified             Modified By             Description of the update
11-Nov-2020             Abhinaba Poddar         Added methods to set up test data for DA Workshop case assignment
												as per US1009071
=====================================================================================================================*/
@isTest
public with sharing class B2C_DA_Utility {
	
	public static List<Knowledge_Article__kav> articlesToBeUpdated_Draft = new List<Knowledge_Article__kav>();
	public static List<Knowledge_Article__kav> articlesToBeUpdated_Published = new List<Knowledge_Article__kav>();
	public static List<Knowledge_Article__kav> articlesToBeTranslated_Published = new List<Knowledge_Article__kav>();
	public static List<String> Translated_ArticlesLst = new List<String>();
	public static String PublishedTranslated_articleId = '';
		
    public static List<Knowledge_Article__kav> createDraftArticles() {

        // create 10 draft articles
        for (Integer i=0;i<5;i++) {
            articlesToBeUpdated_Draft.add(new Knowledge_Article__kav(Title='DRAFT_Test_DA_Migration_ '+i, 
                UrlName='DRAFT-Test-DA-Migration-'+i, Grant_Group__c='Philips', Business_Group_Code__c = '9042', Language = 'en_US', Owner__c = Userinfo.getUserid(), Article_category__c = 'Instructions', Issue_Type__c = 'Repair'));
        }
		
		for (Integer i=0;i<5;i++) {
            articlesToBeUpdated_Draft.add(new Knowledge_Article__kav(Title='DRAFT_Test_DomApp_Migration_ '+i, 
                UrlName='DRAFT-Test-DomApp-Migration-'+i, Grant_Group__c='Philips', Business_Group_Code__c = '9051', Language = 'en_US', Owner__c = Userinfo.getUserid(), Article_category__c = 'Instructions', Issue_Type__c = 'Repair'));
        }
        return articlesToBeUpdated_Draft;
	}

	public static List<Knowledge_Article__kav> createPublishedArticles() {
		// create 10 published articles
        for (Integer i=0;i<5;i++) {
            articlesToBeUpdated_Published.add(new Knowledge_Article__kav(Title='PUBLISHED_Test_DA_Migration_ '+i, 
                UrlName='PUBLISHED-Test-DA-Migration-'+i, Grant_Group__c='Philips', Business_Group_Code__c = '9042', Language = 'en_US', Owner__c = Userinfo.getUserid(), Article_category__c = 'Instructions', Issue_Type__c = 'Repair'));
        }
		
		for (Integer i=0;i<5;i++) {
            articlesToBeUpdated_Published.add(new Knowledge_Article__kav(Title='PUBLISHED_Test_DomApp_Migration_ '+i, 
                UrlName='PUBLISHED-Test-DomApp-Migration-'+i, Grant_Group__c='Philips', Business_Group_Code__c = '9051', Language = 'en_US', Owner__c = Userinfo.getUserid(), Article_category__c = 'Instructions', Issue_Type__c = 'Repair'));
        }
        return articlesToBeUpdated_Published;
	}
	
	public static List<Knowledge_Article__kav> createTranslatedArticles(List<Knowledge_Article__kav> articleLst) {
        
        for(Knowledge_Article__kav k: articleLst){
            k.Grant_Group__c = 'Philips';
            k.Article_category__c = 'Instructions';
            k.Issue_Type__c = 'Repair';
            k.Owner__c = Userinfo.getUserId();
            
            if(k.Title.contains('DomApp')){
                k.Business_Group_Code__c = '9051';
            }
            else{
                k.Business_Group_Code__c = '9042';
            }
            
            articlesToBeTranslated_Published.add(k);
        }
        
        return articlesToBeTranslated_Published;
    }    
	
    //UTILITY CLASS FOR TEST CLASS OF RMS INTEGRATTION - STARTS HERE
    
	public static case case1forRMS = new case();
    public static account account1forRMS = new account();
    public static asset asset1forRMS = new asset();
	public static case case2forRMS = new case();
    public static account account2forRMS = new account();
    public static asset asset2forRMS = new asset();
    public static product2 productforRMS = new product2();
    public static contact contactforRMS= new contact();
    public static B2C_CountrySettings__c csforRMS = new B2C_CountrySettings__c();
    
	//Creating product type to pass data
    public static product2 createproducttype()
  	  {
        productforRMS.Name='Testproduct';
        productforRMS.Product_Country__c='India';
        return productforRMS;
   	 }
    //Create two account type to check data passing through Business Acc and Personal Acc.
      public static account createaccounttype1() 
     {
        Id accRecTyp = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Business Account').getRecordTypeId();
        account1forRMS.Name='Testname';
        account1forRMS.RecordTypeId=accRecTyp;
        account1forRMS.Type='Workshop';  
 		account1forRMS.Inactive__c=False;
        account1forRMS.Billing_Street__c='Teststreetc';
        account1forRMS.BillingStreet='Teststreet';
        account1forRMS.Billing_House_Number__c='1234';
        account1forRMS.BillingCity='Testcity';
        account1forRMS.BillingStateCode='BR';
        account1forRMS.Billing_Township_Borough_Municipality__c='Testtownship';
        account1forRMS.Phone='1234567890';
        account1forRMS.Other_Email__c='Testemail@test.com';
        account1forRMS.BillingPostalCode='123456';
        account1forRMS.BillingCountry='India';
        account1forRMS.BillingCountryCode='IN';
        account1forRMS.Legacy_Id__c = '112144';
        account1forRMS.Website = 'www.testfactory.com';
        return account1forRMS;
	}
    //Create two account type to check data passing through Business Account and Personal Account.
     public static account createaccounttype2() 
     {
        Id accRecTyp2 = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        account2forRMS.FirstName='Testfirst';
        account2forRMS.LastName='Testlast';
        account2forRMS.RecordTypeId=accRecTyp2;
        account2forRMS.Type='Workshop';  
        account2forRMS.Inactive__c=False;
        account2forRMS.Phone='1234567890';
        account2forRMS.Other_Email__c='Testemail@test.com';
        account2forRMS.ShippingCountry='India';
        account2forRMS.ShippingCountryCode='IN';
        account2forRMS.Shipping_Street__c='Testshipstreet';
        account2forRMS.ShippingStreet='Testshipstreet';
        account2forRMS.Shipping_House_Number__c='321';
        account2forRMS.ShippingPostalCode='654321';
        account2forRMS.ShippingCity='Testcity';
        account2forRMS.ShippingStateCode='KA';
        account2forRMS.Shipping_Township_Borough_Municipality__c='Testtownship';
        account2forRMS.PersonHomePhone='0987654321';
        account2forRMS.Tax_Number__c='Testtax';
        account2forRMS.PersonEmail='Testpersonemail@test.com';
        return account2forRMS;
	}
    //Assigning Assets for both accounts
    public static asset createassettype1()
    {
        asset1forRMS.Name='Testasset';
        asset1forRMS.AccountId=account1forRMS.Id;
        return asset1forRMS;
    }
     public static asset createassettype2()
    {
        asset2forRMS.Name='Testasset';
        asset2forRMS.AccountId=account2forRMS.Id;
        return asset2forRMS;
    }
    //Contact Data for formula field of countries
        public static contact createcontacttype()
    {
        contactforRMS.OtherCountry='India';
        contactforRMS.OtherCountryCode='IN';
        contactforRMS.LastName='Testlastname';
        return contactforRMS;
    }
   //Create two case types to check data passing through Business/Personal Account and different Work_Order_Warranty__c states.
	 public static case createcasetype1() 
     {
        //recordType prodRT = [SELECT Id FROM RecordType WHERE sObjectType='Case' AND Name='Products'];
        Id caseRecTyp = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        case1forRMS.RecordTypeId=caseRecTyp; 
       // case1forRMS.Replacement_Order_Number__c='Ro7382';
        case1forRMS.RO_Sales_Info__c='xyz12345';
        case1forRMS.Exchange_By_Model__c=productforRMS.Id;
        case1forRMS.Service_Scenario__c='Exchange';
        case1forRMS.Error_Description__c='not working';
        case1forRMS.RO_Sold_To__c='xyz';
        case1forRMS.RO_Ship_To__c='zyx';
        case1forRMS.Currency_Code__c='INR';
        case1forRMS.Consumer_Contribution_Amount__c=10000;
        case1forRMS.Workshop__c=account1forRMS.Id;
        case1forRMS.AssetId=asset1forRMS.Id;
        case1forRMS.Replacement_Order_Status__c='I12 – General System Error';
    	case1forRMS.Work_Order_Type__c='Repair';
        case1forRMS.Work_Order_Warranty__c='In Warranty';
        case1forRMS.Internal_Comments__c='Testinternalcomment';
        case1forRMS.External_Comments__c='Testexternalcomment';
        case1forRMS.Work_Order_Description__c='Testworkorderdesc';
        case1forRMS.Case_Reason__c='Repair/WorkOrder';
        case1forRMS.Ship_To_Consumer__c=true;
        case1forRMS.AccountId=account1forRMS.Id;
        case1forRMS.ContactId=contactforRMS.Id;
        return case1forRMS;
	}
   
     public static case createcasetype2() 
     {
        //recordType prodRT = [SELECT Id FROM RecordType WHERE sObjectType='Case' AND Name='Products'];
        Id caseRecTyp2 = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Products').getRecordTypeId();
        case2forRMS.RecordTypeId=caseRecTyp2; 
        case2forRMS.Replacement_Order_Number__c='Ro7382';
        case2forRMS.RO_Sales_Info__c='xyz12345';
        case2forRMS.Exchange_By_Model__c=productforRMS.Id;
        case2forRMS.Service_Scenario__c='Exchange';
        case2forRMS.Error_Description__c='not working';
        case2forRMS.RO_Sold_To__c='xyz';
        case2forRMS.RO_Ship_To__c='zyx';
        case2forRMS.Currency_Code__c='INR';
        case2forRMS.Consumer_Contribution_Amount__c=10000;
        case2forRMS.Workshop__c=account2forRMS.Id;
        case2forRMS.AssetId=asset2forRMS.Id;
        case2forRMS.Replacement_Order_Status__c='I12 – General System Error';
    	case2forRMS.Work_Order_Type__c='Repair';
        case2forRMS.Work_Order_Warranty__c='Out of Warranty';
        case2forRMS.Internal_Comments__c='Testinternalcomment';
        case2forRMS.External_Comments__c='Testexternalcomment';
        case2forRMS.Work_Order_Description__c='Testworkorderdesc';
        case2forRMS.Case_Reason__c='Repair/WorkOrder';
        case2forRMS.Ship_To_Consumer__c=false;
        case2forRMS.AccountId=account2forRMS.Id;
        case2forRMS.ContactId=contactforRMS.Id;

        return case2forRMS;
	}
    //Custom Setting Method to fetch details of B2C_CountrySettings__c for passing after case creation.
     public static B2C_CountrySettings__c createcountrysettings()
     {         
               csforRMS.Name='IN';     
               csforRMS.Order_Interface__c='SAP PIL';
               csforRMS.InWarranty_OrderType__c='YBFF';
               csforRMS.Conditions_InWarranty__c='&#124;';
               csforRMS.InWarranty_StorageLocation__c='SERV';
               csforRMS.OutOfWarranty_orderType__c='Testout';
               csforRMS.Conditions_OutOfWarranty__c='Testcond';
               csforRMS.OutOfWarranty_StorageLocation__c='Teststore';
               csforRMS.OutOfWarranty_OTC_Number__c='Testwarr';
               csforRMS.InWarranty_OTC_Number__c='xyz';
               return csforRMS;
     }
	//UTILITY CLASS FOR TEST CLASS OF RMS INTEGRATTION - ENDS HERE
	
    //US1009071:Added below methods - START
    //this method will create a DA specific test product
	public static product2 get_DA_WOProd()
    {
        Product2 wOProd = new Product2();
        wOProd.name = 'TestDAProduct';
        wOProd.Product_Country__c = 'NL';
		wOProd.Business_Group_Code__c = '9042';
        return wOProd;
    }
    
    //this method will create a DA specific test product with Group Codes 
    public static product2 get_DA_WOProdnew()
    {
        Product2 wOProd = new Product2();
        wOProd.name = 'TestDAProduct1';
        wOProd.Product_Country__c = 'NL';
		wOProd.Group_Code__c = 'HOUSEHOLD_PRODUCTS_GR';
        return wOProd;
    }
	
    //this method will create a non-DA specific test product
	public static product2 get_PH_WOProd()
    {
        Product2 wOProd = new Product2();
        wOProd.name = 'TestPHProduct';
        wOProd.Product_Country__c = 'NL';
		wOProd.Business_Group_Code__c = '9021';
        return wOProd;
    }
	
    //this method will create a Workorder request
	public static B2C_WorkOrderClass.WorkOrderWrapperObject getWOInfo(B2C_WorkOrderClass.WorkOrderWrapperObject woInfo, Account workShop, product2 prod, String incidentNumber, String serialNumber, String custGroup, boolean populateAttachmentURL)
    {
        woInfo.mainDataBatchDocumenttype= 'ORD';
        woInfo.mainDataManufacturerCountryID = 'NL';
        woInfo.mainDataIncidentNumberWorkshop = incidentNumber;
        woInfo.mainDataCustomerIDCall = workShop.Name;
        woInfo.productDataProductTypeNumber = prod.Name;
        woInfo.productDataSerialNumber = serialNumber;
        woInfo.productDataPurchaseDate = '10/28/2020';
        woInfo.statusDataDescription = 'C35 – Notification';
        woInfo.statusDataCommentExternal = 'Test';
        woInfo.statusDataCommentInternal = 'Test';
        woInfo.statusDataConsumerStateDescription = 'Order is created';
        woInfo.workshopAddressDataName = workShop.Name;
        woInfo.workshopAddressDataStreet = 'WSBillStreet';
        woInfo.workshopAddressDataZipcode = 'WSBillZip';
        woInfo.workshopAddressDataCity = 'Eindhoven';
        woInfo.workshopAddressDataContactPhone = '975312468';
        woInfo.workshopAddressDataContactEMail = 'jairaj.jadhav@wipro.com';
        woInfo.workshopAddressDataIdentificationNumber = workShop.Legacy_Id__c;
        woInfo.ownerAddressDataCustomerGroup = custGroup;
        woInfo.ownerAddressDataSalutation = 'Mr.';
		woInfo.repairDataTypeOfOrder = 'YBFF';
        woInfo.repairDataHandlingType = 'Home Service';
        woInfo.repairDataOriginCreationDate = '2020-11-10 18:39:51';
        woInfo.repairDataRepairPreferredAppointmentDate = '11/17/2020';
        woInfo.repairDataRepairPreferredAppointmentInfo = 'ABC123';
        woInfo.repairDataErrorConditionCode = 'ERRC001';
        woInfo.repairDataErrorDescription = 'First level error';
        woInfo.repairDataErrorSymptomCode = 'SC001';
        woInfo.repairDataErrorRepairCode = 'RP001';
        woInfo.repairDataHandlingCustomerGroup = custGroup;
        woInfo.statusDataState = 'In Progress';
        woInfo.statusDataTimeStamp = '2020-11-11 18:39:51';
        woInfo.returnLogDataTransportDataUniqueOrderID = '1234567';
        woInfo.returnLogDataTransportDataForwarderData = 'ABC';
        woInfo.ownerAddressDataIdentificationNumber = '843289';
        woInfo.recipientLogAddressDataIdentificationNumber = '8432892';
        woInfo.productDataExtendedGuaranteeNumber = '15210';
        woInfo.productDataExtendedGuaranteeNumberProof = 'Guarantee Card';
        woInfo.ownerAddressDataName = 'Person';
        woInfo.ownerAddressDataFirstName = 'Alice';
        woInfo.ownerAddressDataStreet = 'ACCHomeStreet';
        woInfo.ownerAddressDataZipcode = '110222';
        woInfo.ownerAddressDataCity = 'Amsterdam';
        woInfo.ownerAddressDataCountry = 'BR';
        woInfo.ownerAddressDataContactPerson = 'Alice Person';
        woInfo.ownerAddressDataContactPhone = '86421357';
        woInfo.ownerAddressDataContactEMail = 'jairaj_test.jadhav@philips.com';
        woInfo.ownerAddressDataContactFax = '86421357990';
        woInfo.ownerAddressDataContactPhone2 = '86421358';
        woInfo.ownerAddressDataSocialFiscalnumber = '14441890';
        woInfo.ownerAddressDataState = 'BR|RJ';
        woInfo.ownerAddressDataStreetNo = '155';
        woInfo.ownerAddressDataLanguage = 'ENU';
        woInfo.repairDataConsumerDataConsent = 'Not Asked';
        
        if(populateAttachmentURL){
            woInfo.attachmentDataURL = 'http://simplicity.servilux.be/OrderStatus.aspx?OrderNo=SORD15019923';
        }
        return woInfo;
    }

    public static set<B2C_DA_BusinessGroupCodes__mdt> fetch_DA_BGCodes(){
        List<B2C_DA_BusinessGroupCodes__mdt> lst_DA_BGCodes = [Select Business_Group_Code__c From B2C_DA_BusinessGroupCodes__mdt limit 50];
        Set<B2C_DA_BusinessGroupCodes__mdt> set_DA_BGCodes = new Set<B2C_DA_BusinessGroupCodes__mdt>();
        set_DA_BGCodes.addAll(lst_DA_BGCodes);
        return set_DA_BGCodes;
    }
    //US1009071:Added below methods - END
     public static Product2 getsplitDA(){
        Product2 wOProd = new Product2();
        wOProd.name = 'TestDAProduct1';
        wOProd.Product_Country__c = 'NL';
		wOProd.Group_Code__c = 'HOUSEHOLD_PRODUCTS_GR';
        
        return wOProd;
    }
    public static Product2 getsplitDA1(){
        Product2 wOProd = new Product2();
        wOProd.name = 'TestDAProduct12';
        wOProd.Product_Country__c = 'NL';
		wOProd.Group_Code__c = 'KITCHEN_APPLIANCES_GR';
        
        return wOProd;
    }
    public static Product2 getsplitDA2(){
        Product2 wOProd = new Product2();
        wOProd.name = 'TestDAProduct13';
        wOProd.Product_Country__c = 'NL';
		wOProd.Group_Code__c = 'SUA_COZINHA_GR';
        
        return wOProd;
    }
    
    public static DA_PH_Split_Products__c splitSetting()
    {
        DA_PH_Split_Products__c d = new DA_PH_Split_Products__c();
            d.Product_Field_API_Name__c= 'Group_Code__c';
            d.Product_Field_API_Values__c='HOUSEHOLD_PRODUCTS_GR';
            d.Name='100';
            return d;
    }
}