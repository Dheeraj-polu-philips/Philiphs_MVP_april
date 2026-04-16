/******************************************************************************************************************************************
Name: BP_ProspectHandler
Copyright © Philips
==========================================================================================================================================
Purpose: Create prospect Account after verifying Prospect record.Delete prospect record after creating account 
==========================================================================================================================================
Test Class:  BP_ProspectHandlerTest 
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0         Hrishikesh Upadhye      14/Sep/2023      Create prospect Account after verifying Prospect record.Delete prospect record
                                                     after creating account 
1.1 		Naresh Chenikkayala		30/Nov/2023      as part of US 2824520 created new method to identify the duplicate records in 
                                                     bulk Prospects creation. so First record will save and for remaining records will through error. 
******************************************************************************************************************************************/

public without sharing class BP_ProspectHandler {
	/*----------------------------------------------------------------------------------------------------------------------------------------------
    Purpose : Create prospect Account after verifying Prospect record.Delete prospect record after creating account.
    Param : List of Prospect records
    Return : List of MyP4P_Config_Table__c
    Added By : Hrishikesh Upadhye
	User Story: US2785975
    ------------------------------------------------------------------------------------------------------------------------------------------------*/
    @InvocableMethod
    public static void createProspectAccount(List<BP_Prospect__c> prosList){
        Id businessRecTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business_Account').getRecordTypeId();
        List<Account> accList = new List<Account>();
        
        for(BP_Prospect__c prospect : prosList){
        	Account accRec = new Account();
            accRec.RecordTypeId = businessRecTypeId;
            accRec.Name = prospect.BP_CompanyName__c;
            accRec.BP_Market__c = prospect.BP_Market__c;
            accRec.BP_Sales_Group__c = prospect.BP_Market__c;
            accRec.BP_is_OHC_Account__c = True;
            accRec.Phone = prospect.BP_ContactNumber__c;
            accRec.WC_Email__c = prospect.BP_Email__c; //Removed ref of BP_OHC_Email__c and added WC_Email__c: US3356185
            accRec.BillingCountryCode = prospect.BP_Address__CountryCode__s;
            accRec.BillingPostalCode = prospect.BP_Address__PostalCode__s;
            accRec.BillingCity = prospect.BP_Address__City__s;
            accRec.BillingStateCode = prospect.BP_Address__StateCode__s;
            accRec.Billingstreet = prospect.BP_Address__Street__s;
            accRec.BP_Dental_Professional_Influencer__c = prospect.BP_Is_Dental_Professional_Influencer__c;//Priyanka Rajput:22-Mar-2024:Added for US 3021979
            accList.add(accRec);
        }
        
        try{
            if(accList.size()>0){
                insert accList;
            }
            
        }catch(exception e){
            system.debug('Error exception Prospect Account creation:'+e);
        }
    } 
    
   
}