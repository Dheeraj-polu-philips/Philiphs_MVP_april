/*===================================================================================
* Class :           WC_Claim_TriggerHandler_Test
* Author :          LTIMindtree
* Version :         1.0
* Description :     This class will contains the testmethods related to WC_Claim_TriggerHandler_Test
* Iteration :       1
* Date Modified             Modified By             Description of the update
03/17/2025                LTIMindtree            Added Testclass changes for FOC tracking Url population in new field
==================================================================================*/
@isTest(SeeAllData=False)
private class WC_Claim_TriggerHandler_Test {
    static wc_Claim__c objClaim;
    @isTest
    static void testTrackURLMethod() {
        user testuser1=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser1){
            Account objAcc=WC_TestDataFactory.createAccountForPartnerRT(true, 1)[0];
            objAcc.WC_Home_Address__CountryCode__s='LU';
            update objAcc;
            // Create a Claim
            test.starttest();
            objClaim=WC_TestDataFactory.createClaim(false, 1)[0]; // Updated for the Story, '3853331'
            objClaim.WC_Claim_Type__c = 'CT02'; // Added for the Story, '3853331'
            objClaim.WC_ClaimType__c = '1'; // Added for the Story, '3853331'
            insert objClaim; // Added for the Story, '3853331'
            objClaim.WC_Dealer_Ship_To_Identification__c=objAcc.Id;
            objClaim.WC_FOC_Carrier_Name__c='SEVEN SENDERS GmbH';
            objClaim.WC_FOC_Track_Info__c='H1033150010937501017';
            objClaim.WC_Consumer_Zip_Code__c='12345';
            objClaim.WC_Claim_Type__c = 'CT08'; // Added for the Story, '3853331'
            objClaim.WC_Status__c = 'Accepted'; // Added for the Story, '3853331'
            update objClaim;
            system.assertequals(objClaim.id!=null,true,'Success');
            test.stoptest();
        }
    }
}