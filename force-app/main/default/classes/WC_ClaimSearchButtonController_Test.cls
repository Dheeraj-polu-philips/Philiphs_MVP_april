/*===================================================================================
* Class :           WC_ClaimSearchButtonController_Test
* Author :          Saurabh Kasar
* Version :         1.0
* Description :     Test class for WC Community Claim Search button controller.
* Created Date :    24 March 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________

==================================================================================*/
/**
* @description Test class for WC Community Claim Search button controller.
*/
@isTest(seeAllData=false)
public class WC_ClaimSearchButtonController_Test {
	/**
 	* @description Test method to test field labels for claim object
 	*/
	@isTest
	public static void getFieldLabelTest(){
		User testUser = [Select Id, Name from user where Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			Test.StartTest();
			Map<String,String> apiToLabel = WC_ClaimSearchButtonController.getFieldLabel();
			Assert.areEqual('Status',apiToLabel.get('WC_Status__c'),'Map contains Status field');
			Test.StopTest();
		}
	}
	/**
 	* @description Test method to test picklist labels for picklist fields 
	*/
	@isTest
	public static void getPicklistLabelTest(){
		User testUser = [Select Id, Name from user where Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			Test.StartTest();
			Map<String,String> picklistApiToLabel = WC_ClaimSearchButtonController.getPicklistLabel('WC_News__c','WC_Buttons__c', new List<String>{'Cancel','Search'});
			Assert.areEqual('Cancel',picklistApiToLabel.get('Cancel'),'Map contains Cancel Label');
			Assert.areEqual('Search',picklistApiToLabel.get('Search'),'Map contains Search Label');
			Test.StopTest();
		}
	}
	/**
 	* @description Test method to test picklist values for picklist fields 
	*/
	@isTest
	public static void getPicklistValuesTest(){
		User testUser = [Select Id, Name from user where Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			Test.StartTest();
			Map<String,String> picklistValues = WC_ClaimSearchButtonController.getPicklistValues('WC_Claim__c', 'WC_Status__c');
			Assert.areEqual('Draft',picklistValues.get('Draft'),'Map contains Draft Label');
			Assert.areEqual('Accepted',picklistValues.get('Accepted'),'Map contains Cancel Label');    
			Test.StopTest();
		}
	}
	/**
 	* @description Test method to test return of claimed products
	*/
	@isTest
	public static void getClaimedProductsTest(){
		User testUser = [Select Id, Name from user where Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			Test.StartTest();
			List<SObject> listProducts = WC_ClaimSearchButtonController.getClaimedProducts('');
			Assert.areEqual(0,listProducts.size(),'Query is run without error');
			Test.StopTest();
		}
	}
	/**
 	* @description  Method to get claims for community user
	*/
	@isTest
	public static void getClaimsTest(){
		User testUser = [Select Id, Name from user where Id=:UserInfo.getUserID()];
		System.runAs(testUser){
			Test.StartTest();
			Map<String,String> inputMap = new Map<String,String>();
			inputMap.put('startDate',String.valueOf(System.Today()-1));
			inputMap.put('endDate',String.valueOf(System.Today()));
			inputMap.put('WC_Status__c','Draft');
			List<WC_Claim__c> listClaims = WC_ClaimSearchButtonController.getClaims(inputMap);
			Assert.areEqual(0,listClaims.size(),'Query is run without error');
			Test.StopTest();
		}
	}
}