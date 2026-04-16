/*===================================================================================
* Trigger :         WC_Claim_TriggerHandler
* Author :          LTIMindtree
* Version :         1.0
* Description :     This class contains the actions related to WC_Claim__c.obj
* Created Date :    24-Mar-2025
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
/**
* @description This class used as Helper class for the WC_Claim__c Object and for all the trigger event having seperate method to handle the business logic
*/
public without sharing class WC_Claim_TriggerHandler {
    /**
    * @description Update shipment tracking URL on claim__c object
    * @param claimNew
    * @param oldMap
    */
    public static void afterUpdateHandler(List<WC_Claim__c> claimNew,Map<id,WC_Claim__c> oldMap){
        List<WC_Claim__c> claimsToBeUpdated=new List<WC_Claim__c>();
        for(WC_Claim__c wcClaim : claimNew){
            if(wcClaim.WC_FOC_Track_Info__c != null && oldMap.get(wcClaim.Id).WC_FOC_Track_Info__c == null){
                wc_Claim__c objClaim = new wc_Claim__c();
                objClaim.Id = wcClaim.id;
                for(WC_TrackingCarrierURLs_AYS__mdt trackCarUrl:WC_TrackingCarrierURLs_AYS__mdt.getAll().values()){
                    if(trackCarUrl.Carrier_Name__c.toLowerCase()==wcClaim.WC_FOC_Carrier_Name__c.toLowerCase()&&trackCarUrl.Carrier_Country__c==wcClaim.WC_Dealer_Shipto_Country__c){
                        String trackUrl=trackCarUrl.Url__c;
                        String updatedUrl;
                        if(trackUrl.containsIgnoreCase('{0}')){
                            updatedUrl = trackUrl.replace('{0}', wcClaim.WC_FOC_Track_Info__c);
                        }
                        if(trackUrl.containsIgnoreCase('{1}')){
                            updatedUrl = updatedUrl.replace('{1}', wcClaim.WC_Dealer_Shipto_Country__c); 
                        }
                        if(trackUrl.containsIgnoreCase('{2}')){
                            updatedUrl = updatedUrl.replace('{2}', wcClaim.WC_Dealer_Ship_To_Zip_Code__c);
                        }
                        objClaim.WC_FOC_Tracking_URL_New__c=updatedUrl;
                        claimsToBeUpdated.add(objClaim);
                    }
                }
            }
        }
        if(claimsToBeUpdated.size()>0){
            try{
                update claimsToBeUpdated;
            }catch(Exception ex){
                WC_ErrorLoggerClass.createErrorLog('WCMS','','WC_Claim_TriggerHandler',ex,'',null,'WC_Claim_TriggerHandler');
            }
        }
    }
    
    // added for 3717802 Starts
    /**
    * @description Update WC_FCR_Relevant__c on claim__c object
    * @param List<WC_Claim__c> claimNew,Map<id,WC_Claim__c> oldMap
    * @param void
    */
    public static void beforeUpdateHandler(List<WC_Claim__c> claimNew,Map<id,WC_Claim__c> oldMap){
        List<String> keywordChecklist = System.Label.ClaimType.split(',');
        for(WC_Claim__c wcClaim : claimNew){
            // Added this check, '(wcClaim.WC_ClaimType__c == 'C' && wcClaim.WC_Claimer_Class_Code__c == '700000')' for Story 3853331
            if((keywordChecklist.contains(wcClaim.WC_ClaimType__c) || (wcClaim.WC_ClaimType__c == 'C' && wcClaim.WC_Claimer_Class_Code__c == '700000'))  && wcClaim.WC_Claim_Type__c != 'CT10' 
               && wcClaim.WC_Claim_Type__c != 'CT90' && (wcClaim.WC_Status__c == 'Approved' || wcClaim.WC_Status__c == 'Accepted')
               && wcClaim.WC_Status__c != oldMap.get(wcClaim.Id).WC_Status__c){
                   wcClaim.WC_FCR_Relevant__c = true;
               }
        } 
    }
    // added for 3717802 Ends
}