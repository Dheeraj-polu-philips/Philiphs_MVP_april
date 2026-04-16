/*===================================================================================
* Class :           WC_OTPGeneratorTest
* Author :          Vaibhav Khodankar
* Version :         1.0
* Description :     User Story 3512307: Two-Factor Authentication while logging in
* Created Date :    28-Jan-2025
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/

/* This class is test class for WC_OTPGenerator */
@isTest
private class WC_OTPGeneratorTest {
    static testMethod void getCode() {
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            List<WC_OTPGenerator.OTPResult> result = WC_OTPGenerator.generate();
			System.Assert.isTrue(result[0].OTPCode!='');
            Test.StopTest();
        }
    }
}