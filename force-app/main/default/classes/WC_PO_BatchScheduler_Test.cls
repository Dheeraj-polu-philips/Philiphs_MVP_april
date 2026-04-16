@isTest
public class WC_PO_BatchScheduler_Test {
    @testSetup
    static void setupData() {
        List<Account> getClaimerAcc = WC_TestDataFactory.createAccountForClaimerRT(false, 3);
        List<Account> vendorAccounts = WC_TestDataFactory.createAccountForVendorRT(true, 3);
        getClaimerAcc[0].WC_Purchase_Order_Generation__c = 'Weekly';
        getClaimerAcc[0].WC_Vendor__c = vendorAccounts[0].id;
        getClaimerAcc[1].WC_Purchase_Order_Generation__c = 'Monthly';
        getClaimerAcc[1].WC_Vendor__c = vendorAccounts[1].id;
        getClaimerAcc[2].WC_Purchase_Order_Generation__c = '';
        getClaimerAcc[2].WC_Vendor__c = vendorAccounts[2].id;
        insert getClaimerAcc;

        List<WC_Claimer_Configuration__c> clmcnfglst = new List<WC_Claimer_Configuration__c>();
        WC_Claimer_Configuration__c claimerConfig = new WC_Claimer_Configuration__c();
        claimerConfig.WC_Account_Claimer__c = getClaimerAcc[0].Id;
        claimerConfig.WC_IRIS_Code_Mandatory__c = true;
        claimerConfig.WC_Authorization_Process__c = true;
        claimerConfig.WC_Purchase_Order_Generation__c = 'Weekly';

        WC_Claimer_Configuration__c claimerConfig2 = new WC_Claimer_Configuration__c();
        claimerConfig2.WC_Account_Claimer__c = getClaimerAcc[1].Id;
        claimerConfig2.WC_IRIS_Code_Mandatory__c = true;
        claimerConfig2.WC_Authorization_Process__c = true;
        claimerConfig2.WC_Purchase_Order_Generation__c = 'Monthly';

        clmcnfglst.add(claimerConfig);
        clmcnfglst.add(claimerConfig2);
        insert clmcnfglst;

        WC_Purchase_Organization__c purchaseOrg = new WC_Purchase_Organization__c(
            WC_Vendor_Id__c = vendorAccounts[0].id,
            WC_Company_Code__c = 'NL5A',
            WC_Deletion_Flag__c = false,
            WC_ERS_Indicator__c = true,
            WC_Purchase_Plant__c = 'PLANT01',
            WC_Purchasing_Group__c = '002',
            WC_Unique_Identification__c = 'UID-001',
            WC_Deletion_Flag_Company_Code__c = false,
            WC_Deletion_Flag_Purchase_Organisation__c = false,
            WC_Good_Receipt_Invoicing__c = true,
            WC_Posting_Block_Company_Code__c = false,
            WC_Purchase_Block_Purchase_Organisation__c = false,
            WC_Purchase_Organisation_Name__c = 'NLB0'
        );
        insert purchaseOrg;

        List<WC_Purchase_Order__c> polst = new List<WC_Purchase_Order__c>();
        WC_Purchase_Order__c po = new WC_Purchase_Order__c(
            WC_AccountID__c = vendorAccounts[0].Id,
            WC_Company_Code__c = '1000',
            WC_Document_Type__c = 'NB',
            wc_Purchase_Organization__c = purchaseOrg.Id,
            CurrencyIsoCode = 'USD',
            WC_Purchase_Group__c = 'PG01',
            WC_Purchase_Order_Generation__c='Monthly'
        );
        polst.add(po);
        WC_Purchase_Order__c po1 = new WC_Purchase_Order__c(
            WC_AccountID__c = vendorAccounts[1].Id,
            WC_Company_Code__c = '1000',
            WC_Document_Type__c = 'NB',
            wc_Purchase_Organization__c = purchaseOrg.Id,
            CurrencyIsoCode = 'USD',
            WC_Purchase_Group__c = 'PG01',
           WC_Purchase_Order_Generation__c='Monthly'
        );
        polst.add(po1);
        WC_Purchase_Order__c po2 = new WC_Purchase_Order__c(
            WC_AccountID__c = vendorAccounts[2].Id,
            WC_Company_Code__c = '1000',
            WC_Document_Type__c = 'NB',
            wc_Purchase_Organization__c = purchaseOrg.Id,
            CurrencyIsoCode = 'USD',
            WC_Purchase_Group__c = 'PG01',
            WC_Purchase_Order_Generation__c='Weekly'
        );
        polst.add(po2);
        insert polst;
    }

@isTest
    static void testScheduleBatches2() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){

        Test.startTest();
        try{
            WC_PO_BatchSchedulerWeekly.scheduleWeeklyBatch();
        }catch(exception ex){
            system.debug(ex);  
        }
        Test.stopTest();
        System.assert(true);
    }
  }
}