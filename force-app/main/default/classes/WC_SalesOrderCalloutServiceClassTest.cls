/*===================================================================================
* Class :           WC_SalesOrderCalloutServiceClassTest 
* Author :          Nancy Gopale
* Version :         1.0
* Description :     Test class for WC_SalesOrderCalloutServiceClass
* Created Date :    16-Nov-2024
* Iteration :       1 
* Date Modified             Modified By             Description of the update
==================================================================================*/
/*
* description  Test class for WC_SalesOrderCalloutServiceClass
*/
@isTest
public class WC_SalesOrderCalloutServiceClassTest {
        public static final string claimup ='Claim has been updated'; 

	/*
	* description  Utility method to create mock Claim record
	*/
	@TestSetup
	static void  setupTestData() {
		List<WC_Claim__c> claimList= WC_TestDataFactory.createClaim(false,1);
		claimList[0].WC_Claim_Country__c = 'US';
		claimList[0].wc_ClaimType__c ='E';
		claimlist[0].WC_Eligible_for_RIW__c=false;
		claimlist[0].SO_Request_sent_to_SAP__c='';
		claimlist[0].WC_Exchange_Domain__c='AD_NL5A_ES5A_04_NLB0_NL04';
		claimlist[0].WC_Credit_Domain__c='AD_NL5A_ES5A_04_NLB0_NL04';
		claimlist[0].WC_Return_Domain__c='AD_NL5A_ES5A_04_NLB0_NL04';
		claimlist[0].WC_Consumer_Name__c='Test1';
		claimlist[0].WC_Consumer_Address2__c='Test1';
		claimlist[0].WC_Consumer_Address__c='Test1';
		claimlist[0].WC_Consumer_Region__c='Test1';
		claimlist[0].WC_Consumer_District__c='Test1';
		claimlist[0].WC_Consumer_Country__c='Test1';
		claimlist[0].WC_Consumer_Zip_Code__c='Test1';
		claimlist[0].WC_Consumer_City__c='Test1';
		claimlist[0].WC_Consumer_Phone_Number__c='Test1';
		claimlist[0].WC_Consumer_EmailAddr__c='Test1';
		claimlist[0].WC_RTA_Lang_cntct_person__c='Test1';
		claimlist[0].WC_Claim_Class__c='CC09';
		claimlist[0].WC_Claim_type__c='CT01';
		insert claimList;
		Account shipto = [SELECT Id, Wc_language__c FROM ACcount WHERE Id=:claimList[0].WC_Dealer_Ship_To_Identification__c LIMIT 1];
		shipto.Wc_language__c='en';
		update shipto;
		List<WC_Transaction_Type__c> trans= new List<WC_Transaction_Type__c>();
		WC_Transaction_Type__c objTT = new WC_Transaction_Type__c();
		objTT.WC_Claim_Class__c='CC09';
		objTT.WC_Claim_type__c='CT01';
		objTT.WC_Special_Account_Assignment__c='001';
		trans.add(objTT);
		insert trans;
		List<WC_CalloutConfigurations__c> lstCC=new List<WC_CalloutConfigurations__c>();
		lstCC=createCalloutConfig(True);
	}
	/*
	* description  Mock class to simulate HTTP responses for callouts
	*/
	@isTest
	static void testWC_claimupdates() {
		user testUser=[SELECT Id, Name FROM user WHERE Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			WC_Claim__c updatedClaims = [SELECT id,WC_FOC_Exclusion__c,WC_Credit_Exclusion__c,WC_RIW_Exclusion__c,WC_Exchange_by_Product__r.Name,
			WC_Dealer_Ship_To_Identification__r.Wc_language__c,WC_Dealer_Ship_To_Identification__r.id	
										 ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,
                                         WC_Credit_Domain__c,WC_ClaimType__c,Account__r.WC_Claimer_Reference_Id__c
										 ,WC_Batch_Reference_ID__c,WC_Claim_Reference_ID__c,WC_Your_Reference__c,
                                         Name,Account__r.WC_Claimer_Id__c,WC_Exchange_Domain__c
										 ,WC_Exchange_Product_to_consumer__c,WC_Claim_number__c,WC_Total_Credit_Amount__c,
                                         CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,
										 WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,WC_Consumer_Region__c,
                                         WC_Consumer_Zip_Code__c,WC_Consumer_City__c,
										 WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,
                                         WC_Consumer_EmailAddr__c,WC_RTA_Lang_cntct_person__c
										 ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
                                         WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c
										 ,WC_Claim_Class__c,WC_12_CN_Number__c,WC_Derived_Purchase_Date__c,
                                         WC_Special_Account_Assignment__c,SO_Request_sent_to_SAP__c FROM WC_Claim__c  LIMIT 1];
			updatedClaims.WC_ClaimType__c='E';
			updatedClaims.WC_Eligible_for_RIW__c=false;
			updatedClaims.SO_Request_sent_to_SAP__c='';
			updatedclaims.WC_FOC_Exclusion__c=false;
			updatedclaims.WC_Credit_Exclusion__c=false;
			updatedclaims.WC_RIW_Exclusion__c=false;
			updatedClaims.WC_Exchange_Product_to_consumer__c=false;
			update updatedClaims;
			Assert.areEqual('E',updatedClaims.WC_ClaimType__c,claimup);
			String claimId = updatedClaims.Id;
			string claimtype=updatedClaims.WC_ClaimType__c;
			Boolean riw=updatedClaims.WC_Eligible_for_RIW__c;
			string soreqsap=updatedClaims.SO_Request_sent_to_SAP__c;
			boolean focexcl=updatedclaims.WC_FOC_Exclusion__c;
			boolean creditexcl=updatedclaims.WC_Credit_Exclusion__c;
			boolean riwexcl=updatedclaims.WC_RIW_Exclusion__c;
			Test.setMock(HttpCalloutMock.class, new WC_SalesOrderCalloutResTest(true)); // actual API
			Test.startTest();
			WC_SalesOrderCalloutServiceClass.InputVariables req1= new WC_SalesOrderCalloutServiceClass.InputVariables();
			req1.claimid=claimId;
			req1.claimtype=claimtype;
			req1.riw=riw;
			req1.soreqsap=soreqsap;
			req1.focexclusion=focexcl;
			req1.creditexclusion=creditexcl;
			req1.riwexclusion=riwexcl;
			List<WC_SalesOrderCalloutServiceClass.InputVariables> input =new List<WC_SalesOrderCalloutServiceClass.InputVariables>{req1};
			WC_SalesOrderCalloutServiceClass.getResponseForSalesOrder(input);
			Test.stopTest();
		}
	}
	/*
	* description  Test method to test updates to claim
	*/
	@isTest
	static void testWC_claimupdates1() {
		user testUser=[SELECT Id, Name FROM user WHERE Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			WC_Claim__c updatedClaims = [SELECT id,WC_FOC_Exclusion__c,WC_Credit_Exclusion__c,WC_RIW_Exclusion__c,
                                         WC_Exchange_by_Product__r.Name,WC_Dealer_Ship_To_Identification__r.Wc_language__c,
                                         WC_Dealer_Ship_To_Identification__r.id	
										 ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,
                                         WC_Credit_Domain__c,WC_ClaimType__c,Account__r.WC_Claimer_Reference_Id__c
										 ,WC_Batch_Reference_ID__c,WC_Claim_Reference_ID__c,WC_Your_Reference__c,
                                         Name,Account__r.WC_Claimer_Id__c,WC_Exchange_Domain__c
										 ,WC_Exchange_Product_to_consumer__c,WC_Claim_number__c,WC_Total_Credit_Amount__c,
                                         CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,
										 WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,
                                         WC_Consumer_Region__c,WC_Consumer_Zip_Code__c,WC_Consumer_City__c,
										 WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,
                                         WC_Consumer_EmailAddr__c,WC_RTA_Lang_cntct_person__c
										 ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
                                         WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c
										 ,WC_Claim_Class__c,WC_12_CN_Number__c,WC_Derived_Purchase_Date__c,
                                         WC_Special_Account_Assignment__c,SO_Request_sent_to_SAP__c FROM WC_Claim__c LIMIT 1];
			updatedClaims.WC_ClaimType__c='1';
			updatedClaims.WC_Eligible_for_RIW__c=false;
			updatedClaims.SO_Request_sent_to_SAP__c='';
			updatedclaims.WC_FOC_Exclusion__c=false;
			updatedclaims.WC_Credit_Exclusion__c=false;
			updatedclaims.WC_RIW_Exclusion__c=false;
			updatedClaims.WC_Exchange_Product_to_consumer__c=false;
			update updatedClaims;
			Assert.areEqual('1',updatedClaims.WC_ClaimType__c,claimup);
			String claimId = updatedClaims.Id;
			string claimtype=updatedClaims.WC_ClaimType__c;
			Boolean riw=updatedClaims.WC_Eligible_for_RIW__c;
			string soreqsap=updatedClaims.SO_Request_sent_to_SAP__c;
			boolean focexcl=updatedclaims.WC_FOC_Exclusion__c;
			boolean creditexcl=updatedclaims.WC_Credit_Exclusion__c;
			boolean riwexcl=updatedclaims.WC_RIW_Exclusion__c;          
			Test.setMock(HttpCalloutMock.class, new WC_SalesOrderCalloutResTest(false)); 
			Test.startTest();
			WC_SalesOrderCalloutServiceClass.InputVariables req1= new WC_SalesOrderCalloutServiceClass.InputVariables();
			req1.claimid=claimId;
			req1.claimtype=claimtype;
			req1.riw=riw;
			req1.soreqsap=soreqsap;
			req1.focexclusion=focexcl;
			req1.creditexclusion=creditexcl;
			req1.riwexclusion=riwexcl;
			List<WC_SalesOrderCalloutServiceClass.InputVariables> input =new List<WC_SalesOrderCalloutServiceClass.InputVariables>{req1};
			WC_SalesOrderCalloutServiceClass.getResponseForSalesOrder(input);
			Test.stopTest();
		}
	}
	/*
	* description  Test method to test updates to claim - 2
	*/
	@isTest
	static void testWC_claimupdates2() {
		user testUser=[SELECT Id, Name FROM user WHERE Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			WC_Claim__c updatedClaims = [SELECT id,WC_FOC_Exclusion__c,WC_Credit_Exclusion__c,WC_RIW_Exclusion__c,
                                         WC_Exchange_by_Product__r.Name,WC_Dealer_Ship_To_Identification__r.Wc_language__c,
                                         WC_Dealer_Ship_To_Identification__r.id	
										 ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,WC_Credit_Domain__c,
                                         WC_ClaimType__c,Account__r.WC_Claimer_Reference_Id__c
										 ,WC_Batch_Reference_ID__c,WC_Claim_Reference_ID__c,WC_Your_Reference__c,Name,
                                         Account__r.WC_Claimer_Id__c,WC_Exchange_Domain__c
										 ,WC_Exchange_Product_to_consumer__c,WC_Claim_number__c,WC_Total_Credit_Amount__c,
                                         CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,
										 WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,
                                         WC_Consumer_Region__c,WC_Consumer_Zip_Code__c,WC_Consumer_City__c,
										 WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,
                                         WC_Consumer_EmailAddr__c,WC_RTA_Lang_cntct_person__c
										 ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
                                         WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c
										 ,WC_Claim_Class__c,WC_12_CN_Number__c,WC_Derived_Purchase_Date__c,
                                         WC_Special_Account_Assignment__c,SO_Request_sent_to_SAP__c FROM WC_Claim__c  LIMIT 1];
			updatedClaims.WC_ClaimType__c='1';
			updatedClaims.WC_Eligible_for_RIW__c=true;
			updatedClaims.SO_Request_sent_to_SAP__c='';
			updatedclaims.WC_FOC_Exclusion__c=false;
			updatedclaims.WC_Credit_Exclusion__c=false;
			updatedclaims.WC_RIW_Exclusion__c=false;
			updatedClaims.WC_Exchange_Product_to_consumer__c=false;
			update updatedClaims;
			Assert.areEqual('1',updatedClaims.WC_ClaimType__c,claimup);
			String claimId = updatedClaims.Id;
			string claimtype=updatedClaims.WC_ClaimType__c;
			Boolean riw=updatedClaims.WC_Eligible_for_RIW__c;
			string soreqsap=updatedClaims.SO_Request_sent_to_SAP__c;
			boolean focexcl=updatedclaims.WC_FOC_Exclusion__c;
			boolean creditexcl=updatedclaims.WC_Credit_Exclusion__c;
			boolean riwexcl=updatedclaims.WC_RIW_Exclusion__c;         
			Test.setMock(HttpCalloutMock.class, new WC_SalesOrderCalloutResTest(true)); // actual API
			Test.startTest();
			WC_SalesOrderCalloutServiceClass.InputVariables req1= new WC_SalesOrderCalloutServiceClass.InputVariables();
			req1.claimid=claimId;
			req1.claimtype=claimtype;
			req1.riw=riw;
			req1.soreqsap=soreqsap;
			req1.focexclusion=focexcl;
			req1.creditexclusion=creditexcl;
			req1.riwexclusion=riwexcl;
			List<WC_SalesOrderCalloutServiceClass.InputVariables> input =new List<WC_SalesOrderCalloutServiceClass.InputVariables>{req1};
			WC_SalesOrderCalloutServiceClass.getResponseForSalesOrder(input);
			Test.stopTest();
		}
	}
	/*
	* description  Test method to test updates to claim - 3
	*/
	@isTest
	static void testWC_claimupdates3() {
		user testUser=[SELECT Id, Name FROM user WHERE Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			WC_Claim__c updatedClaims = [SELECT id,WC_FOC_Exclusion__c,WC_Credit_Exclusion__c,WC_RIW_Exclusion__c,
                                         WC_Exchange_by_Product__r.Name,WC_Dealer_Ship_To_Identification__r.Wc_language__c,
                                         WC_Dealer_Ship_To_Identification__r.id	
										 ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,WC_Credit_Domain__c,
                                         WC_ClaimType__c,Account__r.WC_Claimer_Reference_Id__c
										 ,WC_Batch_Reference_ID__c,WC_Claim_Reference_ID__c,WC_Your_Reference__c,Name,
                                         Account__r.WC_Claimer_Id__c,WC_Exchange_Domain__c
										 ,WC_Exchange_Product_to_consumer__c,WC_Claim_number__c,WC_Total_Credit_Amount__c,
                                         CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,
										 WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,WC_Consumer_Region__c,
                                         WC_Consumer_Zip_Code__c,WC_Consumer_City__c,
										 WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,
                                         WC_Consumer_EmailAddr__c,WC_RTA_Lang_cntct_person__c
										 ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
                                         WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c
										 ,WC_Claim_Class__c,WC_12_CN_Number__c,WC_Derived_Purchase_Date__c,
                                         WC_Special_Account_Assignment__c,SO_Request_sent_to_SAP__c FROM WC_Claim__c  LIMIT 1];
			updatedClaims.WC_ClaimType__c='E';
			updatedClaims.WC_Eligible_for_RIW__c=true;
			updatedClaims.WC_SO_Request_Status__c='';
			updatedclaims.WC_FOC_Exclusion__c=false;
			updatedclaims.WC_Credit_Exclusion__c=false;
			updatedclaims.WC_RIW_Exclusion__c=false;
			updatedClaims.WC_Exchange_Product_to_consumer__c=false;
			update updatedClaims;
			Assert.areEqual('E',updatedClaims.WC_ClaimType__c,claimup);
			String claimId = updatedClaims.Id;
			string claimtype=updatedClaims.WC_ClaimType__c;
			Boolean riw=updatedClaims.WC_Eligible_for_RIW__c;
			string soreqsap=updatedClaims.SO_Request_sent_to_SAP__c;
			boolean focexcl=updatedclaims.WC_FOC_Exclusion__c;
			boolean creditexcl=updatedclaims.WC_Credit_Exclusion__c;
			boolean riwexcl=updatedclaims.WC_RIW_Exclusion__c;    
			Test.setMock(HttpCalloutMock.class, new WC_SalesOrderCalloutResTest(true)); // actual API
			Test.startTest();
			WC_SalesOrderCalloutServiceClass.InputVariables req1= new WC_SalesOrderCalloutServiceClass.InputVariables();
			req1.claimid=claimId;
			req1.claimtype=claimtype;
			req1.riw=riw;
			req1.soreqsap=soreqsap;
			req1.focexclusion=focexcl;
			req1.creditexclusion=creditexcl;
			req1.riwexclusion=riwexcl;
			List<WC_SalesOrderCalloutServiceClass.InputVariables> input =new List<WC_SalesOrderCalloutServiceClass.InputVariables>{req1};
			WC_SalesOrderCalloutServiceClass.getResponseForSalesOrder(input);
			Test.stopTest();
		}
	}
	/*
	* description  Test method to test updates to claim - 4
	*/
	@isTest
	static void testWC_claimupdates4() {
		user testUser=[SELECT Id, Name FROM user WHERE Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			WC_Claim__c updatedClaims = [SELECT id,WC_FOC_Exclusion__c,WC_Credit_Exclusion__c,WC_RIW_Exclusion__c,WC_Exchange_by_Product__r.Name,
                                         WC_Dealer_Ship_To_Identification__r.Wc_language__c,WC_Dealer_Ship_To_Identification__r.id	
										 ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,WC_Credit_Domain__c,
                                         WC_ClaimType__c,Account__r.WC_Claimer_Reference_Id__c
										 ,WC_Batch_Reference_ID__c,WC_Claim_Reference_ID__c,WC_Your_Reference__c,Name,
                                         Account__r.WC_Claimer_Id__c,WC_Exchange_Domain__c
										 ,WC_Exchange_Product_to_consumer__c,WC_Claim_number__c,WC_Total_Credit_Amount__c,
                                         CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,
										 WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,WC_Consumer_Region__c,
                                         WC_Consumer_Zip_Code__c,WC_Consumer_City__c,
										 WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,
                                         WC_Consumer_EmailAddr__c,WC_RTA_Lang_cntct_person__c
										 ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
                                         WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c
										 ,WC_Claim_Class__c,WC_12_CN_Number__c,WC_Derived_Purchase_Date__c,
                                         WC_Special_Account_Assignment__c,SO_Request_sent_to_SAP__c FROM WC_Claim__c  LIMIT 1];
			updatedClaims.WC_ClaimType__c='E';
			updatedClaims.WC_Eligible_for_RIW__c=false;
			updatedClaims.WC_SO_Request_Status__c='FOC';
			updatedClaims.WC_Exchange_Product_to_consumer__c=false;
			updatedclaims.WC_FOC_Exclusion__c=true;
			updatedclaims.WC_Credit_Exclusion__c=false;
			updatedclaims.WC_RIW_Exclusion__c=true;
			update updatedClaims;
			Assert.areEqual('E',updatedClaims.WC_ClaimType__c,claimup); 
			String claimId = updatedClaims.Id;
			string claimtype=updatedClaims.WC_ClaimType__c;
			Boolean riw=updatedClaims.WC_Eligible_for_RIW__c;
			string soreqsap=updatedClaims.SO_Request_sent_to_SAP__c;
			boolean focexcl=updatedclaims.WC_FOC_Exclusion__c;
			boolean creditexcl=updatedclaims.WC_Credit_Exclusion__c;
			boolean riwexcl=updatedclaims.WC_RIW_Exclusion__c;
			Test.startTest();
			WC_SalesOrderCalloutServiceClass.InputVariables req1= new WC_SalesOrderCalloutServiceClass.InputVariables();
			req1.claimid=claimId;
			req1.claimtype=claimtype;
			req1.riw=riw;
			req1.soreqsap=soreqsap;
			req1.focexclusion=focexcl;
			req1.creditexclusion=creditexcl;
			req1.riwexclusion=riwexcl;
			List<WC_SalesOrderCalloutServiceClass.InputVariables> input =new List<WC_SalesOrderCalloutServiceClass.InputVariables>{req1};
			WC_SalesOrderCalloutServiceClass.getResponseForSalesOrder(input);
			Test.setMock(HttpCalloutMock.class, new WC_SalesOrderCalloutResTest(true));
			Test.stopTest();
		}
	}
	/*
	* description  Test method to test updates to claim - 5
	*/
	@isTest
	static void testWC_claimupdates5() {
		user testUser=[SELECT Id, Name FROM user WHERE Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			WC_Claim__c updatedClaims = [SELECT id,WC_FOC_Exclusion__c,WC_Credit_Exclusion__c,WC_RIW_Exclusion__c,
                                         WC_Exchange_by_Product__r.Name,WC_Dealer_Ship_To_Identification__r.Wc_language__c,
                                         WC_Dealer_Ship_To_Identification__r.id	
										 ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,WC_Credit_Domain__c,
                                         WC_ClaimType__c,Account__r.WC_Claimer_Reference_Id__c
										 ,WC_Batch_Reference_ID__c,WC_Claim_Reference_ID__c,WC_Your_Reference__c,Name,Account__r.WC_Claimer_Id__c,
                                         WC_Exchange_Domain__c
										 ,WC_Exchange_Product_to_consumer__c,WC_Claim_number__c,WC_Total_Credit_Amount__c,
                                         CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,
										 WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,
                                         WC_Consumer_Region__c,WC_Consumer_Zip_Code__c,WC_Consumer_City__c,
										 WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,
                                         WC_Consumer_EmailAddr__c,WC_RTA_Lang_cntct_person__c
										 ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
                                         WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c
										 ,WC_Claim_Class__c,WC_12_CN_Number__c,WC_Derived_Purchase_Date__c,
                                         WC_Special_Account_Assignment__c,SO_Request_sent_to_SAP__c FROM WC_Claim__c  LIMIT 1];
			updatedClaims.WC_ClaimType__c='E';
			updatedClaims.WC_Eligible_for_RIW__c=false;
			updatedClaims.WC_SO_Request_Status__c='';
			updatedClaims.WC_Exchange_Product_to_consumer__c=false;
			updatedclaims.WC_FOC_Exclusion__c=true;
			updatedclaims.WC_Credit_Exclusion__c=false;
			updatedclaims.WC_RIW_Exclusion__c=true;
			update updatedClaims;
			Assert.areEqual('E',updatedClaims.WC_ClaimType__c,claimup);
			String claimId = updatedClaims.Id;
			string claimtype=updatedClaims.WC_ClaimType__c;
			Boolean riw=updatedClaims.WC_Eligible_for_RIW__c;
			string soreqsap=updatedClaims.SO_Request_sent_to_SAP__c;
			boolean focexcl=updatedclaims.WC_FOC_Exclusion__c;
			boolean creditexcl=updatedclaims.WC_Credit_Exclusion__c;
			boolean riwexcl=updatedclaims.WC_RIW_Exclusion__c;
			Test.startTest();
			WC_SalesOrderCalloutServiceClass.InputVariables req1= new WC_SalesOrderCalloutServiceClass.InputVariables();
			req1.claimid=claimId;
			req1.claimtype=claimtype;
			req1.riw=riw;
			req1.soreqsap=soreqsap;
			req1.focexclusion=focexcl;
			req1.creditexclusion=creditexcl;
			req1.riwexclusion=riwexcl;
			List<WC_SalesOrderCalloutServiceClass.InputVariables> input =new List<WC_SalesOrderCalloutServiceClass.InputVariables>{req1};
			WC_SalesOrderCalloutServiceClass.getResponseForSalesOrder(input);
			Test.setMock(HttpCalloutMock.class, new WC_SalesOrderCalloutResTest(false));
			Test.stopTest();
		}
	}
	/*
	* description  Test method to test updates to claim - 6
	*/
	@isTest
	static void testWC_claimupdates6() {
		user testUser=[SELECT Id, Name FROM user WHERE Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			WC_Claim__c updatedClaims = [SELECT id,WC_FOC_Exclusion__c,WC_Credit_Exclusion__c,WC_RIW_Exclusion__c,
                                         WC_Exchange_by_Product__r.Name,WC_Dealer_Ship_To_Identification__r.Wc_language__c,
                                         WC_Dealer_Ship_To_Identification__r.id	
										 ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,WC_Credit_Domain__c,
                                         WC_ClaimType__c,Account__r.WC_Claimer_Reference_Id__c
										 ,WC_Batch_Reference_ID__c,WC_Claim_Reference_ID__c,WC_Your_Reference__c,Name,
                                         Account__r.WC_Claimer_Id__c,WC_Exchange_Domain__c
										 ,WC_Exchange_Product_to_consumer__c,WC_Claim_number__c,WC_Total_Credit_Amount__c,
                                         CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,
										 WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,WC_Consumer_Region__c
                                         ,WC_Consumer_Zip_Code__c,WC_Consumer_City__c,
										 WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,WC_Consumer_EmailAddr__c,
                                         WC_RTA_Lang_cntct_person__c
										 ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
                                         WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c
										 ,WC_Claim_Class__c,WC_12_CN_Number__c,WC_Derived_Purchase_Date__c,
                                         WC_Special_Account_Assignment__c,SO_Request_sent_to_SAP__c FROM WC_Claim__c  LIMIT 1];
			updatedClaims.WC_ClaimType__c='1';
			updatedClaims.WC_Eligible_for_RIW__c=true;
			updatedClaims.SO_Request_sent_to_SAP__c='';
			updatedclaims.WC_FOC_Exclusion__c=false;
			updatedclaims.WC_Credit_Exclusion__c=true;
			updatedclaims.WC_RIW_Exclusion__c=true;
			updatedclaims.WC_Status__c='Wait';    
			updatedClaims.WC_Exchange_Product_to_consumer__c=false;
			update updatedClaims;
			Assert.areEqual('1',updatedClaims.WC_ClaimType__c,claimup);
			String claimId = updatedClaims.Id;
			string claimtype=updatedClaims.WC_ClaimType__c;
			Boolean riw=updatedClaims.WC_Eligible_for_RIW__c;
			string soreqsap=updatedClaims.SO_Request_sent_to_SAP__c;
			boolean focexcl=updatedclaims.WC_FOC_Exclusion__c;
			boolean creditexcl=updatedclaims.WC_Credit_Exclusion__c;
			boolean riwexcl=updatedclaims.WC_RIW_Exclusion__c;         
			Test.setMock(HttpCalloutMock.class, new WC_SalesOrderCalloutResTest(false)); // actual API
			Test.startTest();
			WC_SalesOrderCalloutServiceClass.InputVariables req1= new WC_SalesOrderCalloutServiceClass.InputVariables();
			req1.claimid=claimId;
			req1.claimtype=claimtype;
			req1.riw=riw;
			req1.soreqsap=soreqsap;
			req1.focexclusion=focexcl;
			req1.creditexclusion=creditexcl;
			req1.riwexclusion=riwexcl;
			List<WC_SalesOrderCalloutServiceClass.InputVariables> input =new List<WC_SalesOrderCalloutServiceClass.InputVariables>{req1};
			WC_SalesOrderCalloutServiceClass.getResponseForSalesOrder(input);
			Test.stopTest();
		}
	}
	/*
	* description  Test method to test updates to claim - 7
	*/
	@isTest
	static void testWC_claimupdates7(){
		user testUser=[SELECT Id, Name FROM user WHERE Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			WC_Claim__c updatedClaims = [SELECT id,WC_FOC_Exclusion__c,WC_Credit_Exclusion__c,
                                         WC_RIW_Exclusion__c,WC_Exchange_by_Product__r.Name,
                                         WC_Dealer_Ship_To_Identification__r.Wc_language__c,WC_Dealer_Ship_To_Identification__r.id	
										 ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,
                                         WC_Credit_Domain__c,WC_ClaimType__c,Account__r.WC_Claimer_Reference_Id__c
										 ,WC_Batch_Reference_ID__c,WC_Claim_Reference_ID__c,WC_Your_Reference__c,
                                         Name,Account__r.WC_Claimer_Id__c,WC_Exchange_Domain__c
										 ,WC_Exchange_Product_to_consumer__c,WC_Claim_number__c,WC_Total_Credit_Amount__c,
                                         CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,
										 WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,
                                         WC_Consumer_Region__c,WC_Consumer_Zip_Code__c,WC_Consumer_City__c,
										 WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,
                                         WC_Consumer_EmailAddr__c,WC_RTA_Lang_cntct_person__c
										 ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
                                         WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c
										 ,WC_Claim_Class__c,WC_12_CN_Number__c,WC_Derived_Purchase_Date__c,
                                         WC_Special_Account_Assignment__c,SO_Request_sent_to_SAP__c FROM WC_Claim__c  LIMIT 1];
			updatedClaims.WC_ClaimType__c='1';
			updatedClaims.WC_Eligible_for_RIW__c=false;
			updatedClaims.SO_Request_sent_to_SAP__c='';
			updatedclaims.WC_FOC_Exclusion__c=false;
			updatedclaims.WC_Credit_Exclusion__c=true;
			updatedclaims.WC_RIW_Exclusion__c=false;
			updatedclaims.WC_Status__c='Accepted';    
			updatedClaims.WC_Exchange_Product_to_consumer__c=false;
			update updatedClaims;
			Assert.areEqual('1',updatedClaims.WC_ClaimType__c,claimup);
			String claimId = updatedClaims.Id;
			string claimtype=updatedClaims.WC_ClaimType__c;
			Boolean riw=updatedClaims.WC_Eligible_for_RIW__c;
			string soreqsap=updatedClaims.SO_Request_sent_to_SAP__c;
			boolean focexcl=updatedclaims.WC_FOC_Exclusion__c;
			boolean creditexcl=updatedclaims.WC_Credit_Exclusion__c;
			boolean riwexcl=updatedclaims.WC_RIW_Exclusion__c;         
			Test.setMock(HttpCalloutMock.class, new WC_SalesOrderCalloutResTest(false)); // actual API
			Test.startTest();
			WC_SalesOrderCalloutServiceClass.InputVariables req1= new WC_SalesOrderCalloutServiceClass.InputVariables();
			req1.claimid=claimId;
			req1.claimtype=claimtype;
			req1.riw=riw;
			req1.soreqsap=soreqsap;
			req1.focexclusion=focexcl;
			req1.creditexclusion=creditexcl;
			req1.riwexclusion=riwexcl;
			List<WC_SalesOrderCalloutServiceClass.InputVariables> input =new List<WC_SalesOrderCalloutServiceClass.InputVariables>{req1};
			WC_SalesOrderCalloutServiceClass.getResponseForSalesOrder(input);
			Test.stopTest();
		}
	}
	/*
	* description  Test method to test updates to claim - 8 
	*/
	@isTest
	static void testWC_claimupdates8(){
		user testUser=[SELECT Id, Name FROM user WHERE Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			WC_Claim__c updatedClaims = [SELECT id,WC_FOC_Exclusion__c,WC_Credit_Exclusion__c,WC_RIW_Exclusion__c,
                                         WC_Exchange_by_Product__r.Name,WC_Dealer_Ship_To_Identification__r.Wc_language__c,
                                         WC_Dealer_Ship_To_Identification__r.id	
										 ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,WC_Credit_Domain__c,
                                         WC_ClaimType__c,Account__r.WC_Claimer_Reference_Id__c
										 ,WC_Batch_Reference_ID__c,WC_Claim_Reference_ID__c,WC_Your_Reference__c,Name,
                                         Account__r.WC_Claimer_Id__c,WC_Exchange_Domain__c
										 ,WC_Exchange_Product_to_consumer__c,WC_Claim_number__c,WC_Total_Credit_Amount__c,
                                         CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,
										 WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,WC_Consumer_Region__c,
                                         WC_Consumer_Zip_Code__c,WC_Consumer_City__c,
										 WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,
                                         WC_Consumer_EmailAddr__c,WC_RTA_Lang_cntct_person__c
										 ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
                                         WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c
										 ,WC_Claim_Class__c,WC_12_CN_Number__c,WC_Derived_Purchase_Date__c,
                                         WC_Special_Account_Assignment__c,SO_Request_sent_to_SAP__c FROM WC_Claim__c  LIMIT 1];
			updatedClaims.WC_ClaimType__c='1';
			updatedClaims.WC_Eligible_for_RIW__c=false;
			updatedClaims.SO_Request_sent_to_SAP__c='';
			updatedclaims.WC_FOC_Exclusion__c=false;
			updatedclaims.WC_Credit_Exclusion__c=false;
			updatedclaims.WC_RIW_Exclusion__c=false;
			updatedclaims.WC_Status__c='Accepted';    
			updatedClaims.WC_Exchange_Product_to_consumer__c=false;
			update updatedClaims;
			Assert.areEqual('1',updatedClaims.WC_ClaimType__c,claimup);
			String claimId = updatedClaims.Id;
			string claimtype=updatedClaims.WC_ClaimType__c;
			Boolean riw=updatedClaims.WC_Eligible_for_RIW__c;
			string soreqsap=updatedClaims.SO_Request_sent_to_SAP__c;
			boolean focexcl=updatedclaims.WC_FOC_Exclusion__c;
			boolean creditexcl=updatedclaims.WC_Credit_Exclusion__c;
			boolean riwexcl=updatedclaims.WC_RIW_Exclusion__c;
			Test.setMock(HttpCalloutMock.class, new WC_SalesOrderCalloutResTest(true)); // actual API
			Test.startTest();
			WC_SalesOrderCalloutServiceClass.InputVariables req1= new WC_SalesOrderCalloutServiceClass.InputVariables();
			req1.claimid=claimId;
			req1.claimtype=claimtype;
			req1.riw=riw;
			req1.soreqsap=soreqsap;
			req1.focexclusion=focexcl;
			req1.creditexclusion=creditexcl;
			req1.riwexclusion=riwexcl;
			List<WC_SalesOrderCalloutServiceClass.InputVariables> input =new List<WC_SalesOrderCalloutServiceClass.InputVariables>{req1};
			WC_SalesOrderCalloutServiceClass.getResponseForSalesOrder(input);
			Test.stopTest();
		}
	}
	/*
	* description  Test method to test updates to claim - 9
	*/
	@isTest
	static void testWC_claimupdates9() {
		user testUser=[SELECT Id, Name FROM user WHERE Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			WC_Claim__c updatedClaims = [SELECT id,WC_FOC_Exclusion__c,WC_Credit_Exclusion__c,WC_RIW_Exclusion__c,
                                         WC_Exchange_by_Product__r.Name,WC_Dealer_Ship_To_Identification__r.Wc_language__c,
                                         WC_Dealer_Ship_To_Identification__r.id	
										 ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,WC_Credit_Domain__c,
                                         WC_ClaimType__c,Account__r.WC_Claimer_Reference_Id__c
										 ,WC_Batch_Reference_ID__c,WC_Claim_Reference_ID__c,WC_Your_Reference__c,
                                         Name,Account__r.WC_Claimer_Id__c,WC_Exchange_Domain__c
										 ,WC_Exchange_Product_to_consumer__c,WC_Claim_number__c,WC_Total_Credit_Amount__c,
                                         CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,
										 WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,WC_Consumer_Region__c,
                                         WC_Consumer_Zip_Code__c,WC_Consumer_City__c,
										 WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,WC_Consumer_EmailAddr__c
                                         ,WC_RTA_Lang_cntct_person__c
										 ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
                                         WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c
										 ,WC_Claim_Class__c,WC_12_CN_Number__c,WC_Derived_Purchase_Date__c,
                                         WC_Special_Account_Assignment__c,SO_Request_sent_to_SAP__c FROM WC_Claim__c  LIMIT 1];
			updatedClaims.WC_ClaimType__c='1';
			updatedClaims.WC_Eligible_for_RIW__c=true;
			updatedClaims.SO_Request_sent_to_SAP__c='';
			updatedclaims.WC_FOC_Exclusion__c=false;
			updatedclaims.WC_Credit_Exclusion__c=true;
			updatedclaims.WC_RIW_Exclusion__c=true;
			updatedclaims.WC_Status__c='Accepted';    
			updatedClaims.WC_Exchange_Product_to_consumer__c=false;
			update updatedClaims;
			Assert.areEqual('1',updatedClaims.WC_ClaimType__c,claimup);
			String claimId = updatedClaims.Id;
			string claimtype=updatedClaims.WC_ClaimType__c;
			Boolean riw=updatedClaims.WC_Eligible_for_RIW__c;
			string soreqsap=updatedClaims.SO_Request_sent_to_SAP__c;
			boolean focexcl=updatedclaims.WC_FOC_Exclusion__c;
			boolean creditexcl=updatedclaims.WC_Credit_Exclusion__c;
			boolean riwexcl=updatedclaims.WC_RIW_Exclusion__c;
			Test.setMock(HttpCalloutMock.class, new WC_SalesOrderCalloutResTest(false)); // actual API
			Test.startTest();
			WC_SalesOrderCalloutServiceClass.InputVariables req1= new WC_SalesOrderCalloutServiceClass.InputVariables();
			req1.claimid=claimId;
			req1.claimtype=claimtype;
			req1.riw=riw;
			req1.soreqsap=soreqsap;
			req1.focexclusion=focexcl;
			req1.creditexclusion=creditexcl;
			req1.riwexclusion=riwexcl;
			List<WC_SalesOrderCalloutServiceClass.InputVariables> input =new List<WC_SalesOrderCalloutServiceClass.InputVariables>{req1};
			WC_SalesOrderCalloutServiceClass.getResponseForSalesOrder(input);
			Test.stopTest();
		}
	}
	/*
	* description  Test method to test updates to claim - 10
	*/
	@isTest
	static void testWC_claimupdates10() {
		user testUser=[SELECT Id, Name FROM user WHERE Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			WC_Claim__c updatedClaims = [SELECT id,WC_FOC_Exclusion__c,WC_Credit_Exclusion__c,WC_RIW_Exclusion__c,
                                         WC_Exchange_by_Product__r.Name,WC_Dealer_Ship_To_Identification__r.Wc_language__c,
                                         WC_Dealer_Ship_To_Identification__r.id	
										 ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,WC_Credit_Domain__c,
                                         WC_ClaimType__c,Account__r.WC_Claimer_Reference_Id__c
										 ,WC_Batch_Reference_ID__c,WC_Claim_Reference_ID__c,WC_Your_Reference__c,
                                         Name,Account__r.WC_Claimer_Id__c,WC_Exchange_Domain__c
										 ,WC_Exchange_Product_to_consumer__c,WC_Claim_number__c,WC_Total_Credit_Amount__c,
                                         CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,
										 WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,WC_Consumer_Region__c,
                                         WC_Consumer_Zip_Code__c,WC_Consumer_City__c,
										 WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,
                                         WC_Consumer_EmailAddr__c,WC_RTA_Lang_cntct_person__c
										 ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
                                         WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c
										 ,WC_Claim_Class__c,WC_12_CN_Number__c,WC_Derived_Purchase_Date__c,
                                         WC_Special_Account_Assignment__c,SO_Request_sent_to_SAP__c FROM WC_Claim__c  LIMIT 1];
			updatedClaims.WC_ClaimType__c='E';
			updatedClaims.WC_Eligible_for_RIW__c=true;
			updatedClaims.SO_Request_sent_to_SAP__c='';
			updatedclaims.WC_FOC_Exclusion__c=true;
			updatedclaims.WC_Credit_Exclusion__c=false;
			updatedclaims.WC_RIW_Exclusion__c=true;
			updatedclaims.WC_Status__c='Accepted';    
			updatedClaims.WC_Exchange_Product_to_consumer__c=false;
			update updatedClaims;
			Assert.areEqual('E',updatedClaims.WC_ClaimType__c,claimup);
			String claimId = updatedClaims.Id;
			string claimtype=updatedClaims.WC_ClaimType__c;
			Boolean riw=updatedClaims.WC_Eligible_for_RIW__c;
			string soreqsap=updatedClaims.SO_Request_sent_to_SAP__c;
			boolean focexcl=updatedclaims.WC_FOC_Exclusion__c;
			boolean creditexcl=updatedclaims.WC_Credit_Exclusion__c;
			boolean riwexcl=updatedclaims.WC_RIW_Exclusion__c;
			Test.setMock(HttpCalloutMock.class, new WC_SalesOrderCalloutResTest(false)); // actual API
			Test.startTest();
			WC_SalesOrderCalloutServiceClass.InputVariables req1= new WC_SalesOrderCalloutServiceClass.InputVariables();
			req1.claimid=claimId;
			req1.claimtype=claimtype;
			req1.riw=riw;
			req1.soreqsap=soreqsap;
			req1.focexclusion=focexcl;
			req1.creditexclusion=creditexcl;
			req1.riwexclusion=riwexcl;
			List<WC_SalesOrderCalloutServiceClass.InputVariables> input =new List<WC_SalesOrderCalloutServiceClass.InputVariables>{req1};
			WC_SalesOrderCalloutServiceClass.getResponseForSalesOrder(input);
			Test.stopTest();
		}
	}
	/*
	* description  Test method to test updates to claim - 11
	*/
	@isTest
	static void testWC_claimupdates11() {
		user testUser=[SELECT Id, Name FROM user WHERE Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			WC_Claim__c updatedClaims = [SELECT id,WC_FOC_Exclusion__c,WC_Credit_Exclusion__c,WC_RIW_Exclusion__c,
                                         WC_Exchange_by_Product__r.Name,WC_Dealer_Ship_To_Identification__r.Wc_language__c,
                                         WC_Dealer_Ship_To_Identification__r.id	
										 ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,WC_Credit_Domain__c,
                                         WC_ClaimType__c,Account__r.WC_Claimer_Reference_Id__c
										 ,WC_Batch_Reference_ID__c,WC_Claim_Reference_ID__c,WC_Your_Reference__c,
                                         Name,Account__r.WC_Claimer_Id__c,WC_Exchange_Domain__c
										 ,WC_Exchange_Product_to_consumer__c,WC_Claim_number__c,WC_Total_Credit_Amount__c,
                                         CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,
										 WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,WC_Consumer_Region__c,
                                         WC_Consumer_Zip_Code__c,WC_Consumer_City__c,
										 WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,
                                         WC_Consumer_EmailAddr__c,WC_RTA_Lang_cntct_person__c
										 ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
                                         WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c
										 ,WC_Claim_Class__c,WC_12_CN_Number__c,WC_Derived_Purchase_Date__c,
                                         WC_Special_Account_Assignment__c,SO_Request_sent_to_SAP__c FROM WC_Claim__c  LIMIT 1];
			updatedClaims.WC_ClaimType__c='E';
			updatedClaims.WC_Eligible_for_RIW__c=true;
			updatedClaims.SO_Request_sent_to_SAP__c='';
			updatedclaims.WC_FOC_Exclusion__c=false;
			updatedclaims.WC_Credit_Exclusion__c=false;
			updatedclaims.WC_RIW_Exclusion__c=true;
			updatedclaims.WC_Status__c='Accepted';    
			updatedClaims.WC_Exchange_Product_to_consumer__c=false;
			update updatedClaims;
			Assert.areEqual('E',updatedClaims.WC_ClaimType__c,claimup);
			String claimId = updatedClaims.Id;
			string claimtype=updatedClaims.WC_ClaimType__c;
			Boolean riw=updatedClaims.WC_Eligible_for_RIW__c;
			string soreqsap=updatedClaims.SO_Request_sent_to_SAP__c;
			boolean focexcl=updatedclaims.WC_FOC_Exclusion__c;
			boolean creditexcl=updatedclaims.WC_Credit_Exclusion__c;
			boolean riwexcl=updatedclaims.WC_RIW_Exclusion__c;
			Test.setMock(HttpCalloutMock.class, new WC_SalesOrderCalloutResTest(true)); // actual API
			Test.startTest();
			WC_SalesOrderCalloutServiceClass.InputVariables req1= new WC_SalesOrderCalloutServiceClass.InputVariables();
			req1.claimid=claimId;
			req1.claimtype=claimtype;
			req1.riw=riw;
			req1.soreqsap=soreqsap;
			req1.focexclusion=focexcl;
			req1.creditexclusion=creditexcl;
			req1.riwexclusion=riwexcl;
			List<WC_SalesOrderCalloutServiceClass.InputVariables> input =new List<WC_SalesOrderCalloutServiceClass.InputVariables>{req1};
			WC_SalesOrderCalloutServiceClass.getResponseForSalesOrder(input);
			Test.stopTest();
		}
	}
    
    @isTest
	static void testWC_claimupdates12() {
		user testUser=[SELECT Id, Name FROM user WHERE Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			WC_Claim__c updatedClaims = [SELECT id,WC_FOC_Exclusion__c,WC_Credit_Exclusion__c,WC_RIW_Exclusion__c,
                                         WC_Exchange_by_Product__r.Name,WC_Dealer_Ship_To_Identification__r.Wc_language__c,
                                         WC_Dealer_Ship_To_Identification__r.id	
										 ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,WC_Credit_Domain__c,
                                         WC_ClaimType__c,Account__r.WC_Claimer_Reference_Id__c
										 ,WC_Batch_Reference_ID__c,WC_Claim_Reference_ID__c,WC_Your_Reference__c,
                                         Name,Account__r.WC_Claimer_Id__c,WC_Exchange_Domain__c
										 ,WC_Exchange_Product_to_consumer__c,WC_Claim_number__c,WC_Total_Credit_Amount__c,
                                         CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,
										 WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,WC_Consumer_Region__c,
                                         WC_Consumer_Zip_Code__c,WC_Consumer_City__c,
										 WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,
                                         WC_Consumer_EmailAddr__c,WC_RTA_Lang_cntct_person__c
										 ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
                                         WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c
										 ,WC_Claim_Class__c,WC_12_CN_Number__c,WC_Derived_Purchase_Date__c,
                                         WC_Special_Account_Assignment__c,SO_Request_sent_to_SAP__c FROM WC_Claim__c  LIMIT 1];
			updatedClaims.WC_ClaimType__c='E';
			updatedClaims.WC_Eligible_for_RIW__c=true;
			updatedClaims.SO_Request_sent_to_SAP__c='';
			updatedclaims.WC_FOC_Exclusion__c=false;
			updatedclaims.WC_Credit_Exclusion__c=false;
			updatedclaims.WC_RIW_Exclusion__c=true;
			updatedclaims.WC_Status__c='Accepted';    
			updatedClaims.WC_Exchange_Product_to_consumer__c=true;
			update updatedClaims;
			Assert.areEqual('E',updatedClaims.WC_ClaimType__c,claimup);
			String claimId = updatedClaims.Id;
			string claimtype=updatedClaims.WC_ClaimType__c;
			Boolean riw=updatedClaims.WC_Eligible_for_RIW__c;
			string soreqsap=updatedClaims.SO_Request_sent_to_SAP__c;
			boolean focexcl=updatedclaims.WC_FOC_Exclusion__c;
			boolean creditexcl=updatedclaims.WC_Credit_Exclusion__c;
			boolean riwexcl=updatedclaims.WC_RIW_Exclusion__c;
			Test.setMock(HttpCalloutMock.class, new WC_SalesOrderCalloutResTest(true)); // actual API
			Test.startTest();
			WC_SalesOrderCalloutServiceClass.InputVariables req1= new WC_SalesOrderCalloutServiceClass.InputVariables();
			req1.claimid=claimId;
			req1.claimtype=claimtype;
			req1.riw=riw;
			req1.soreqsap=soreqsap;
			req1.focexclusion=focexcl;
			req1.creditexclusion=creditexcl;
			req1.riwexclusion=riwexcl;
			List<WC_SalesOrderCalloutServiceClass.InputVariables> input =new List<WC_SalesOrderCalloutServiceClass.InputVariables>{req1};
			WC_SalesOrderCalloutServiceClass.getResponseForSalesOrder(input);
			Test.stopTest();
		}
	}
    
    
    @isTest
	static void testWC_claimupdates13() {
		user testUser=[SELECT Id, Name FROM user WHERE Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			WC_Claim__c updatedClaims = [SELECT id,WC_FOC_Exclusion__c,WC_Credit_Exclusion__c,WC_RIW_Exclusion__c,
                                         WC_Exchange_by_Product__r.Name,WC_Dealer_Ship_To_Identification__r.Wc_language__c,
                                         WC_Dealer_Ship_To_Identification__r.id	
										 ,WC_Dealer_Sold_To_Identification__r.WC_Customer_Classification_Code__c,WC_Credit_Domain__c,
                                         WC_ClaimType__c,Account__r.WC_Claimer_Reference_Id__c
										 ,WC_Batch_Reference_ID__c,WC_Claim_Reference_ID__c,WC_Your_Reference__c,
                                         Name,Account__r.WC_Claimer_Id__c,WC_Exchange_Domain__c
										 ,WC_Exchange_Product_to_consumer__c,WC_Claim_number__c,WC_Total_Credit_Amount__c,
                                         CurrencyIsoCode,WC_Purchase_Date__c,WC_Claim_Type__c,
										 WC_Consumer_Name__c,WC_Consumer_Address2__c,WC_Consumer_Address__c,WC_Consumer_Region__c,
                                         WC_Consumer_Zip_Code__c,WC_Consumer_City__c,
										 WC_Consumer_District__c,WC_Consumer_Country__c,WC_Consumer_Phone_Number__c,
                                         WC_Consumer_EmailAddr__c,WC_RTA_Lang_cntct_person__c
										 ,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,
                                         WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c
										 ,WC_Claim_Class__c,WC_12_CN_Number__c,WC_Derived_Purchase_Date__c,
                                         WC_Special_Account_Assignment__c,SO_Request_sent_to_SAP__c FROM WC_Claim__c  LIMIT 1];
			updatedClaims.WC_ClaimType__c='1';
			updatedClaims.WC_Eligible_for_RIW__c=true;
			updatedClaims.SO_Request_sent_to_SAP__c='';
			updatedclaims.WC_FOC_Exclusion__c=false;
			updatedclaims.WC_Credit_Exclusion__c=false;
			updatedclaims.WC_RIW_Exclusion__c=false;
			updatedclaims.WC_Status__c='Accepted';    
			updatedClaims.WC_Exchange_Product_to_consumer__c=true;
			update updatedClaims;
			Assert.areEqual('1',updatedClaims.WC_ClaimType__c,claimup);
			String claimId = updatedClaims.Id;
			string claimtype=updatedClaims.WC_ClaimType__c;
			Boolean riw=updatedClaims.WC_Eligible_for_RIW__c;
			string soreqsap=updatedClaims.SO_Request_sent_to_SAP__c;
			boolean focexcl=updatedclaims.WC_FOC_Exclusion__c;
			boolean creditexcl=updatedclaims.WC_Credit_Exclusion__c;
			boolean riwexcl=updatedclaims.WC_RIW_Exclusion__c;
			Test.setMock(HttpCalloutMock.class, new WC_SalesOrderCalloutResTest(true)); // actual API
			Test.startTest();
			WC_SalesOrderCalloutServiceClass.InputVariables req1= new WC_SalesOrderCalloutServiceClass.InputVariables();
			req1.claimid=claimId;
			req1.claimtype=claimtype;
			req1.riw=riw;
			req1.soreqsap=soreqsap;
			req1.focexclusion=focexcl;
			req1.creditexclusion=creditexcl;
			req1.riwexclusion=riwexcl;
			List<WC_SalesOrderCalloutServiceClass.InputVariables> input =new List<WC_SalesOrderCalloutServiceClass.InputVariables>{req1};
			WC_SalesOrderCalloutServiceClass.getResponseForSalesOrder(input);
			Test.stopTest();
		}
	}
	public static List<WC_CalloutConfigurations__c> createCalloutConfig(Boolean doInsert){
		List<WC_CalloutConfigurations__c> lstCC=new List<WC_CalloutConfigurations__c>();
		WC_CalloutConfigurations__c objCC = new WC_CalloutConfigurations__c();
		objCC.Base_URL__c='callout:Sales_Order_Token';
		objCC.Client_Id__c='TestClientId';
		objCC.Client_Secret__c='TestClientSecret';
		objCC.End_Point_URL__c='/oauth2/v2.0/token';
		objCC.Grant_Type__c='client_credentials';
		objCC.Header_Content__c='application/x-www-form-urlencoded';
		objCC.Name='SalesOrderToken';
		objCC.Scope__c='api://itaap-digitalit-wcms-prod/.default';
		lstCC.add(objCC);
		WC_CalloutConfigurations__c objCC1 = new WC_CalloutConfigurations__c();
		objCC1.Base_URL__c='callout:Fedex'; 
		objCC1.Correlation_Id__c='123-456-789';
		objCC1.End_Point_URL__c='/digitalit/wcms-salesorder-service';
		objCC1.Header_Content__c='application/json';
		objCC1.Name='SalesOrderDigital';
		lstCC.add(objCC1);
		if(doInsert){
			insert lstCC;
		}
		return lstCC;
	}
}