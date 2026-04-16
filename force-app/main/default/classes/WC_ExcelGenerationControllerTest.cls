/*===================================================================================
* Class        : WC_ExcelGenerationControllerTest
* Author       : Tarun Prasad (LTIMindtree)
* Version      : 1.0
* Description  : Test Class for WC_ExcelGenerationController.
* Created Date : 17-Apr-2025
* Iteration    : 1
* Date Modified             Modified By             Description of the update
==================================================================================*/
@isTest
private class WC_ExcelGenerationControllerTest {
/**
 * @description Setup() method to create test data -Account, Contacts, User.
 */ 
	@testSetup static void setup() {
        Id recordtypeIdVendor = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Vendor').getRecordTypeId();
        Account accVednor = new Account(Name = 'Vendor Account',RecordTypeId = recordtypeIdVendor,WC_Group_Code__c='123',WC_SAP_Identification__c='3244');
        insert accVednor;

        Id recordtypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Claimer').getRecordTypeId();
        Account acc = new Account(Name = 'Test Account', WC_Claimer_Category__c ='CA05',RecordTypeId = recordtypeId,
                                  WC_Authorization_AYS_RMS__c ='Dealer',WC_Country__c='IN',WC_Reporting_Organization__c='PH',
                                  WC_Vendor_Name__c = accVednor.Id,WC_Group_Code__c='123',WC_SAP_Identification__c='3244',
                                  WC_Vendor__c=accVednor.Id);
                                  
        insert acc;
		Contact con = new Contact();
		con.LastName = 'TestCon';
		con.AccountId = acc.Id;
		insert con;
		User u = new User();
		u.LastName = 'TestUser';
		u.ContactId = con.Id;
		u.Email = 'test@abc.com';
		u.Username = 'test@abc.com.wcms';
		u.Alias = 'tstUser';
		u.TimeZoneSidKey = 'America/Los_Angeles';
		u.LocaleSidKey = 'en_US';
		u.EmailEncodingKey = 'UTF-8';
		u.ProfileId = [SELECT Id FROM Profile WHERE Name = 'WC Finance'].Id;
		u.LanguageLocaleKey = 'en_US';
		insert u;
    }
/**
 * @description This method to test getAllPicklistLabels method of WC_ExcelGenerationController class
 */
@isTest
	private static void getAllPicklistLabelsTest(){
        User u = [SELECT id from User WHERE LastName = 'TestUser' LIMIT 1];
        System.runAs(u){
			Test.startTest();
			Map<String,String> picklistMap = WC_ExcelGenerationController.getAllPicklistLabels();
			Test.stopTest();
        }
	}
/**
 * @description This method to test getExcelMetadata method of WC_ExcelGenerationController class.
 */
@isTest
	public static void getExcelMetadataTest(){
        User u = [SELECT id from User WHERE LastName = 'TestUser' LIMIT 1];
        System.runAs(u){
			Test.startTest();
			Map<String,String> metadataMap = WC_ExcelGenerationController.getExcelMetadata();
			Test.stopTest();
			System.assert(!metadataMap.isEmpty(), 'Metadata map should not be empty');
        }
	}
    
    
    /**
 * @description This method to test getExcelConfigurationAllClaims method of WC_ExcelGenerationController class.
 */
/*@isTest
	public static void getExcelConfigurationAllClaimsTest(){
        User u = [SELECT id from User WHERE LastName = 'TestUser' LIMIT 1];
        System.runAs(u){
			Test.startTest();
			WC_ExcelGenerationController.getExcelConfigurationAllClaims();
			Test.stopTest();
        }
	}*/
/**
 * @description This method to test getExcelConfiguration method of WC_ExcelGenerationController class.
 */
/*@isTest
	static void testExcelConfig(){
         User u = [SELECT id from User WHERE LastName = 'TestUser' LIMIT 1];
		 System.runAs(u){
			WC_Excel_Configuration__c config = new WC_Excel_Configuration__c();
			config.WC_Column_API__c = 'WC_Batch_Identification__c';
			config.WC_Column_Name__c = 'Claimer Batch Identification';
			config.WC_Range__c = '10';
			config.WC_Column_Width__c = 28;
			config.WC_Data_Type__c = 'Text';
			config.WC_Section__c = 'Claim Identification';
			config.WC_Type__c = 'Dealer';
			config.WC_Sequence__c = 1;
			insert config;
			Test.startTest();
			List<WC_Excel_Configuration__c> excelConfig = WC_ExcelGenerationController.getExcelConfiguration();
			Test.stopTest();
			System.assertNotEquals(null, excelConfig);
		}
	}*/	
}