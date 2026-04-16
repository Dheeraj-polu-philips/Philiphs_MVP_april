/******************************************************************************************************************************************
Name: BP_Quota_on_Create
Copyright © Philips
===========================================================================================================
Purpose: Class used as controller for BP_AccountQuotaOnCreate flow 
===========================================================================================================
Test Class:  BP_Quota_on_Create_Test 
 
************************************************************************************************************/
public without sharing class BP_Quota_on_Create {

    @InvocableMethod(label='Opportunity update' description='update quota on opportunities')
    public static void updateOpportunities ( List<BP_Quota__c> quotaList){
        BP_Quota__c quota = quotaList[0];       
        List<Opportunity> toUpdate = new List<Opportunity>();
        Date startDate,endDate;
        String deliminator = ' ';
        String period =  quota.Period__C;
        String year = period.substringBefore(deliminator);
        Integer quarter = Integer.valueof(period.substringAfter('Q'));
       
        switch on quarter {

            when 1  {startDate = Date.valueof( year + '-01-01');
                     endDate   = Date.valueof( year + '-03-31');}
            when 2  {startDate = Date.valueof(year + '-04-01');
                     endDate   =  Date.valueof(year + '-06-30');}
            when 3  {
                     startDate = Date.valueof(year + '-07-01');
                     endDate   =  Date.valueof(year + '-09-30'); } 
            when 4  {
                startDate = Date.valueof(year + '-10-01');
                endDate   =  Date.valueof(year + '-12-31'); } 
            when else { 
                System.debug('invalid period field');
                 }
                }   
     String parent = quota.BP_Account__c;
     List<Account> parentChildAccounts = [SELECT Id FROM Account where ParentID = :parent or Id = :parent];
      
     for(Opportunity opp : [Select Id,CloseDate,isClosed from Opportunity where AccountId in :parentChildAccounts AND isClosed = true  AND CloseDate >= :startDate AND CloseDate <= :endDate ])
   {
        // if(opp.isClosed == true && (opp.CloseDate >= startDate && opp.CloseDate <= endDate)) {
             opp.Account_Quota__c = quota.Id;
             toUpdate.add(opp);  
              if(toUpdate.size() == 150){
                updateOpp(json.serialize(toUpdate));
                toUpdate.clear();
               }  
     	// }
     }
     
     if(toUpdate.size() > 0){
            updateOpp(json.serialize(toUpdate));
            toUpdate.clear();
        }
    }
    
    @future
    public static void updateOpp(string inputString){
        list<Opportunity> oppList = (list<Opportunity>)JSON.deserialize(inputString, list<Opportunity>.class);
        update oppList;
    }
}