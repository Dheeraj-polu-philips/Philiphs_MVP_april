/*===================================================================================
* Class :           WC_ClaimSearchButtonController
* Author :          Saurabh Kasar
* Version :         1.0
* Description :     Controller for WC Community Claim Search button component.
* Created Date :    24 March 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________

==================================================================================*/
/**
* @description  Controller class for WC Community Claim Search button component.
*/


public without sharing class WC_ClaimSearchButtonController {
	/**
 	* @description  Method to get field labels for claim object
 	* @return map<string,string>
 	*/
	@AuraEnabled(Cacheable=true)
	public static Map<string,string> getFieldLabel(){
		map<string,string> fieldLabelMap= new Map<string,string>();
		try{
			String fields = 'Name,CreatedDate,WC_Reporting_organization__c,WC_Product_Model__c,WC_Production_number__c,WC_Claim_Id__c,WC_Batch_Identification__c,WC_Your_Reference__c,WC_ClaimType__c,WC_Status__c,WC_PO_Start_Date__c,WC_PO_End_Date__c';
			Map<String,Schema.SObjectField> mfields = Schema.WC_Claim__c.SObjectType.getDescribe().fields.getMap();
			for(string rec : fields.split(',')){
				fieldLabelMap.put(rec,mfields.get(rec).getDescribe().getLabel());
			}
		}
		catch(Exception ex){
			System.debug('ex--'+ex.getMessage());
			System.debug('ex-Cause-'+ex.getCause());
		}
		return fieldLabelMap;
	}
	/**
 	* @description  Generic method to get picklist labels for picklist fields
 	* @param objectName
	* @param fieldName 
	* @param picklistValues
 	* @return Map<string,string>
 	*/
	@AuraEnabled(Cacheable=true)
	public static Map<String,String> getPicklistLabel(String objectName, String fieldName, List<String> picklistValues) {
		Map<String,String> mapKeyVsLabel = new Map<String,String>();
		Schema.SObjectType sObjectType = Schema.getGlobalDescribe().get(objectName);
		Schema.DescribeSObjectResult sObjectDescribe = sObjectType.getDescribe();
		Schema.DescribeFieldResult fieldDescribe = sObjectDescribe.fields.getMap().get(fieldName).getDescribe();
		if (fieldDescribe.getType() == Schema.DisplayType.Picklist) {
			List<Schema.PicklistEntry> picklistEntries = fieldDescribe.getPicklistValues();
			for (Schema.PicklistEntry entry : picklistEntries) {
				if (picklistValues.contains(entry.getValue())) {
					mapKeyVsLabel.put(entry.getValue(),entry.getLabel());
				}
			}
			return mapKeyVsLabel;
		}
		return null;
	}
	/**
 	* @description  Method to get claims for community user
 	* @param inputFilterMap
 	* @return List<WC_Claim__c>
 	*/
	@AuraEnabled(cacheable=true)
	public static List<WC_Claim__c> getClaims(Map<String,String> inputFilterMap) {
		String strQueryFilterFields = '';
		string communityUserCheck='';
		Id accountId = [SELECT AccountId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1].AccountId;
		string createdDateAPI='CreatedDate';
		String strQueyFields = 'SELECT Id,CreatedDate,Name,WC_Reporting_organization__c,WC_Product_Model__c,WC_Product_Model__r.Name,WC_Production_number__c,WC_Claim_Id__c,WC_Batch_Identification__c,WC_Claim_Reference_ID__c,toLabel(WC_ClaimType__c),toLabel(WC_Status__c),WC_PO_Start_Date__c,WC_PO_End_Date__c FROM WC_Claim__c WHERE Name != Null AND ';
		if(accountId != null){
			strQueyFields += communityUserCheck= '(Account__c = :accountId OR WC_Internal_Claimer_Acc__c =: accountId) AND ';
		}
		for(String str : inputFilterMap.keyset()){
			if(String.isNotBlank(inputFilterMap.get(str))){
				if(str == 'startDate'){
					String gmtTime = inputFilterMap.get(str) + ' 00:00:00';
					Datetime dateToDateTime = Datetime.valueOfGmt(gmtTime);
					String formattedDateTime = dateToDateTime.formatGmt('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');
					strQueryFilterFields += createdDateAPI+'>='+formattedDateTime+' AND ';
				}else if (str == 'endDate'){
					String gmtTime = inputFilterMap.get(str) + ' 00:00:00';
					Datetime dateToDateTime = Datetime.valueOfGmt(gmtTime);
					String formattedDateTime = dateToDateTime.addDays(1).formatGmt('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');
					strQueryFilterFields += createdDateAPI+'<='+formattedDateTime+' AND ';
				}
				else{
					strQueryFilterFields += str+'=\''+inputFilterMap.get(str)+'\''+' AND ';    
				}
			}
		}
		strQueryFilterFields = strQueryFilterFields.removeEnd('AND ');
		strQueyFields = strQueyFields+strQueryFilterFields;
		strQueyFields += ' ORDER BY lastModifiedDate DESC';
		List<WC_Claim__c> lstObj = database.query(strQueyFields);
		return lstObj;
	}
	/**
 	* @description  Generic method to get picklist values for picklist fields
 	* @param objectName
	* @param fieldName
 	* @return Map<string,string>
 	*/
	@AuraEnabled(cacheable=true)
	public static Map<String,String> getPicklistValues(String objectName, String fieldName) {
		Map<String,String> picklistValues = new Map<String,String>();
		Schema.DescribeFieldResult fieldResult = Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap().get(fieldName).getDescribe();
		List<Schema.PicklistEntry> picklistEntries = fieldResult.getPicklistValues();
		for (Schema.PicklistEntry entry : picklistEntries) {
			if (entry.isActive()) {
				picklistValues.put(entry.getLabel(),entry.getValue());
			}
		}
		return picklistValues;
	}
	/**
 	* @description  Method to get Master products list
 	* @return List<SObject>
 	*/
	@AuraEnabled(cacheable=false)
	public static List<SObject> getClaimedProducts(String searchKey) {
        String query = '';
        String escapedSearchKey = String.escapeSingleQuotes(searchKey);
        if(String.isBlank(searchKey)){
            query = 'SELECT Id, Name FROM Master_Product__c WHERE WC_Claimable__c = True LIMIT 100';
        }else{
            query = 'SELECT Id, Name FROM Master_Product__c WHERE WC_Claimable__c = TRUE AND Name LIKE \'' + escapedSearchKey + '%\'';
        }
		return Database.query(query);
	}
}