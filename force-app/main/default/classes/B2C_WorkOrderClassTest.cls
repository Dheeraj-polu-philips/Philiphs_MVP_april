/*****
TestClassName: B2C_WorkOrderClassTest
Last Modified: 25th June 2015
*Date Modified             Modified By             Description of the update
11-Nov-2020             Abhinaba Poddar         Added methods to set up test data for DA Workshop case assignment
                        as per US1009071
*****/

@isTest(SeeAllData=true)
public class B2C_WorkOrderClassTest
{
    static Account dAcc = B2C_TestDataUtility.getDealerAcc();      
    static Account pAcc = B2C_TestDataUtility.getPersonAcc();
    static Account workShop = B2C_TestDataUtility.getWorkShop();
    static Product2 prod = B2C_TestDataUtility.getWOProd();

    static Asset dAsset = B2C_TestDataUtility.getWOAsset(dAcc, prod);
    static Asset pAsset = B2C_TestDataUtility.getWOAsset(pAcc, prod);

    static RecordType prodRT = [
        SELECT Id, Name 
        FROM RecordType 
        WHERE sObjectType = 'Case' 
        AND DeveloperName = 'Consumer_Lifestyle'
    ];

    static Case woCase = [
        SELECT Id, CaseNumber, Internal_Comments__c, Standard_Exchange__c,
               AccountId, AssetId
        FROM Case
        WHERE RecordTypeId =: prodRT.Id
        AND Work_Order_Status_Consumer__c != 'Order closed'
        AND AccountId != null
        AND AssetId != null
        AND Work_Order_No__c != null
        AND External_Work_Order_Number__c != null
        AND Internal_Comments__c != null
        LIMIT 1
    ];

    static Account woAccount = [
        SELECT Id, ShippingStreet 
        FROM Account 
        WHERE Id =: woCase.AccountId
    ];

    static B2C_WorkOrderClass.WorkOrderWrapperObject newWOInfo =
        new B2C_WorkOrderClass.WorkOrderWrapperObject();

    static User integrationAgent = [
        SELECT Id, Name, Profile.Name 
        FROM User 
        WHERE Profile.Name = 'Integration Agent'
        AND IsActive = true
        LIMIT 1
    ];

    // ============================================================
    // Existing Unit Test 1
    // ============================================================
    static testMethod void unitTest1()
    {
        woAccount.ShippingStreet = '';
        update woAccount;

        newWOInfo = B2C_TestDataUtility.getWOInfo(
            newWOInfo, workShop, prod, pAcc, pAsset, woCase
        );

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

        Test.startTest();
        System.runAs(integrationAgent)
        {
            B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo);

            newWOInfo.ownerAddressDataStreetNo = null;
            newWOInfo.mainDataIncidentNumberCall = null;
            newWOInfo.attachmentDataURL = null;

            B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo);
        }
        Test.stopTest();
    }

    // ============================================================
    // Existing Unit Test 2
    // ============================================================
    static testMethod void unitTest2()
    {
        woAccount.ShippingStreet = '';
        update woAccount;

        newWOInfo = B2C_TestDataUtility.getWOInfo(
            newWOInfo, workShop, prod, pAcc, pAsset, woCase
        );

        Test.startTest();
        System.runAs(integrationAgent)
        {
            B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo);
        }
        Test.stopTest();
    }


    // ============================================================
    // Existing Unit Test 4
    // ============================================================
    static testMethod void unitTest4()
    {
        newWOInfo = B2C_TestDataUtility.getWOInfo(
            newWOInfo, workShop, prod, dAcc, dAsset, woCase
        );

        Test.startTest();
        System.runAs(integrationAgent)
        {
            newWOInfo.mainDataIncidentNumberCall = woCase.CaseNumber;
            newWOInfo.mainDataBatchDocumenttype = 'PAU';
            newWOInfo.statusDataTimeStamp = '2015-09-03 18:39:51';
            newWOInfo.statusDataDescription = 'R55 - Product Shipped';

            B2C_WorkOrderClass.upsertWorkOrderInformation(newWOInfo);
        }
        Test.stopTest();
    }

    // ============================================================
    //  NEW TEST METHOD FOR QUEUEABLE CLASS COVERAGE
    // ============================================================
    static testMethod void testQueueableWorkOrderClassNew()
    {
        System.runAs(integrationAgent) {
            // Prepare wrapper object
            B2C_WorkOrderClass.WorkOrderWrapperObject woInfo =
                B2C_TestDataUtility.getWOInfo(
                    new B2C_WorkOrderClass.WorkOrderWrapperObject(),
                    workShop,
                    prod,
                    pAcc,
                    pAsset,
                    woCase
                );

            woInfo.ownerAddressDataContactPhone2 = '9999999999';
            woInfo.billingDataCurrency = 'EUR';
            woInfo.costDataCurrency = 'INR';

            Test.startTest();

            // Enqueue Queueable Job (Covers execute method)
            System.enqueueJob(new B2C_WorkOrderClassNew(woInfo));

            Test.stopTest();
        }
    }

}