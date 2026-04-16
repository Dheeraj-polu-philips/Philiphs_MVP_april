/*===================================================================================
* Class :           WC_ClaimSummary
* Author :          Navdeep Pundeer
* Version :         1.0
* Description :     To get the count of claim status
* Created Date :    12 Feb 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________
  25 April 2025               LTIMindtree           Second version (MVP 1.0)
==================================================================================*/
public without sharing class WC_ClaimSummary {

 /*
 * @description : get the claim status count
 * @return Map<String, Integer>
 */
    @AuraEnabled(cacheable=true)
    public static Map<String, Integer> getClaimStatusCounts() {
        Id accountId = [SELECT AccountId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1].AccountId;

        Map<String, Integer> claimCounts = new Map<String, Integer>();

        Integer draftCount = [SELECT COUNT() FROM WC_Claim__c WHERE WC_Status__c = 'Draft' AND (Account__c = :accountId OR WC_Internal_Claimer_Acc__c =: accountId)];
        claimCounts.put('Draft', draftCount);  

        Integer refusedCount = [SELECT COUNT() FROM WC_Claim__c WHERE WC_Status__c = 'Refused' AND (Account__c = :accountId OR WC_Internal_Claimer_Acc__c =: accountId)];
        claimCounts.put('Refused', refusedCount);

        Integer inProcessCount = [SELECT COUNT() FROM WC_Claim__c WHERE WC_Status__c IN ('Submitted', 'Accepted', 'To be Reviewed', 'Approved', 'Valorised', 'Wait') AND
                                  (Account__c = :accountId OR WC_Internal_Claimer_Acc__c =: accountId)];
        claimCounts.put('In Process', inProcessCount);

        Integer closedCount = [SELECT COUNT() FROM WC_Claim__c WHERE WC_Status__c = 'Closed' AND (Account__c = :accountId OR WC_Internal_Claimer_Acc__c =: accountId)];
        claimCounts.put('Closed', closedCount);

        Integer rejectedCount = [SELECT COUNT() FROM WC_Claim__c WHERE WC_Status__c = 'Rejected' AND (Account__c = :accountId OR WC_Internal_Claimer_Acc__c =: accountId)];
        claimCounts.put('Rejected', rejectedCount);
        
        return claimCounts;
    }

  /*
 * @description : get the claim by status
 * @return List<WC_Claim__c>
 */ 
    @AuraEnabled(cacheable=true)
    public static List<WC_Claim__c> getClaimsByStatus(String status) {
        Id accountId = [SELECT AccountId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1].AccountId;

        List<WC_Claim__c> claims = [SELECT Id, Name, WC_Status__c FROM WC_Claim__c WHERE WC_Status__c = :status AND Account__c = :accountId];
        
        return claims;
    }
    
  /*
 * @description : get the list view IDs
 * @return Map<string,string>
 */ 
    @AuraEnabled(cacheable=true)
    public static Map<string,string> getListViewId(){
    Map<string,string> listViewMap = new Map<string,string>();
    List<ListView> newListView = [SELECT Id, name, DeveloperName, SobjectType from ListView where SobjectType = 'wc_claim__c' and
                                  DeveloperName IN ('Closed','Draft','Refused','InProcess','Rejected')];
        if(!newListView.isEmpty()){
            for(ListView view:newListView){
                 listViewMap.put(view.DeveloperName,view.Id);
            }
           
         }
        return listViewMap;
      }
    
 /*
 * @description : used for fetching the labels for translation
 * @return map<string,object>
 */ 
    @AuraEnabled(Cacheable=true)
    public static map<string,object> getFieldLabel(){
        map<string,object> fieldLabelMap= new Map<string,object>();
        try{
            map<String,object> mapSectionTranslation =  WC_CommunityUtility.getPicklistTranslations('WC_News__c','WC_Section_Names__c',
                                                        new List<String>{'Claim Summary','Claim Status','Counts','Draft','Refused',
                                                        'InProcess','Closed','CLN','CI','CBI','TC','Claimed Product','Status','Rejected'});
        	fieldLabelMap.putAll(mapSectionTranslation);
        }
        catch(Exception ex){
            System.debug('ex--'+ex.getMessage());
        }
        return fieldLabelMap;
    }
}