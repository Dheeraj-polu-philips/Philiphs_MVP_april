/********************************************
@Project: Oral Health care
@Created Date: 05-07-2024  US 3234470
@Created By: Sayali J
@Description: This is the schedulable class for BP_DeleteContactDailyBatch and BP_ScheduleDeleteContactDailyBatch.
*********************************************************************/
@isTest (SeeAllData=false)
public class BP_DeleteContactDailyBatchTest {
    
    @testSetup
    static void setup() {
        Test.startTest(); 
        
        Account acc= new Account(Name='OHC Account Test',BillingPostalCode='32159',BP_is_OHC_Account__c = true, BillingCountry='Germany', BillingCity = 'Minipolis',
                                 BillingCountryCode='DE',BP_Market__c='DACH', phone = '98989');            
        system.debug('account for test is : ' +acc);
        Insert acc;
        
        Contact con = new Contact(FirstName = 'D2BContact', LastName = 'Test', MobilePhone = '+9187766543', Language__c = 'English',
                                  AccountId = acc.Id, Email = 'contacttest@test.com', BP_Market__c = 'DACH',
                                  Bp_IsDeleted__c = true,BP_DeletionScheduledTime__c =System.now().addHours(-25));     
        insert con;            
        Test.stopTest();
    }
    
    
    @isTest
    static void testBatchExecution() {
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName', 'LastName', pf.Id);
        insert ohcDACHUser; 
        system.runAs(ohcDACHUser)
        {
            Test.startTest();
            BP_DeleteContactDailyBatch batch = new BP_DeleteContactDailyBatch();
            system.debug('batchSize----->'+batch);
            Database.executeBatch(batch, 200); // Adjust batch size if necessary
            Test.stopTest();
        }
    }
    
    @isTest
    static void jobScheduleBatchExecutionTest() {
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName', 'LastName', pf.Id);
        insert ohcDACHUser; 
        system.runAs(ohcDACHUser)
        {
            Test.startTest();
            // Schedule the batch job
            String cronStr = '0 0 1 * * ?'; // Future date to ensure it runs during the test
            BP_ScheduleDeleteContactDailyBatch schedJob = new BP_ScheduleDeleteContactDailyBatch();
            System.schedule('Test delete contact Scheduled Batch', cronStr, schedJob);
            Test.stopTest();
        }
    }
}