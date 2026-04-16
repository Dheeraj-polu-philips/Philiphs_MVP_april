/*****
TestClassName: B2C_WorkOrderClassTest
Last Modified: 25th June 2015
*Date Modified             Modified By             Description of the update
11-Nov-2020             Abhinaba Poddar         Added methods to set up test data for DA Workshop case assignment
												as per US1009071
*****/

@isTest(SeeAllData=true)
public class B2C_WorkOrderClassDuplicateTest
{
    static Account dAcc = B2C_TestDataUtility.getDealerAcc();      
    static Account pAcc = B2C_TestDataUtility.getPersonAcc();
    static Account workShop = B2C_TestDataUtility.getWorkShop();
    static product2 prod = B2C_TestDataUtility.getWOProd();
    static Asset dAsset = B2C_TestDataUtility.getWOAsset(dAcc, prod);
    static Asset pAsset = B2C_TestDataUtility.getWOAsset(pAcc, prod);

    static recordType prodRT = [select id, name from recordType where sObjectType = 'Case' and DeveloperName = 'Consumer_Lifestyle'];
    static case woCase = [select id, caseNumber,internal_comments__c, standard_exchange__c, accountid,AssetId from case where recordTypeID =: prodRT.id and Work_Order_Status_Consumer__c != 'Order closed' and accountid != null and AssetId != null and Work_Order_No__c != null and External_Work_Order_Number__c != null and internal_comments__c != null limit 1];
    
    static Account woAccount = [select id, ShippingStreet from Account where id =: woCase.accountid];
    
    static B2C_WorkOrderClass.WorkOrderWrapperObject newWOInfo = new B2C_WorkOrderClass.WorkOrderWrapperObject();
    
    static user integrationAgent = [select id, name, profile.name from user where profile.name = 'Integration Agent' and isActive = true limit 1];
    
    static testMethod void unitTest1()
    {
        B2C_CaseTriggerHandler.runTestCode = true;
        system.debug('Account ShippingStreet--->'+woAccount.ShippingStreet);
        woAccount.ShippingStreet = '';
        update woAccount;
        system.debug('After update Account ShippingStreet--->'+woAccount.ShippingStreet);
        newWOInfo = B2C_TestDataUtility.getWOInfo(newWOInfo, workShop, prod, pAcc, pAsset, woCase);
        newWOInfo.ownerAddressDataContactPhone2 = '9867854620';
        newWOInfo.billingDataValue = '2367';
        newWOInfo.billingDataCurrency = 'EUR';
        newWOInfo.costDataTotalAmount = '8769';
        newWOInfo.mainDataSystemResultInfo = 'BR10|CE|CP';
        newWOInfo.ownerAddressDataSocialFiscalnumber = 'TX673421';
        newWOInfo.costDataCurrency = 'INR';
        newWOInfo.ownerAddressDataLanguage = 'BOS';
        newWOInfo.ownerAddressDataIdentificationNumber = '843289';
        newWOInfo.recipientLogAddressDataIdentificationNumber = '8432892';
        newWOInfo.mainDataBatchDocumenttype= 'ORU';
        newWOInfo.repairDataOriginCreationDate = null;
        newWOInfo.ownerAddressDataStreetNo = 'B12';
        newWOInfo.repairDataHandlingType = 'HPickup';
        newWOInfo.ownerAddressDataCustomerGroup = 'E';
        newWOInfo.repairDataConsumerDataConsent = 'Not Asked';
        newWOInfo.ownerAddressDataCountry = 'BR';
        newWOInfo.ownerAddressDataState = 'BR|RJ';
        newWOInfo.ownerAddressDataZipcode = '301201';
        test.startTest();
        system.runAs(integrationAgent)
        {
            B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo);
            newWOInfo.ownerAddressDataStreetNo = null;
            newWOInfo.mainDataIncidentNumberCall = null;
            newWOInfo.attachmentDataURL = null;
            B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo);
            newWOInfo = B2C_TestDataUtility.getWOInfo(newWOInfo, workShop, prod, dAcc, dAsset, woCase);
            newWOInfo.ownerAddressDataStreetNo = 'P12';
            newWOInfo.mainDataIncidentNumberCall = woCase.caseNumber;
            newWOInfo.ownerAddressDataCustomerGroup = 'D';
            //B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo);
        }
        test.stopTest();
    }
    
    static testMethod void unitTest2()
    {
        B2C_CaseTriggerHandler.runTestCode = true;
        woAccount.ShippingStreet = '';
        update woAccount;
        newWOInfo = B2C_TestDataUtility.getWOInfo(newWOInfo, workShop, prod, pAcc, pAsset, woCase);
        newWOInfo.ownerAddressDataContactPhone2 = '9867854620';
        newWOInfo.billingDataValue = '2367';
        newWOInfo.billingDataCurrency = 'EUR';
        newWOInfo.costDataTotalAmount = '8769';
        newWOInfo.mainDataSystemResultInfo = 'BR10|CE|CP';
        newWOInfo.ownerAddressDataSocialFiscalnumber = 'TX673421';
        newWOInfo.costDataCurrency = 'INR';
        newWOInfo.ownerAddressDataLanguage = 'BOS';
        newWOInfo.ownerAddressDataIdentificationNumber = '843289';
        newWOInfo.recipientLogAddressDataIdentificationNumber = '8432892';
        newWOInfo.mainDataBatchDocumenttype= 'ORU';
        newWOInfo.repairDataOriginCreationDate = null;
        newWOInfo.ownerAddressDataStreetNo = 'B12';
        newWOInfo.repairDataHandlingType = 'HPickup';
        newWOInfo.ownerAddressDataCustomerGroup = 'D';
        newWOInfo.repairDataConsumerDataConsent = 'Not Asked';
        newWOInfo.ownerAddressDataCountry = 'BR';
        newWOInfo.ownerAddressDataState = 'BR|RJ';
        newWOInfo.ownerAddressDataZipcode = '301201';
        test.startTest();
        system.runAs(integrationAgent)
        {
            B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo);
        }
        test.stopTest();
    }
    
    static testMethod void unitTest3()
    {
        B2C_CaseTriggerHandler.runTestCode = true;
        woCase.Standard_Exchange__c = 'N';
        update woCase;
        
        newWOInfo = B2C_TestDataUtility.getWOInfo(newWOInfo, workShop, prod, dAcc, dAsset, woCase);
        newWOInfo.ownerAddressDataContactPhone2 = '9867854620';
        newWOInfo.billingDataValue = '2367';
        newWOInfo.billingDataCurrency = 'EUR';
        newWOInfo.costDataTotalAmount = '8769';
        newWOInfo.mainDataSystemResultInfo = 'BR10|CE|CP';
        newWOInfo.ownerAddressDataSocialFiscalnumber = 'TX673421';
        newWOInfo.costDataCurrency = 'INR';
        newWOInfo.ownerAddressDataIdentificationNumber = '843289';
        newWOInfo.recipientLogAddressDataIdentificationNumber = '8432892';
        
        test.startTest();
        system.runAs(integrationAgent)
        {
            newWOInfo = B2C_TestDataUtility.getWOInfo(newWOInfo, workShop, prod, pAcc, dAsset, woCase);
            newWOInfo.mainDataBatchDocumenttype = 'CLS';
            newWOInfo.mainDataIncidentNumberCall = woCase.caseNumber;
            newWOInfo.mainDataManufacturerCountryID = 'Gwalior';
            newWOInfo.statusDataDescription = '431';
            B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo);
            newWOInfo.productDataProductTypeNumberSWAP = 'HTS5220/51';
            newWOInfo.mainDataManufacturerCountryID = 'BR';
            B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo);
            newWOInfo.productDataProductTypeNumberSWAP = 'HTS5220/511';
            B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo);
            woCase.Internal_Comments__c = null;
            update woCase;
            //B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo);
        }
        test.stopTest();
    }
    
    static testMethod void unitTest4()
    {
        B2C_CaseTriggerHandler.runTestCode = true;
        newWOInfo = B2C_TestDataUtility.getWOInfo(newWOInfo, workShop, prod, dAcc, dAsset, woCase);
        newWOInfo.ownerAddressDataContactPhone2 = '9867854620';
        newWOInfo.billingDataValue = '2367';
        newWOInfo.billingDataCurrency = 'EUR';
        newWOInfo.costDataTotalAmount = '8769';
        newWOInfo.mainDataSystemResultInfo = 'BR10|CE|CP';
        newWOInfo.ownerAddressDataSocialFiscalnumber = 'TX673421';
        newWOInfo.costDataCurrency = 'INR';
        newWOInfo.ownerAddressDataIdentificationNumber = '843289';
        newWOInfo.recipientLogAddressDataIdentificationNumber = '8432892';
        
        test.startTest();
        system.runAs(integrationAgent)
        {
            //SAP-SFDC Flow
            newWOInfo.mainDataIncidentNumberCall = woCase.caseNumber;
            newWOInfo.mainDataBatchDocumenttype = 'PAU';
            newWOInfo.statusDataTimeStamp = '2015-09-03 18:39:51';
            newWOInfo.statusDataDescription = 'R55 - Product Shipped';
            B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo);
        }
        test.stopTest();
    }
    /*
 	//US1009071: Added below method to test Workorder based case creation for DA products
    static testMethod void unitTest_DA_updateBusinessType()
    {
        product2 prod_DA = B2C_DA_Utility.get_DA_WOProd();
        String serialNumber_DA = '123456789100';
        String incNumber_DA = '0001212100';
        String custGroup = 'E';
        Account workShopTest = B2C_DA_Utility.createaccounttype1();
        B2C_WorkOrderClass.WorkOrderWrapperObject newWOInfo_DA = new B2C_WorkOrderClass.WorkOrderWrapperObject();
        
        insert workShopTest;
     	insert prod_DA;
		newWOInfo_DA = B2C_DA_Utility.getWOInfo(newWOInfo_DA, workShopTest, prod_DA, incNumber_DA, serialNumber_DA, custGroup, true);
        
        test.startTest();
        system.runAs(integrationAgent)
        {
            B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo_DA);
        }
        test.stopTest();
    }

    //US1009071: Added below method to test Workorder based case creation for PH products
    static testMethod void unitTest_PH_updateBusinessType()
    {
        product2 prod_PH = B2C_DA_Utility.get_PH_WOProd();
        String serialNumber_PH = '123456789101';
        String incNumber_PH = '0001212101';
        String custGroup = 'D';
        Account workShopTest = B2C_DA_Utility.createaccounttype1();
        B2C_WorkOrderClass.WorkOrderWrapperObject newWOInfo_PH = new B2C_WorkOrderClass.WorkOrderWrapperObject();
        
        insert workShopTest;
        insert prod_PH;
        newWOInfo_PH = B2C_DA_Utility.getWOInfo(newWOInfo_PH, workShopTest, prod_PH, incNumber_PH, serialNumber_PH, custGroup, false);
        
        test.startTest();
        system.runAs(integrationAgent)
        {
            B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo_PH);
        }
        test.stopTest();
    }    
*/
}