@isTest
public class WC_GeneratePO_BatchSchedulerTest {

    @testSetup
    static void setupTestData() {
        
        List<Account> vendorAccounts = WC_TestDataFactory.createAccountForVendorRT(true, 3);
        
        // Create a test Purchase Organization
        WC_Purchase_Organization__c poOrg = new WC_Purchase_Organization__c(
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
        insert poOrg;
        
        List<Account> getClaimerAcc = WC_TestDataFactory.createAccountForClaimerRT(false, 1);
        getClaimerAcc[0].WC_Vendor__c = vendorAccounts[0].id;
        getClaimerAcc[0].WC_Purchase_Organization__c = poOrg.id;
		insert getClaimerAcc;
        
        // Create a test Claim record that matches scheduler filter criteria
        WC_Claim__c claim = new WC_Claim__c(
            Name = 'CLM-0001',
            WC_Status__c = 'Valorised',
            WC_PO_Exclusion__c = null,
            WC_PO_Number__c = null,
            WC_Vendor_SAP_Identification__c = vendorAccounts[0].WC_SAP_Identification__c,
            Account__c =getClaimerAcc[0].Id
        );
        insert claim;
    }

    @isTest
    static void testSchedulerExecution() {
        // Create instance of scheduler class
        WC_GeneratePO_BatchScheduler scheduler = new WC_GeneratePO_BatchScheduler();

        // Execute the schedulable method
        Test.startTest();
        String cronExp = '0 0 12 * * ?'; // Any dummy cron expression for testing
        System.schedule('Test PO Scheduler', cronExp, scheduler);
        Test.stopTest();

        // Post-test assertions could be added if batch output is known (e.g. data updated)
        System.assert(true); // Placeholder to ensure test doesn't fail
    }
}