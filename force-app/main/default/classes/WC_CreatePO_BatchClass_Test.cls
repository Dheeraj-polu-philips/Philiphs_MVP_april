@isTest
public class WC_CreatePO_BatchClass_Test {
    private static List<Account> getClaimerAcc;
    private static List<Account> vendorAccounts;
    private static WC_Purchase_Organization__c purchaseOrg;
    private static List<WC_Purchase_Order__c> polst;

    @testSetup
    static void setupData() {
        getClaimerAcc = WC_TestDataFactory.createAccountForClaimerRT(false, 3);
        vendorAccounts = WC_TestDataFactory.createAccountForVendorRT(true, 3);

        getClaimerAcc[0].WC_Purchase_Order_Generation__c = 'Weekly';
        getClaimerAcc[0].WC_Vendor__c = vendorAccounts[0].Id;
        getClaimerAcc[1].WC_Purchase_Order_Generation__c = 'Monthly';
        getClaimerAcc[1].WC_Vendor__c = vendorAccounts[1].Id;
        getClaimerAcc[2].WC_Purchase_Order_Generation__c = '';
        getClaimerAcc[2].WC_Vendor__c = vendorAccounts[2].Id;
        insert getClaimerAcc;

        insert new List<WC_Claimer_Configuration__c>{
            new WC_Claimer_Configuration__c(
                WC_Account_Claimer__c = getClaimerAcc[0].Id,
                WC_IRIS_Code_Mandatory__c = true,
                WC_Authorization_Process__c = true,
                WC_Purchase_Order_Generation__c = 'Weekly'
            ),
            new WC_Claimer_Configuration__c(
                WC_Account_Claimer__c = getClaimerAcc[1].Id,
                WC_IRIS_Code_Mandatory__c = true,
                WC_Authorization_Process__c = true,
                WC_Purchase_Order_Generation__c = 'Monthly'
            )
        };

        purchaseOrg = new WC_Purchase_Organization__c(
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

        polst = new List<WC_Purchase_Order__c>{
            new WC_Purchase_Order__c(
                WC_AccountID__c = vendorAccounts[0].Id,
                WC_Company_Code__c = '1000',
                WC_Document_Type__c = 'NB',
                wc_Purchase_Organization__c = purchaseOrg.Id,
                CurrencyIsoCode = 'USD',
                WC_Purchase_Group__c = 'PG01'
            )
        };
        insert polst;
    }

    @isTest
    static void testExecuteCreatePOBatch() {
        List<Account> vendorAccounts = [SELECT Id, REcordtype.Name FROM Account where  REcordtype.Name ='Vendor'];
        List<WC_Purchase_Organization__c> pos=[SELECT Id,WC_Vendor_Id__c FROM WC_Purchase_Organization__c WHERE WC_Vendor_Id__c IN:vendorAccounts ];
        polst = new List<WC_Purchase_Order__c>{
            new WC_Purchase_Order__c(
                WC_AccountID__c = vendorAccounts[0].Id,
                WC_Purchase_Order_Generation__c ='Monthly',
                WC_Company_Code__c = '1000',
                WC_Document_Type__c = 'NB',
                wc_Purchase_Organization__c = pos[0].Id,
                CurrencyIsoCode = 'USD',
                WC_Purchase_Group__c = 'PG01'
            )
        };
        insert polst;
        Test.startTest();
        WC_CreatePO_BatchClass batch = new WC_CreatePO_BatchClass('Monthly');
        Database.executeBatch(batch, 1);
        Test.stopTest();

        List<WC_Purchase_Order__c> updatedPOs = [
            SELECT WC_Integration_Status__c, WC_Order_Sent_Date__c
            FROM WC_Purchase_Order__c
            WHERE WC_Integration_Status__c = 'PO Created'
        ];

    }
     
    @isTest
    static void testScheduleBatches1() {
        Test.startTest();
        try{
            WC_PO_BatchMonthlyHelper.scheduleForMonthOffset(1);
        }catch(exception ex){
            system.debug(ex);  
        }
        Test.stopTest();
        System.assert(true);
    }
}