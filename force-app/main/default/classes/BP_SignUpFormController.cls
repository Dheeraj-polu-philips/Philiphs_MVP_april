/*****************************************************************************************************************************
  @Author  : Hrishikesh Upadhye
* @Date : 03-Sep-2025
* @Project: Oral Health care
* @Description  : This class used to check account exists in SFDC for OHC before doing SignUp from Customer Sure. 
* @Test Class : BP_SignUpFormControllerTest
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0		    Hrishikesh Upadhye		03-Sep-2025		 Initial
1.1			Hrishikesh Upadhye		23-Jan-2025		 US4132287 Defect fix to add market check
*****************************************************************************************************************************/

global with sharing class BP_SignUpFormController{
    Static String NAM_MARKET = 'NAM';
    
    @AuraEnabled
    global static List<Account> checkAccountExists(String customerId) {
        List<Account> accList = new List<Account>();
        accList = [Select Id,Name,BP_PowerCerv_Account_Id__c,Old_BP_PowerCerv_Account_Id__c,
                    BP_is_OHC_Account__c,BillingCountryCode,BP_Market__c 
                   from Account 
                   where BP_is_OHC_Account__c = true and BillingCountryCode !=null and
                   (BP_PowerCerv_Account_Id__c =:customerId or 
                   Old_BP_PowerCerv_Account_Id__c =:customerId) and BP_Market__c=: NAM_MARKET];
        
        if(accList.size() > 0){
            return accList;
        }else{
            return null;
        }
    }

    
}