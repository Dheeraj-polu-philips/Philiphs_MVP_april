/*Created Date: 21-06-2024  US 3207621
  Created By: Sayali J
  Description: This is the test class for the BP_DeleteLeadEveryMonthBatch and   BP_ScheduleDeleteLeadBatch
 				class .
*/
@isTest (SeeAllData=false)
public class BP_DeleteLeadEveryMonthBatchTest {
    @testSetup
    static void setup() {
        List<Lead> leads = new List<Lead>();
        for (Integer i = 0; i < 200; i++) {
            leads.add(new Lead(LastName = 'Test' + i, Company = 'Test Company', Bp_IsDeleted__c = true, Status = 'Disqualified',BP_Is_OHC_Lead__c = true));
        }
        insert leads;
        system.debug('leads--'+leads);
    }
 
    @isTest
    static void testBatchExecution() {
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName', 'LastName', pf.Id);
        insert ohcDACHUser; 
        system.runAs(ohcDACHUser)
        {
            Test.startTest();
            BP_DeleteLeadEveryMonthBatch batch = new BP_DeleteLeadEveryMonthBatch();
            system.debug('batchSize----->'+batch);
            Database.executeBatch(batch, 200); // Adjust batch size if necessary
            Test.stopTest();
        }
     }
    
    @isTest
    static void testScheduleBatchExecution() {
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName', 'LastName', pf.Id);
        insert ohcDACHUser; 
        system.runAs(ohcDACHUser)
        {
            Test.startTest();
            // Schedule the batch job
            String cronStr = '0 0 1 * * ?'; // Future date to ensure it runs during the test
            BP_ScheduleDeleteLeadBatch schedJob = new BP_ScheduleDeleteLeadBatch();
            System.schedule('Test Scheduled Batch', cronStr, schedJob);
            Test.stopTest();
        }
    }
}