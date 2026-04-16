/**
* @File Name : WC_ClaimUtility_AYS.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : January 21, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | January 21, 2025 |   | Initial Version
**/

public without sharing class WC_ClaimUtility_AYS {
	@AuraEnabled(cacheable=false)
    public static List<Account> fetchShipto(){
        List<Account> accs = [SELECT Id, Name, WC_SAP_Identification__c,WC_Partner_Function__c,RecordType.Name,WC_Customer__c,WC_Customer_Name__c,WC_Ship_To_Partner__c,
                       WC_Physical_Exchange_allowed__c,WC_Credit_Exchange_allowed__c,WC_Collection_Point_Allowed__c,WC_Voucher_Allowed__c,WC_Customer_Name__r.WC_SAP_Identification__c,
					   WC_Customer_Name__r.Name,WC_Customer_Name__r.WC_Home_Address__Street__s, WC_Customer_Name__r.WC_Home_Address__City__s, 
					   WC_Customer_Name__r.WC_Home_Address__CountryCode__s,WC_Customer_Name__r.WC_Home_Address__PostalCode__s,
                       WC_Refund_Allowed__c FROM Account WHERE RecordType.Name = 'Partner' AND WC_Partner_Function__c ='WE'];
        return accs;
    }
}