/*===================================================================================
* Class        : WC_UserAutoOnboardingControllerTest
* Author       : Tarun Prasad (LTIMindtree)
* Version      : 1.0
* Description  : Test Class for WC_UserAutoOnboardingController.
* Created Date : 17-Apr-2025
* Iteration    : 1
* Date Modified             Modified By             Description of the update
==================================================================================*/
@isTest
private class WC_UserAutoOnboardingControllerTest {
    private static final String WC_ROLE = 'WC Claim Desk';
    private static final String WC_EMAIL = 'testwcms12@onboard.com';
/**
 * @description Setup() method to create test data -Account, Contacts, User.
 */      
	@testSetup static void setup() {
		Account acc = new Account();
		acc.Name = 'TestAcc';
        acc.OwnerId = [SELECT id from User where UserRoleId!='' LIMIT 1].Id;
		insert acc;
		
		List<Contact> conList = new List<Contact>();
		Contact con1 = new Contact(
			FirstName = 'WCMS',
			LastName = 'Community User1',
			Email = WC_EMAIL,
			AccountId = acc.Id,
			WC_Role__c = WC_ROLE,
			WC_Language__c = 'de',
			WC_Locale__c = 'de',
			CurrencyIsoCode = 'USD'
		);
		conList.add(con1);
	  
		Contact con2 = new Contact(
			FirstName = 'WC',
			LastName = 'Community User2',
			Email = WC_EMAIL,
			AccountId = acc.Id,
			WC_Role__c = WC_ROLE,
			WC_Language__c = 'de',
			WC_Locale__c = 'de',
			CurrencyIsoCode = 'USD'
		);
		conList.add(con2);
		
		Contact con3 = new Contact(
			LastName = 'Community User3',
			Email = WC_EMAIL,
			AccountId = acc.Id,
			WC_Role__c = WC_ROLE,
			WC_Language__c = 'de',
			WC_Locale__c = 'de',
			CurrencyIsoCode = 'USD'
		);
		conList.add(con3);     
		insert conList;
		
		User u = new User();
		u.LastName = 'WCMS';
		u.ContactId = con1.Id;
		u.Email = 'test@abc.com';
		u.Username = 'test@abc.com.wcms';
		u.Alias = 'tstUser';
		u.TimeZoneSidKey = 'America/Los_Angeles';
		u.LocaleSidKey = 'en_US';
		u.EmailEncodingKey = 'UTF-8';
		u.ProfileId = [SELECT Id FROM Profile WHERE Name = 'WC Finance'].Id;
		u.LanguageLocaleKey = 'en_US';
		u.CurrencyIsoCode = 'EUR';
		insert u;
	}
/**
 * @description This method to test getProfileId method of WC_UserAutoOnboardingController class.
 */ 
	@isTest
	static void getProfileIdTest() {
        User u = [SELECT id from User WHERE LastName = 'WCMS' LIMIT 1];
        System.runAs(u){
			List<Contact> conList = new List<Contact>();
			Map<String,Id> profileMap = new Map<String,Id>();
			Contact contact = [SELECT Id, FirstName, LastName, Email, Contact_Status__c,Account.WC_Country__c, 
						   		WC_Language__c, WC_Locale__c, WC_Role__c, WC_WCMS_Contact__c, CurrencyIsoCode
						   		FROM Contact where FirstName = 'WCMS' LIMIT 1];      
			conList.add(contact);  
			Test.startTest();
			profileMap = WC_UserAutoOnboardingController.getProfileId(conList);
			Test.stopTest();
			System.assertNotEquals(null, profileMap.values());
        }
	}
/**
 * @description This method to test createUser method of WC_UserAutoOnboardingController class.
 * When no contact is found.
 */
	@isTest
	static void createUserTest1() {
        User u = [SELECT id from User WHERE LastName = 'WCMS' LIMIT 1];
        System.runAs(u){
			List<Contact> conList = [SELECT Id FROM Contact WHERE name = 'Test'];
			List<Id> contactIdList = new List<Id>();
			for(Contact con : conList){
				contactIdList.add(con.id);
			}
			test.startTest();
			WC_UserAutoOnboardingController.createUser(contactIdList);
			test.stopTest();
        }
	}
/**
 * @description This method to test createUser method of WC_UserAutoOnboardingController class.
 * When a contact is found where firstname not equal to null and firstname character length > 3.
 */
	@isTest
	static void createUserTest2() {
        User u = [SELECT id from User WHERE LastName = 'WCMS' LIMIT 1];
        System.runAs(u){
			Contact contact = [SELECT Id, FirstName, LastName, Email, Contact_Status__c,Account.WC_Country__c, 
						   		WC_Language__c, WC_Locale__c, WC_Role__c, WC_WCMS_Contact__c, CurrencyIsoCode
						   		FROM Contact where FirstName = 'WCMS' LIMIT 1];      
			List<Id> contactIdList = new List<Id>();
			contactIdList.add(contact.Id);  
			test.startTest();
			WC_UserAutoOnboardingController.createUser(contactIdList);
			test.stopTest();
        }
	}
/**
 * @description This method to test createUser method of WC_UserAutoOnboardingController class.
 * When a contact is found where firstname not equal to null and firstname character length < 3.
 */
	@isTest
	static void createUserTest3() {
        User u = [SELECT id from User WHERE LastName = 'WCMS' LIMIT 1];
        System.runAs(u){
			Contact contact = [SELECT Id, FirstName, LastName, Email, Contact_Status__c,Account.WC_Country__c, 
						   		WC_Language__c, WC_Locale__c, WC_Role__c, WC_WCMS_Contact__c, CurrencyIsoCode
						   		FROM Contact where FirstName = 'WC' LIMIT 1];      
			List<Id> contactIdList = new List<Id>();
			contactIdList.add(contact.Id);  
			test.startTest();
			WC_UserAutoOnboardingController.createUser(contactIdList);
			test.stopTest();
        }
	}
/**
 * @description This method to test createUser method of WC_UserAutoOnboardingController class.
 * When a contact is found where firstname equal to null.
 */   
	@isTest
	static void createUserTest4() {
        User u = [SELECT id from User WHERE LastName = 'WCMS' LIMIT 1];
        System.runAs(u){
			Contact contact = [SELECT Id, FirstName, LastName, Email, Contact_Status__c,Account.WC_Country__c, 
						   		WC_Language__c, WC_Locale__c, WC_Role__c, WC_WCMS_Contact__c, CurrencyIsoCode
						   		FROM Contact where LastName = 'Community User3' LIMIT 1];      
			List<Id> contactIdList = new List<Id>();
			contactIdList.add(contact.Id);  
			test.startTest();
			WC_UserAutoOnboardingController.createUser(contactIdList);
			test.stopTest();
        }
	}
/**
 * @description This method to test updateUserDetails method of WC_UserAutoOnboardingController class.
 * When a user is found and existing field value doesn't match with contact field value.
 */	
	@isTest
	public static void updateUsersDetailsTest() {
		Contact contact = [SELECT Id, FirstName, LastName, Email, Contact_Status__c,Account.WC_Country__c, 
						   WC_Language__c, WC_Locale__c, WC_Role__c, WC_WCMS_Contact__c, CurrencyIsoCode
						   FROM Contact where FirstName = 'WCMS' LIMIT 1];      
		List<Id> contactIdList = new List<Id>();
		contactIdList.add(contact.Id);
		User user = [SELECT id, FirstName, LastName, Email, Username, ProfileId, Profile.Name,
					IsActive, ContactId, LanguageLocaleKey, LocaleSidKey, CurrencyIsoCode
					FROM User where LastName = 'WCMS' LIMIT 1];
		System.runAs(user){
			Test.startTest();
			WC_UserAutoOnboardingController.updateUserDetails(contactIdList);
			Test.stopTest();
		}
	}
}