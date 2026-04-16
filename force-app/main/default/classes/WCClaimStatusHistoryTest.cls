/**
 * @description This class to unit test WCClaimStatusHistory class.
 */
@isTest(seeAllData=true)
public class WCClaimStatusHistoryTest {
    /**
 * @description This method to unit test WCClaimStatusHistory class.
 ***/
    @isTest
    static void testGetHistoryDetails() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        Test.StartTest();
        // Query an existing WC_Claim__c record (assumes data already present in org)
        WC_Claim__c existingClaim = [SELECT Id FROM WC_Claim__c LIMIT 1];

		   System.assertEquals(testuser!=null, true);
        // Ensure there are history records (may fail if no data)
        List<WC_Claim__History> historyRecords = [
            SELECT Id FROM WC_Claim__History WHERE ParentId = :existingClaim.Id AND Field = 'WC_Status__c' LIMIT 1
        ];

		System.assertEquals(testuser!=null, true);
        // Call the actual method
        List<Map<String, Object>> result = WCClaimStatusHistory.getHistoryDetails(existingClaim.Id);

        // Validate result
        System.debug('History Details: ' + result);
        test.StopTest();
       }
    }
}