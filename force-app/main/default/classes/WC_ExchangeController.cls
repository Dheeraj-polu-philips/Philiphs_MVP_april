/*===================================================================================
* Class :           WC_ExchangeController 
* Author :          LTI Mindtree
* Version :         1.0
* Description :     US3504858: To show Exchange Report to the External User
* Created Date :    03/19/2025
* Iteration :       1 
/* ************************************************************************************************************************* */
public without sharing class WC_ExchangeController {
    /**
 	* @description : This method is used for fetching all the claims which fall under the filter given from Exchnage Report Tab in community
	* @param inputFilterMap
 	*/
    @AuraEnabled(cacheable=true)
    public static List<WC_Claim__c> getClaims(Map<String,String> inputFilterMap) {
        String strQueryFilterFields = '';  
        String communityUserCheck='';
        String strOrderBy = ' Order By CreatedDate desc';
        String createdDateAPI='CreatedDate';
        Id accountId = [SELECT AccountID FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1].AccountId;
        String strQueyFields = 'Select Id,Name,WC_Reporting_organization__c,WC_PO_Number__c,WC_PO_Number__r.wc_Purchase_Organization__c,WC_FOC_Track_Info__c,WC_PO_Number__r.wc_Purchase_Organization__r.Name,WC_Claimant_Name__c,WC_Your_Reference__c,WC_Claim_Rejection_reason__c,CreatedDate,WC_Exchange_by_Product__c,WC_Exchange_by_Product__r.Name,WC_Claim_Id__c,Account__c,Account__r.WC_Claimer_Id__c,WC_Batch_Identification__c,WC_Credit_Order_Number__c,WC_Credit_Billing_Number__c,WC_FOC_Tracking_URL_New__c,WC_OrderCreateDate_FOC__c,WC_OrderCreateDate_CO__c,WC_FOC_Order_Number__c,WC_FOC_Document_Number__c,WC_FOC_Requested_Delivery_Date__c,WC_FOC_Actual_Delivery_Date__c,WC_Credit_Order_Date__c,WC_Dealer_Ship_To_Identification__c,WC_Dealer_Ship_To_Identification__r.WC_SAP_Identification__c,WC_Dealer_Sold_To_Identification__c,WC_Dealer_Sold_To_Identification__r.WC_SAP_Identification__c,WC_Product_Model__c,WC_Product_Model__r.Name,WC_Production_number__c,WC_Rejected__c From WC_Claim__c Where ';
        if(accountId != null){
            strQueyFields += communityUserCheck= ' (Account__c = :accountId OR WC_Internal_Claimer_Acc__c =: accountId) AND ';
		}
        for(String str : inputFilterMap.keyset()){
            if(String.isNotBlank(inputFilterMap.get(str))){
                if(str == 'POSTARTD'){
                    String gmtTime = inputFilterMap.get(str) + ' 00:00:00';
                    Datetime dateToDateTime = Datetime.valueOfGmt(gmtTime);
                    String formattedDateTime = dateToDateTime.formatGmt('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');
                    strQueryFilterFields += createdDateAPI+'>='+formattedDateTime+' AND ';
                }else if (str == 'POENDD'){
                    String gmtTime = inputFilterMap.get(str) + ' 00:00:00';
                    Datetime dateToDateTime = Datetime.valueOfGmt(gmtTime);
                    String formattedDateTime = dateToDateTime.addDays(1).formatGmt('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');
                    strQueryFilterFields += createdDateAPI+'<='+formattedDateTime+' AND ';
                }
                else if (inputFilterMap.get(str) == 'Not Rejected'){
                    strQueryFilterFields += str+' !=\''+'Rejected'+'\''+' AND ';
                }else if (inputFilterMap.get(str) == 'Rejected'){
                    strQueryFilterFields += str+' =\''+'Rejected'+'\''+' AND ';
                }else{
                    strQueryFilterFields += str+'=\''+inputFilterMap.get(str)+'\''+' AND ';    
                } 
            }
            
        }
        strQueryFilterFields = strQueryFilterFields.removeEnd('AND ');
        strQueyFields = strQueyFields+strQueryFilterFields+strOrderBy;
        List<WC_Claim__c> lstObj = database.query(strQueyFields);
        return lstObj;
        
    }
    /**
 	* @description : This method is used to get all the field label translation from given API names which will be used for different User locale
	* @return Map<String,Object>
 	*/
    @AuraEnabled(Cacheable=true)
    public static map<String,Object> getFieldLabel(){
        Map<String,Object> fieldLabelMap= new Map<String,Object>();
        try{
            String fields = 'Name,WC_ClaimType__c,WC_Dealer_Sold_To_Identification__c,WC_Product_Model__c,WC_Reporting_organization__c,CreatedDate,WC_Batch_Identification__c,WC_Exchange_by_Product__c,WC_Claim_Id__c,WC_Your_Reference__c,WC_PO_Start_Date__c,WC_PO_End_Date__c,WC_Credit_Order_Number__c,WC_Credit_Billing_Number__c,WC_Rejected__c,WC_OrderCreateDate_FOC__c,WC_OrderCreateDate_CO__c,WC_FOC_Order_Number__c,WC_FOC_Document_Number__c,WC_Dealer_Ship_To_Identification__c,WC_FOC_Requested_Delivery_Date__c,WC_FOC_Actual_Delivery_Date__c,WC_FOC_Tracking_URL_New__c,WC_Credit_Order_Date__c,WC_Claimant_Name__c,WC_Production_number__c,WC_Claim_Rejection_reason__c';
            String fieldsAccount = 'WC_SAP_Identification__c,wc_Purchase_Organization__c,WC_Claimer_Id__c';
            fieldLabelMap = WC_CommunityUtility.getLabelUtility('WC_Claim__c',fields);
            Map<String,Object> mapAccountLabel = WC_CommunityUtility.getLabelUtility('Account',fieldsAccount);
            Map<String,Object> mapButtonTranslation = WC_CommunityUtility.getPicklistTranslations('WC_News__c','WC_Buttons__c',new List<String>{'Search','Export'});
            Map<String,Object> mapSectionTranslation =  WC_CommunityUtility.getPicklistTranslations('WC_News__c','WC_Section_Names__c',new List<String>{'ER','SR','SF'});
            Map<String,Object> mapTypeOfClaimTranslation = WC_CommunityUtility.getPicklistTranslations('WC_Claim__c','WC_ClaimType__c',new List<String>{'E','1'});
            Map<String,Object> mapTypeOfReject = WC_CommunityUtility.getPicklistTranslations('WC_Claim__c','WC_Rejected__c',new List<String>{'Yes','No'});
            fieldLabelMap.putAll(mapAccountLabel);
            fieldLabelMap.putAll(mapButtonTranslation);
        	fieldLabelMap.putAll(mapSectionTranslation);
            fieldLabelMap.putAll(mapTypeOfClaimTranslation);
            fieldLabelMap.putAll(mapTypeOfReject);
            
            User userCountry = [SELECT Id, AccountId, Account.WC_Reporting_Organization__c,Country, tolabel(LanguageLocaleKey) FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        	fieldLabelMap.put('UserReportingOrganization',userCountry.Account.WC_Reporting_Organization__c);
            fieldLabelMap.put('UserCountry',userCountry.Country);
            fieldLabelMap.put('UserLanguage',userCountry.LanguageLocaleKey);
        }
        catch(Exception ex){
            system.debug(ex.getMessage());
        }
        return fieldLabelMap;
    }
}