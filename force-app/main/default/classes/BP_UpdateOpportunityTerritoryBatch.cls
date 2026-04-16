/***************************************************************************************************************************
Name: BP_UpdateOpportunityTerritoryController
Copyright : Philips
Project: Oral Health care
============================================================================================================================
Purpose: This Batch class will run to update the Opportunity Territory
============================================================================================================================*/
global class BP_UpdateOpportunityTerritoryBatch implements Database.Batchable<sObject>,Database.Stateful {
    String query='';
    Set<Id> accIDSet {get; set;} 
    integer Summary=0;
    boolean isFinishCalled=true ;
    string market;
    global  BP_UpdateOpportunityTerritoryBatch(set<string> accId,boolean isCalled,string marketval){
        
        accIDSet= new Set<id>();
        market=marketval;
        for(string s: accId){
            accIDSet.add(s);
        }
        if(!isCalled){
            isFinishCalled = isCalled;
            if(market=='ALL'){
                query = 'select id,Territory2Id,AccountId  from Opportunity where Account.BP_is_OHC_Account__c =true ';
            }
            else if(market!=''&& market!='ALL')
            {
                query = 'select id,Territory2Id,AccountId  from Opportunity where Account.BP_is_OHC_Account__c =true and BP_Market__c =\'' + market + '\'';
            }
            system.debug('::::'+query);
        }
        else{
            
            query = 'select id,Territory2Id,AccountId  from Opportunity where Account.BP_is_OHC_Account__c =true and AccountId in: accIDSet ';
        }
        
    }
    global Database.QueryLocator start( Database.BatchableContext bc ) {
        return Database.getQueryLocator( query );
    }
    
    global void execute( Database.BatchableContext bc, List< opportunity > scope ) {
        Set<id> accountIDSet = new Set<id>();
        List<Opportunity> newList = new List<opportunity>();
        Map<id,id> accTerritoryMap = new Map<id,id>();
        for ( Opportunity a : scope )
        {
            accountIDSet.add(a.AccountId);            
        }
        if(accountIDSet!=NULL && !accountIDSet.isEmpty()){
            for(ObjectTerritory2Association o2a:  [select ObjectId, Territory2Id from ObjectTerritory2Association 
                                                   where (Territory2.Territory2Type.DeveloperName ='Territory'
                                                   OR Territory2.Territory2Type.DeveloperName='Undefined') and ObjectId in:accountIDSet]){
                accTerritoryMap.put(o2a.ObjectId,o2a.Territory2Id);
            }
        }
        for(Opportunity opp : scope){
            if(accTerritoryMap.containsKey(opp.AccountId) && accTerritoryMap.get(opp.AccountId)!=opp.Territory2Id){
                newList.add(new opportunity(id=opp.id,Territory2Id=accTerritoryMap.get(opp.AccountId))); 
                Summary+=1;
            }
        }
        if(newList!=NULL && !newList.isEmpty())
        {
            update newList;
        }
    }   
    
    global void finish( Database.BatchableContext bc ) {
        if(!isFinishCalled ){
            AsyncApexJob a = [Select Id, Status,ExtendedStatus,NumberOfErrors, JobItemsProcessed,TotalJobItems, CreatedBy.Email 
                              from AsyncApexJob where Id =:bc.getJobId()];
            string ccRes = system.label.BP_OppotunityBatchCC;
            string[] ccAddress = new string[]{};
          
            if(ccRes != ''){
                for(string ss: ccRes.split(',')){
                    ccAddress.add(ss.trim());
                }
            }
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {a.CreatedBy.Email};
            mail.setCcAddresses(ccAddress);
            mail.setToAddresses(toAddresses);
            mail.setSubject('Opportunity Territory Sync Process ' + a.Status);
            mail.setHtmlBody('Hello,  <br/><br/>  Opportunity territory Records processed '
                             + a.TotalJobItems +   'with '+ a.NumberOfErrors + ' failures. Total no of record processed :'
                             +Summary+'.  <br/><br/> Thanks,  <br/> OHC Team'  );
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
    }
    
}