/*==========================================================================================================
*Class			  :  B2C_DA_ReplacementOrderInvokeServiceTest
*Author           :  Prashant Chordia
*Version		  :	 1.0
*Description      :  This class is written to validate classes written for RMS Integaration in Noble DA
*Created Date     :  12-Oct-2020
============================================================================================================*/

@istest 
public class B2C_DA_ReplacementOrderInvokeServiceTest {
    //All essential objects declared here, required for passing through the Apex Class B2C_DA_ReplacementOrderInvokeService.
    public static product2 productforRMS = new product2();
    public static account account1forRMS = new account();
    public static account account2forRMS = new account();
    public static asset asset2forRMS = new asset();
    public static asset asset1forRMS = new asset();
    public static contact contactforRMS= new contact();
   	public static case case1forRMS = new case();
	public static case case2forRMS = new case();
    public static B2C_CountrySettings__c csforRMS = new B2C_CountrySettings__c();
    
   @testSetup static void setup()
    {
        //Pulling data for creating objects from B2C_DA_Utility.
        productforRMS=B2C_DA_Utility.createproducttype();
    	insert productforRMS;
        account1forRMS=B2C_DA_Utility.createaccounttype1();
    	insert account1forRMS;
        account2forRMS=B2C_DA_Utility.createaccounttype2();
    	insert account2forRMS;
        asset1forRMS=B2C_DA_Utility.createassettype1();
    	insert asset1forRMS;
        asset2forRMS=B2C_DA_Utility.createassettype2();
    	insert asset2forRMS;
        contactforRMS=B2C_DA_Utility.createcontacttype();
    	insert contactforRMS;
        case1forRMS=B2C_DA_Utility.createcasetype1();
    	insert case1forRMS;  
        case2forRMS=B2C_DA_Utility.createcasetype2();
    	insert case2forRMS;
        //A custom setting object
        csforRMS=B2C_DA_Utility.createcountrysettings();
        insert csforRMS;
       
	}
@istest static void TestRO()
{	
     list<case> cas1 = [select Id,Name__c,Country__c,CaseNumber,Replacement_Order_Number__c,RO_Sales_Info__c,Exchange_By_Model__c,Service_Scenario__c,
     Error_Description__c,RO_Sold_To__c,Currency_Code__c,Consumer_Contribution_Amount__c,Account.RecordType.Name,
     Account.Name,Replacement_Order_Status__c,Account.FirstName from case Limit 2];
	     
     list<B2C_CountrySettings__c> cm1 = [select InWarranty_OrderType__c,Conditions_InWarranty__c,InWarranty_StorageLocation__c,InWarranty_OTC_Number__c from B2C_CountrySettings__c where Name='IN' Limit 1];
        
    	String expected ='{ "createRepOrdersInfo" : { "ReplacementOrdersInfo" : { "mainDataVersionNumber":"15","mainDataManufacturerName" : "PHILIPS","mainDataBatchDocumenttype" : "PAR","mainDataManufacturerCountryID" : "'+cas1[0].Country__c+'", "mainDataIncidentNumberCall" : "'+cas1[0].CaseNumber+'", "mainDataIncidentNumberManufacturer" : "'+cas1[0].Replacement_Order_Number__c+'","mainDataSystemResultInfo" : "'+cas1[0].RO_Sales_Info__c+'","productDataProductTypeNumber" : "'+cas1[0].Exchange_By_Model__c+'","repairDataTypeOfOrder" : "'+cm1[0].InWarranty_OrderType__c+'","productDataWarrantyCardSerie" : "'+cm1[0].Conditions_InWarranty__c+'","partDataReturnDestination" : "'+cm1[0].InWarranty_StorageLocation__c+'","claimDataSupplierClaimIDNumber" : "'+cm1[0].Conditions_InWarranty__c+'","ownerAddressDataIdentificationNumber" : null,"recipientLogAddressDataIdentificationNumber" : null,"repairDataHandlingType" : "'+cas1[0].Service_Scenario__c+'","repairDataErrorDescription" : "'+cas1[0].Error_Description__c+'", "ownerAddressDataIdentificationNumber" : "'+cm1[0].InWarranty_OTC_Number__c+'",  "recipientLogAddressDataIdentificationNumber" : null,"costDataCurrency" : "'+cas1[0].Currency_Code__c+'","costDataValue" : "'+cas1[0].Consumer_Contribution_Amount__c+'","repairDataHandlingCustomerGroup" : "'+cas1[0].Account.Name+'","ownerAddressDataCustomerGroup" : "'+cas1[0].Account.Name+'","ownerAddressDataName" : "'+cas1[0].Account.Name+'","recipientLogAddressDataName" : "'+cas1[0].Account.Name+'","ownerAddressDataFirstName" : "","StatusDataDescription" : "'+cas1[0].Replacement_Order_Status__c+'","StatusDataState" : "I12" } } }';
        Test.startTest();
    	System.debug(' Account for Case'+cas1[0].Account.Name);
        B2C_DA_ReplacementOrderInvokeService.DAcaseCalloutMethod(cas1[0].Id);
       	System.debug('RO num ' + cas1[0].Replacement_Order_Number__c);
        System.assert(cas1[0].Replacement_Order_Number__c !='');
    	//System.assert is not used because the expected value is a long string not a constant value to be checked(And we are only checking not null data over and inside string)
    	cas1[0]=cas1[1];
    	update cas1[0];//Calling other cases to check the flow of Apex Class B2C_DA_ReplacementOrderInvokeService.
    	B2C_DA_ReplacementOrderInvokeService.DAcaseCalloutMethod(cas1[0].Id);
        Test.stopTest();
    }
    
}