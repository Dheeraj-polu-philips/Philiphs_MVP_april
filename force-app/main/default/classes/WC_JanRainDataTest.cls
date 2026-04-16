/**  ===================================================================================
* @Class :           WC_JanRainDataTest
* @Author :          Mayank Agarwal
* @Version :         1.0
* @description :     This class is written to get Consumer and Products records from Janrain and copy them in SFDC.
* @Created Date :    08-July-2024
* @Iteration :       1
* @Date Modified             Modified By             Description of the update
________________________________________________________________________________
  08-July-2024               LTIMindtree             First version (MVP 1.0)
================================================================================== */
@isTest(SeeAllData=false)
public class WC_JanRainDataTest {
/**
 * @description This method to test the method of WC_JanRainData class.
 */
    static User testUser;
    
    static void setupJanrainSettings() {
        
        if (testUser==null){
            Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
            String uniqueUsername = 'janrainuser_' + DateTime.now().getTime() + '@example.com';

            testUser = new User(
                Alias = 'juser',
                Email = 'janrainuser@example.com',
                EmailEncodingKey = 'UTF-8',
                LastName = 'JanRainUser',
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                ProfileId = p.Id,
                TimeZoneSidKey = 'America/Los_Angeles',
                UserName = uniqueUsername
                );
                            insert testUser;
        }


        if (B2C_JanRainSetting__c.getValues('JanRainSetting') == null) {
            B2C_JanRainSetting__c setting = new B2C_JanRainSetting__c();
            setting.Name = 'JanRainSetting';
            setting.B2C_ID__c = 'testClientId';
            setting.B2C_Secret__c = 'testSecret';
            setting.B2C_URL__c = 'https://test.janrain.com/entity.find?type_name=user';
            setting.B2C_JanrainURLProductData__c = 'https://test.janrain.com/product.find?type_name=product';
            insert setting;
        }
    }
/**
 * @description This method to test the method of WC_JanRainData class.
 */
    @isTest
    static void testInvokeJanRainFromUI_WithWarranty() {
        setupJanrainSettings();
		System.runAs(testUser) {
        Test.startTest();
        B2C_JanrainProductDataWrapper result = WC_JanRainData.invokeJanRainFromUI('test@example.com', '58PFL9956H/12');
        Test.stopTest();

        System.assertEquals('YES', result.statusCode, 'Expected YES for extended warranty');
    	}
    }
/**
 * @description This method to test the method of WC_JanRainData class.
 */
    @isTest
    static void testInvokeJanRainFromFuture() {
        setupJanrainSettings();
		System.runAs(testUser) {
        Master_Product__c product = new Master_Product__c();
        product.Name = '58PFL9956H/12';
        insert product;

        wc_Claim__c claim = new wc_Claim__c();
        claim.WC_Consumer_EmailAddr__c = 'test@example.com';
        claim.WC_Product_Model__c = product.Id;
        insert claim;

        Test.startTest();
        WC_JanRainData.invokeJanRainFromFuture(new List<wc_Claim__c>{ claim });
        Test.stopTest();

        wc_Claim__c updatedClaim = [SELECT WC_Has_Extended_Warranty__c, WC_Extended_Warranty_Date__c, WC_Interim_Status__c FROM wc_Claim__c WHERE Id = :claim.Id];

        System.assertEquals(true, updatedClaim.WC_Has_Extended_Warranty__c);
        System.assertEquals(Date.newInstance(2019, 6, 6), updatedClaim.WC_Extended_Warranty_Date__c); // Based on mock JSON
        System.assertEquals('Janrain Completed', updatedClaim.WC_Interim_Status__c);
        }
    }
}