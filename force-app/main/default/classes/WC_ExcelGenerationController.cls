/*===================================================================================
* Class         : WC_ExcelGenerationController
* Author        : Tarun Prasad (LTIMindtree)
* Version       : 1.0
* Description   : Returns data/metadata records to excel generation LWC component.
* Created Date  : 22-Mar-2025
* Iteration     : 1
* Date Modified             Modified By             Description of the update
==================================================================================*/
/**
 * @description  This class is used to extract WC_Excel_Configuration__c records.
 * Contains method to retrieve the picklist label for translation purpose.
 * It contains 2 other methods to extract and return the data to the WC_Community_ExcelGeneration LWC component.
 */
public without sharing class WC_ExcelGenerationController {
/**
 * @description To extract all picklistvalue label of WC_Excel_Configuration__c object.
 * @return Map<String,String>
 */
	@AuraEnabled(cacheable=true)
	public static Map<String,String> getAllPicklistLabels(){
		Map<String,String> picklistValueLabels = new Map<String,String>();
		String obj = 'WC_Excel_Configuration__c';
		Schema.SObjectType objSchema = Schema.getGlobalDescribe().get(obj);
		Map<String, Schema.SObjectField> fieldMap = objSchema.getDescribe().fields.getMap();
		for(String fieldName : fieldMap.keySet()){
			Schema.DescribeFieldResult fieldResult = fieldMap.get(fieldName).getDescribe();
			if(fieldResult.getType() == Schema.DisplayType.Picklist && fieldResult.isCustom()){
				List<Schema.PicklistEntry> picklistEntries = fieldResult.getPicklistValues();
				for(Schema.PicklistEntry entry : picklistEntries){
					picklistValueLabels.put(entry.getValue(),entry.getLabel());
				}
			}
		}
		return picklistValueLabels;
	}
/**
 * @description This method is used to extract WC_Excel_Configuration_Setting__mdt records.
 * @return Map<String,String>
 */
	@AuraEnabled(cacheable=true)
	public static Map<String,String> getExcelMetadata(){
		Map<String,String> excelMetadataRecords = new Map<String,String>();		
		List<WC_Excel_Configuration_Setting__mdt> excelConfig = [SELECT id,MasterLabel, DeveloperName,WC_Value__c 
																 FROM WC_Excel_Configuration_Setting__mdt ];	
		if(!excelConfig.isEmpty()){
			for(WC_Excel_Configuration_Setting__mdt config : excelConfig){
				excelMetadataRecords.put(config.MasterLabel,config.WC_Value__c);
			}
		}                                                      
		return excelMetadataRecords;
	}
/**
 * @description This method is used to extract WC_Excel_Configuration__c records.
 * @return List<WC_Excel_Configuration__c>
 */
	@AuraEnabled(cacheable=true)
	public static List<WC_Excel_Configuration__c> getExcelConfiguration(){
		List<User> userInfo = [SELECT Id,Contact.Account.WC_Claimer_Category__c,Contact.Account.CurrencyIsoCode 
								FROM User WHERE Id =: UserInfo.getUserId()];		
		String category;
		if(!userInfo.isEmpty()){
			category = userInfo[0].Contact.Account.WC_Claimer_Category__c.contains('CA05') ? 'Dealer' : 'WorkShop';
		}		
		List<WC_Excel_Configuration__c> excelConfig = [SELECT WC_Section__c, WC_Column_Name__c, WC_Column_API__c,
													  WC_Data_Type__c, WC_Range__c, WC_Type__c, WC_Color_Code__c, WC_Column_Width__c
													  FROM WC_Excel_Configuration__c WHERE 
													  WC_Type__c = :category or WC_Type__c ='Both' order by WC_Sequence__c ];		
		if(!excelConfig.isEmpty()){
			return excelConfig;
		}
		return null;
	}

	/**
 * @description This method is used to extract WC_Excel_Configuration__c records.
 * @return List<WC_Excel_Configuration__c>
 */
	@AuraEnabled(cacheable=true)
	public static List<WC_Excel_Configuration__c> getExcelConfigurationAllClaims(){
		List<User> userInfo = [SELECT Id,Contact.Account.WC_Claimer_Category__c,Contact.Account.CurrencyIsoCode 
								FROM User WHERE Id =: UserInfo.getUserId()];		
		String category;
		if(!userInfo.isEmpty()){
			category = userInfo[0].Contact.Account.WC_Claimer_Category__c.contains('CA05') ? '' : 'WC_WorkShop';
		}		
		List<WC_Excel_Configuration__c> excelConfig = [SELECT id,WC_Section__c, WC_Column_Name__c, WC_Column_API__c,
		WC_Data_Type__c, WC_Range__c, WC_Type__c, WC_Color_Code__c, WC_Column_Width__c,WC_Sequence__c 
		FROM WC_Excel_Configuration__c where WC_Type__c =:category or WC_Type__c ='WC_Both'  order by WC_Sequence__c asc];		
		if(!excelConfig.isEmpty()){
			return excelConfig;
		}
		return null;
	}
}