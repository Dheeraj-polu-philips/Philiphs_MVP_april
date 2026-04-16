@isTest(SeeAllData=false)
public class WC_APILogging_UtilityTest {
    @TestSetup
    static void setupTestData() {
        List<wc_Claim__c> claimList= WC_TestDataFactory.createClaim(false,2);
        insert claimList;
    }
    @isTest
    static void testWC_APILogging_Utility() {
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser1){
            String res = 'res';
            String req = 'req';
            wc_Claim__c claims = [SELECT Id, WC_PO_Number__c FROM wc_Claim__c LIMIT 1];
            Test.startTest();
                WC_APILogging_Utility.apilog(res,req,claims.Id,'1',200,'MSP','');
                WC_APILogging_Utility.apilog(res,req,claims.Id,'1',200,'SO','');
                WC_APILogging_Utility.apilog(res,req,claims.Id,'1',200,'Shipment','');
                WC_APILogging_Utility.apilog(res,req,claims.Id,'1',200,'PO-Create',claims.WC_PO_Number__c);
                WC_APILogging_Utility.apilog(res,req,claims.Id,'1',200,'JanrainForContractNo',''); // Added for the Story 3865746
            Test.stopTest();
        }
    }
    
}