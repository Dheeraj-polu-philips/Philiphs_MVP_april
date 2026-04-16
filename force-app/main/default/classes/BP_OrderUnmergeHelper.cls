/**
* @Author  : Tania Bhattacharjee
* @Date : 12/08/2020
* @Project: Oral Health care
* @Description  : This class will reparent Orders for unmerge.
* @Test Class : BP_AccountUnmergeHelperTest
*
*
* */
public with sharing class BP_OrderUnmergeHelper implements Queueable{
    private Map<String, String> mapAccountIds = new Map<String,String>();
    //constructor
    public BP_OrderUnmergeHelper(Map<String, String> mapAccIds) {
        this.mapAccountIds = mapAccIds; 
        system.debug('---mapAccountIds---'+mapAccountIds);
    }    
    public void execute(QueueableContext context) {
        List<sObject> objUpdateList = new List<sObject>();
        Set<Id> lstOrderIds = new Set<Id>();
        Set<Id> lstOldAccIds = new Set<Id>();
        Map<Id,Id> mapAccTerr = new Map<Id,Id>();
        Set<String> setManualOpp = new Set<String>();
        List<Database.SaveResult> updateResults = new List<Database.SaveResult>();
        try{
            //Iterate over ObjectTerritory2Association list
            for(ObjectTerritory2Association objTerr : [SELECT Territory2Id,ObjectId FROM ObjectTerritory2Association 
                                                       WHERE Territory2.Territory2Type.DeveloperName = 'Territory' 
                                                       AND ObjectId IN:mapAccountIds.values()]){
                                                           mapAccTerr.put(objTerr.ObjectId, objTerr.Territory2Id);                                                              
                                                       }
            //Iterate over Order list
            for(Order objOrd:[Select Id,AccountId,BP_Merged_Account_Powercerv_Id__c from Order where 
                              BP_Merged_Account_Powercerv_Id__c!=Null AND BP_Merged_Account_Powercerv_Id__c IN:mapAccountIds.Keyset()]){
                                  if(mapAccountIds.containsKey(objOrd.BP_Merged_Account_Powercerv_Id__c) && mapAccountIds.get(objOrd.BP_Merged_Account_Powercerv_Id__c)!=Null){
                                      lstOldAccIds.add(objOrd.AccountId);
                                      objOrd.accountId = mapAccountIds.get(objOrd.BP_Merged_Account_Powercerv_Id__c);
                                      lstOrderIds.add(objOrd.Id);	                                      
                                      objUpdateList.add(objOrd);
                                  }
                              }
            //Iterate over Opportunity list
            for(Opportunity objOpp:[Select Id,accountId,BP_Auto_Opportunity__c,territory2Id,BP_Merged_Account_Powercerv_Id__c from Opportunity where
                                    BP_Auto_Opportunity__c=False AND BP_Merged_Account_Powercerv_Id__c!=Null AND BP_Merged_Account_Powercerv_Id__c IN:mapAccountIds.Keyset()]){
                                        if(mapAccountIds.containsKey(objOpp.BP_Merged_Account_Powercerv_Id__c) && 
                                           	mapAccountIds.get(objOpp.BP_Merged_Account_Powercerv_Id__c)!=Null){                                                
                                            if(mapAccTerr.containsKey(mapAccountIds.get(objOpp.BP_Merged_Account_Powercerv_Id__c)) && 
                                               mapAccTerr.get(mapAccountIds.get(objOpp.BP_Merged_Account_Powercerv_Id__c))!=Null){
                                                objOpp.territory2Id = mapAccTerr.get(mapAccountIds.get(objOpp.BP_Merged_Account_Powercerv_Id__c)); 
                                            }
                                            objOpp.accountId = mapAccountIds.get(objOpp.BP_Merged_Account_Powercerv_Id__c);
                                            system.debug('objOpp.accountId---'+objOpp.accountId);
                                            objUpdateList.add(objOpp);
                                            setManualOpp.add(objOpp.Id);
                                        }                                     
                                    }
            system.debug('objUpdateList---'+objUpdateList+'----lstOrderIds----'+lstOrderIds+'---lstOldAccIds----'+lstOldAccIds+'---setManualOpp---'+setManualOpp);
            
            if(objUpdateList!=Null && !objUpdateList.isEmpty()){
                updateResults = Database.UPDATE(objUpdateList, false);
            }
            if(updateResults!=Null && !updateResults.isEmpty()){
                BP_AccountTriggerHelper.constructSaveResultMap(updateResults,objUpdateList,'BP_OrderUnmergeHelper');      
            } 
            if(mapAccountIds!=Null && !mapAccountIds.isEmpty() && lstOrderIds!=Null && !lstOrderIds.isEmpty() && !Test.isRunningTest()){
                System.enqueueJob(new BP_OpportunityUnmergeHelper(lstOrderIds,lstOldAccIds,setManualOpp));
            }
        }
        catch(Exception e){
            string errMsg = 'Line No: '+e.getLineNumber()+' ' +e.getMessage();          
            BP_OrderitemTriggerHelper.captureErrorLog('BP_OrderUnmergeHelper',errMsg,'BP_OrderUnmergeHelper');  
        }        
    }
}