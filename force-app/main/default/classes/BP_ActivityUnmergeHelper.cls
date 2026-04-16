/**
* @Author  : Tania Bhattacharjee
* @Date : 12/08/2020
* @Project: Oral Health care
* @Description  : This class will reparent Tasks, events and Standard Activities for unmerge.


* */

public without sharing class BP_ActivityUnmergeHelper implements Queueable{
    private Map<String, String> mapAccountIds = new Map<String,String>();
    set<id> oldAccIdSet = new set<id>();
    public BP_ActivityUnmergeHelper(Map<String,String> mapAccIds){
        this.mapAccountIds = mapAccIds;
        system.debug('---mapAccountIds in Queueable----'+mapAccountIds);
    } 
    
    public void execute(QueueableContext context) {     
        List<sObject> objUpdateList = new List<sObject>();
        List<Database.SaveResult> updateResults = new List<Database.SaveResult>();       
        try{
            for(Task objT:[Select Id, whatId, BP_Merged_Account_Powercerv_Id__c from Task where 
                           BP_Merged_Account_Powercerv_Id__c!= NULL AND BP_Merged_Account_Powercerv_Id__c IN:mapAccountIds.Keyset()]){
                               if(mapAccountIds.containsKey(objT.BP_Merged_Account_Powercerv_Id__c) && mapAccountIds.get(objT.BP_Merged_Account_Powercerv_Id__c)!=Null){
                                   objT.whatId = mapAccountIds.get(objT.BP_Merged_Account_Powercerv_Id__c);    
                                   objUpdateList.add(objT);  
                               }
                               
                           }
            
            for(Event objE:[Select Id, whatId, BP_Merged_Account_Powercerv_Id__c from Event where 
                            BP_Merged_Account_Powercerv_Id__c!= NULL AND BP_Merged_Account_Powercerv_Id__c IN:mapAccountIds.Keyset()]){
                                if(mapAccountIds.containsKey(objE.BP_Merged_Account_Powercerv_Id__c) && mapAccountIds.get(objE.BP_Merged_Account_Powercerv_Id__c)!=Null){
                                    objE.whatId = mapAccountIds.get(objE.BP_Merged_Account_Powercerv_Id__c);    
                                    objUpdateList.add(objE);    
                                }
                                
                            }
            for(BP_Activities__c objStd:[Select Id,BP_Account__c,BP_Merged_Account_Powercerv_Id__c from BP_Activities__c where
                                         BP_Merged_Account_Powercerv_Id__c!=Null AND BP_Merged_Account_Powercerv_Id__c IN:mapAccountIds.Keyset()]){
                                             if(mapAccountIds.containsKey(objStd.BP_Merged_Account_Powercerv_Id__c) && mapAccountIds.get(objStd.BP_Merged_Account_Powercerv_Id__c)!=Null){
                                                 oldAccIdSet.add(objStd.BP_Account__c);
                                                 objStd.BP_Account__c = mapAccountIds.get(objStd.BP_Merged_Account_Powercerv_Id__c);  
                                                 objUpdateList.add(objStd); 
                                             }
                                         }
            //
            if(objUpdateList!=Null && !objUpdateList.isEmpty()){
                updateResults = Database.UPDATE(objUpdateList, false);
            }
            //Defect 999945 -Ayan
            if(oldAccIdSet!=NULL && !oldAccIdSet.isEmpty()){
                BP_StdActivityTrigHelper.unmergePrimaryActivity(oldAccIdSet);
            }
            //
            if(updateResults!=Null && !updateResults.isEmpty()){
                BP_AccountTriggerHelper.constructSaveResultMap(updateResults,objUpdateList,'BP_ActivityUnmergeHelper');    
            }
            //
            if(mapAccountIds!=Null && !mapAccountIds.isEmpty() && !Test.isRunningTest()){
                System.enqueueJob(new BP_OrderUnmergeHelper(mapAccountIds));
            }            
        }
        catch(Exception e){
            string errMsg = 'Line No: '+e.getLineNumber()+' '+e.getMessage();
            BP_OrderitemTriggerHelper.captureErrorLog('BP_ActivityUnmergeHelper',errMsg,'BP_ActivityUnmergeHelper');
        }
    }
}