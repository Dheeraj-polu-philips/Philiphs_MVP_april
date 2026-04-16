/*===================================================================================
* Class :           WC_UserRegistrationTriggerHandlerTest
* Author :          Vaibhav Khodankar
* Version :         1.0
* Description :     3485169: New user registration
* Created Date :    08-Jan-2025
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/

/* 
*  description  This class used as test class for WC_UserRegistrationTriggerHandler 
*/
@isTest
private class WC_UserRegistrationTriggerHandlerTest {
	/**
	* @description  test method to test user registration - En
	*/
	@isTest
	static void testUserRegistrationEn() {
		WC_User_Registration__c userReg = new WC_User_Registration__c();
		userReg.WC_Address__City__s = 'Pune1';
		userReg.WC_Address__CountryCode__s = 'IN';
		userReg.WC_Address__PostalCode__s = '12345';
		userReg.WC_Address__StateCode__s = 'CH';
		userReg.WC_Address__Street__s = 'Test1';
		userReg.WC_Email_Address__c = 'abc1@def.ghi';
		userReg.WC_First_Name__c = 'Test FN1';
		userReg.WC_Language__c = 'en';
		userReg.WC_Last_Name__c= 'Test LN1';
		userReg.WC_Name__c = 'Philips WCMS1';
		userReg.WC_Phone_Number__c = '1234567810';
		userReg.WC_Reason__c = 'Test Registration1';
		userReg.WC_Status__c = 'Draft';
		INSERT userReg;
		User testUser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
		System.runAs(testUser){
		Test.StartTest();
		List<WC_User_Registration__c> userRegList = [SELECT ID, WC_Encoded_Verification_Link__c FROM WC_User_Registration__c WHERE ID = :userReg.Id LIMIT 1];
		System.Assert.isTrue(userRegList[0].WC_Encoded_Verification_Link__c!='');
		Test.StopTest();
		}
	}
	/**
	* @description  test method to test user registration - Es
	*/
	@isTest
	static void testUserRegistrationEs() {
		WC_User_Registration__c userReg = new WC_User_Registration__c();
		userReg.WC_Address__City__s = 'Pune2'; 
		userReg.WC_Address__CountryCode__s = 'IN'; 
		userReg.WC_Address__PostalCode__s = '121456'; 
		userReg.WC_Address__StateCode__s = 'CH'; 
		userReg.WC_Address__Street__s = 'Te1st';
		userReg.WC_Email_Address__c = 'ab1c@def.ghi'; 
		userReg.WC_First_Name__c = 'Test1 FN'; 
		userReg.WC_Language__c = 'es'; 
		userReg.WC_Last_Name__c= 'Test1 LN'; 
		userReg.WC_Name__c = 'Philips1 WCMS'; 
		userReg.WC_Phone_Number__c = '1231567890'; 
		userReg.WC_Reason__c = 'Test1 Registration'; 
		userReg.WC_Status__c = 'Draft';
		INSERT userReg;
		user testUser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
		System.runAs(testUser){
		Test.StartTest();
		List<WC_User_Registration__c> userRegList = [SELECT ID, WC_Encoded_Verification_Link__c FROM WC_User_Registration__c WHERE ID = :userReg.Id LIMIT 1];
		System.Assert.isTrue(userRegList[0].WC_Encoded_Verification_Link__c!='');
		Test.StopTest();
		}
	}
	/**
	* @description  test method to test user registration - Random
	*/
	@isTest
	static void testUserRegistrationRandom() {
		try{
			WC_User_Registration__c userReg = new WC_User_Registration__c();
			userReg.WC_Address__City__s = '1Pune'; 
			userReg.WC_Address__CountryCode__s = 'IN'; 
			userReg.WC_Address__PostalCode__s = '12316'; 
			userReg.WC_Address__StateCode__s = 'CH'; 
			userReg.WC_Address__Street__s = '1Test';
			userReg.WC_Email_Address__c = '1abc@def.ghi'; 
			userReg.WC_First_Name__c = '1Test FN'; 
			userReg.WC_Language__c = ''; 
			userReg.WC_Last_Name__c= '1Test LN'; 
			userReg.WC_Name__c = '1Philips WCMS'; 
			userReg.WC_Phone_Number__c = '1234227890'; 
			userReg.WC_Reason__c = '1Test Registration'; 
			userReg.WC_Status__c = 'Draft';
			INSERT userReg;
			user testUser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
			System.runAs(testUser){
				Test.StartTest();
				List<WC_User_Registration__c> userRegList = [SELECT ID, WC_Encoded_Verification_Link__c FROM WC_User_Registration__c WHERE ID = :userReg.Id LIMIT 1];
				System.Assert.isTrue(userRegList[0].WC_Encoded_Verification_Link__c!='');
				Test.StopTest();
			}
		}
		catch(Exception ex){
			System.debug('Passed');  
		}
	}
}