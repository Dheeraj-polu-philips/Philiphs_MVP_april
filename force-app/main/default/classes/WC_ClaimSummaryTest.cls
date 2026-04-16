/*===================================================================================
* Class :           WC_ClaimSummaryTest
* Author :          Navdeep Pundeer
* Version :         1.0
* Description :     To get the count of claim status
* Created Date :    05 May 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________
LTIMindtree           Second version (MVP 1.0)
==================================================================================*/
@isTest
private class WC_ClaimSummaryTest {
    /**
 * @description This method to unit test WC_ClaimSummary class.
 */
    @TestSetup
    public static void testGetClaimStatusCounts() {
        Account acc;
        contact c1 ;
        User adminUser = [Select Id, UserRoleId From User Where Profile.Name='System Administrator' and isactive=true Limit 1];
        System.runAs(adminUser) {
            acc = new Account();
            acc.Name = 'TestAcc';
            insert acc;
            c1 = new contact(
                LastName = 'Community User',
                Email = 'testwcms12@onboard.com',
                accountID = acc.Id    
            );
            insert c1;
        }
        User u1 = new User();
        u1.LastName = 'WCMS';
        u1.ContactId = c1.Id;
        u1.Email = 'testwcms12@onboard.com';
        u1.Username = 'testwcms12@onboard.com.wcms';
        u1.Alias = 'tstUser';
        u1.TimeZoneSidKey = 'America/Los_Angeles';
        u1.LocaleSidKey = 'en_US';
        u1.EmailEncodingKey = 'UTF-8';
        u1.ProfileId = [SELECT Id FROM Profile WHERE Name = 'WC Finance'].Id;
        u1.LanguageLocaleKey = 'en_US';
        u1.CurrencyIsoCode = 'EUR';
        insert u1;
        
        User u = [SELECT Id FROM User WHERE LastName = 'WCMS'];
        System.runAs(u) {
            Test.startTest();
            Map<String, Integer> counts = WC_ClaimSummary.getClaimStatusCounts();
            System.assertEquals(counts!=null, true);
            Test.stopTest();
        }
    }
    /**
 * @description This method to unit test WC_ClaimSummary.getClaimsByStatus.
 */
    @IsTest
    static void getClaimsByStatusTest() {
        User u = [SELECT Id FROM User WHERE LastName = 'WCMS'];
        System.runAs(u) {
            Test.startTest();
        	List<WC_Claim__c> claims = WC_ClaimSummary.getClaimsByStatus('Draft');
            System.assertEquals(claims!=null, true);
            Test.stopTest();
        }
    }
    /**
 * @description This method to unit testWC_ClaimSummary.getListViewId.
 */
    
    @IsTest
    public static void getListViewIdTest(){
        User u = [SELECT Id FROM User WHERE LastName = 'WCMS'];
        System.runAs(u) {
            Test.startTest();
        	Map<String,String> listViewMap = new Map<String,String>();
        	listViewMap = WC_ClaimSummary.getListViewId();
            System.assertEquals(listViewMap!=null, true);
            Test.stopTest();
        }
    }
    /**
 * @description This method to unit test getFieldLabelTest.
 */
    @IsTest
    public static void getFieldLabelTest(){
        User u = [SELECT Id, Name FROM User WHERE email = 'testwcms12@onboard.com'];
        Test.startTest();
        System.runAs(u) {
            WC_ClaimSummary.getFieldLabel();
        }
        System.assertEquals(u!=null, true);
        Test.stopTest();
        System.assertEquals('Claim Summary', WC_ClaimSummary.getFieldLabel().get('Claim Summary'));
    }
}