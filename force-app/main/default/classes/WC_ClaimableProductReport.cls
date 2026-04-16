/*===================================================================================
* Class :           WC_ClaimableProductReport
* Author :          Navdeep Pundeer
* Version :         1.0
* Description :     To get the claimable product report
* Created Date :    11 Feb 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________
  25 April 2025               LTIMindtree           Second version (MVP 1.0)
==================================================================================*/
public without sharing class WC_ClaimableProductReport {

 /*
 * @description : get the user's country value
 * @return List<String>
 */
    @AuraEnabled(cacheable=true)
	Public static List<String> getClaimableProductCountry() {
    List<String> countryStr = new List<String>(); 
    Set<String> countrySet = new Set<String>(); 

    List<User> userCountry = [SELECT Id, AccountId, Account.WC_Country__c FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
    List<WC_Claimer_Configuration__c> claimerConfig = [SELECT Id, WC_Account_Claimer__c, WC_Country__c FROM WC_Claimer_Configuration__c WHERE WC_Account_Claimer__c = :userCountry[0].AccountId];

    if (userCountry.size() > 0 && !String.isBlank(userCountry[0].Account.WC_Country__c)) {
        countrySet.add(userCountry[0].Account.WC_Country__c);
    }

    for (WC_Claimer_Configuration__c rec : claimerConfig) {
        if (rec.WC_Country__c != null) {
            countrySet.add(rec.WC_Country__c);
        }
    }
        countryStr.addAll(countrySet);
    	return countryStr;   
   }
 
 /*
 * @description : used for downloading the report
 * @return List<sObject>
 */
      @AuraEnabled(cacheable=true) 
    public static List<sObject> getDataToExport(String query){
        List<sObject> resultList = database.query(query);  
        return resultList;
    }
    
 /*
 * @description : getting the country value from metadata
 * @return Map<String,String>
 */
	@AuraEnabled(cacheable=true)
    Public static Map<String,String> getCountryName() {
      Map<String,String> countryMap = new Map<String,String>();
      List<WC_Country_Config__mdt> countryList =[Select Id,WC_Country_ISO_Code__c,Label from WC_Country_Config__mdt];
        for(WC_Country_Config__mdt rec :countryList ){
            countryMap.put(rec.WC_Country_ISO_Code__c,rec.Label);
        }
		return countryMap;
    }

 /*
 * @description : used for fetching the labels for translation
 * @return map<string,object>
 */ 
    
    @AuraEnabled(Cacheable=true)
    public static map<string,object> getFieldLabel(){
        map<string,object> fieldLabelMap= new Map<string,object>();
        try{
            map<String,object> mapButtonTranslation = WC_CommunityUtility.getPicklistTranslations('WC_News__c','WC_Buttons__c',new List<String>{'Search','Previous','Next','Export'});
            map<String,object> mapSectionTranslation =  WC_CommunityUtility.getPicklistTranslations('WC_News__c','WC_Section_Names__c',
                                                        new List<String>{'CPR','SCT','PWLD','PWDD','PM','DS','MN','EANCode','PG','SP','APA'});
            fieldLabelMap.putAll(mapButtonTranslation);
        	fieldLabelMap.putAll(mapSectionTranslation);
        }
        catch(Exception ex){
            System.debug('ex--'+ex.getMessage());
        }
        return fieldLabelMap;
    }
}