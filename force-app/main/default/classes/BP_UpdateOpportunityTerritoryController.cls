/***************************************************************************************************************************
Name: BP_UpdateOpportunityTerritoryController
Copyright : Philips
Project: Oral Health care
============================================================================================================================
Purpose: This class will execute the Batch Class to update Opportunity territory
============================================================================================================================*/
public without sharing class BP_UpdateOpportunityTerritoryController {

    @AuraEnabled (cacheable=true)
    public static id syncTerritoryBatch (string market){
        Set<string> accntIds=new Set<string>();
        id batchJobID=Database.executeBatch(new BP_UpdateOpportunityTerritoryBatch(accntIds,false,market), 100); 
        return batchJobID;
    }
   
    @AuraEnabled (cacheable=true)
    public static List<string> getMarketValueSet(){
        string userMarketName = userMarket();
        List<string> mapOfValue = new List<string>();
        if(userMarketName==NULL){
            mapOfValue.add('ALL');
            Schema.DescribeFieldResult fieldResult =Account.BP_Market__c.getDescribe();
            List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
            
            for( Schema.PicklistEntry f : ple)
            {
                mapOfValue.add(f.getValue());
            } 
        }
        else{
            mapOfValue.add(userMarketName);
        }
        system.debug(':::::'+mapOfValue);
        return mapOfValue;
    }
    //This method will return User Market
    public static string userMarket(){
        user usermarket =[select BP_Market__c from user where id =: UserInfo.getUserId() limit 1];
        return usermarket.BP_Market__c;
    }
}