@isTest
public class WC_OnHoldClaimReprocessBatchTest {
    
    @isTest
    static void testBatchExecution() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){

        List<WC_Claim__c> claimsToInsert = new List<WC_Claim__c>();

        claimsToInsert.add(new WC_Claim__c(
            Name = 'Test Claim 1',
            WC_Claim_Origin__c = 'EACEM',
            WC_Status__c = 'Submission on-hold'
        ));

        claimsToInsert.add(new WC_Claim__c(
            Name = 'Test Claim 2',
            WC_Claim_Origin__c = 'EXCEL',
            WC_Status__c = 'Submission on-hold'
        ));

        claimsToInsert.add(new WC_Claim__c(
            Name = 'Test Claim 3',
            WC_Claim_Origin__c = 'Service Desk',
            WC_Status__c = 'Valorization on-hold',
            WC_Previous_Status__c = 'Submitted'
            //WC_Previous_CaseId__c = 
        ));

        insert claimsToInsert;

        Test.startTest();
            WC_OnHoldClaimReprocessBatch batch = new WC_OnHoldClaimReprocessBatch();
            Database.executeBatch(batch, 200);
        Test.stopTest();

        List<WC_Claim__c> updatedClaims = [
            SELECT Id, WC_Claim_Origin__c, WC_Status__c, WC_Case__c
            FROM WC_Claim__c
            WHERE Id IN :claimsToInsert
        ];
        }
    }
}