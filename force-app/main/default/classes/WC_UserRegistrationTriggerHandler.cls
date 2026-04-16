/*===================================================================================
* Class :           WC_UserRegistrationTriggerHandler
* Author :          Vaibhav Khodankar
* Version :         1.0
* Description :     3485169: New user registration
* Created Date :    08-Jan-2025
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/

/*
*  description  This class used as Handler class for the User Registration and for all the trigger event having seperate method to handle the business logic 
*/
public  without sharing class WC_UserRegistrationTriggerHandler{
	/**
	* @description  Method to handle before insert context
	* @param lstNewUR
	*/
	public static void beforeInsertHandler(List<WC_User_Registration__c> lstNewUR){
		List<WC_Country_Config__mdt> countryConfig = new List<WC_Country_Config__mdt>();
		String locale = '';
		try{
			for(WC_User_Registration__c ur : lstNewUR){
				countryConfig = [SELECT WC_Language__c, WC_Locale__c
								 FROM WC_Country_Config__mdt
								 WHERE WC_Language__c = :ur.WC_Language__c AND WC_Country_ISO_Code__c = :ur.WC_Address__CountryCode__s LIMIT 1];
				if(countryConfig.size() > 0){
					locale = countryConfig[0].WC_Locale__c.trim();
				}
				else{
					countryConfig = [SELECT WC_Language__c, WC_Locale__c FROM WC_Country_Config__mdt WHERE WC_Language__c = :ur.WC_Language__c LIMIT 1];
					if(countryConfig.size() > 0){
						locale = countryConfig[0].WC_Locale__c.trim();
					}
					else{
						locale = 'en_EN';
					}
				}
				Blob binaryData = Blob.valueOf(ur.WC_Email_Address__c+ur.WC_Name__c+DateTime.Now());
				Site siteObj = [SELECT Id, Name, Subdomain, UrlPathPrefix  FROM Site WHERE Name = 'Philips_Claim_Management' Limit 1];
				String communityBaseUrl = [SELECT Id, SecureUrl FROM SiteDetail  WHERE DurableId = :siteObj.Id].SecureUrl;
				ur.WC_Encoded_Verification_Link__c = CommunityBaseUrl + '/s/emailverification?language=' + locale + '&regId=' + EncodingUtil.urlEncode(EncodingUtil.base64Encode(binaryData), 'UTF-8');
			}
			system.debug(lstNewUR);
		}catch(Exception ex){
			WC_ErrorLoggerClass.createErrorLog('WCMSCommunity','NA','WC_UserRegistrationTriggerHandler',ex,'NA',null,'UserReg');
		}
	}
}