/**
@Classname :       Zuora_ProductRatePlanHelperBatch
@Description :     US652107:This class is written to update Carrier Url on Subscription Rate Plan Object from Product Rate Plan Object.
@Author:           Prasad Suravkar

**/
global class Zuora_ProductRatePlanHelperBatch implements Database.Batchable<sObject>
    {
    List <zqu__ProductRatePlan__c> prp = new List <zqu__ProductRatePlan__c> ();
    
    List<String> Str1 = new List<String>();
    
    Map<String,zqu__ProductRatePlan__c> zRatePlanMap = new Map<String,zqu__ProductRatePlan__c>();
    Map<String,zqu__ProductRatePlan__c> zProductPlanMap = new Map<String,zqu__ProductRatePlan__c>();
    global Zuora_ProductRatePlanHelperBatch(Map<String,zqu__ProductRatePlan__c> zplan,Map<String,zqu__ProductRatePlan__c> pmap)
       {
        zRatePlanMap =zplan;
        zProductPlanMap =pmap;
        
       }
    
    
    global Database.QueryLocator start(Database.BatchableContext BC) 
        {
             system.debug('zRatePlanMap= ' + zRatePlanMap);
             return DataBase.getQueryLocator([select id, Carrier_Url__c,Name,Zuora__OriginalProductRatePlanId__c from Zuora__SubscriptionRatePlan__c WHERE Name IN : zProductPlanMap.keySet() OR Zuora__OriginalProductRatePlanId__c IN : zRatePlanMap.keySet()]);
            
        }
    
    global void execute(Database.BatchableContext BC,List<Zuora__SubscriptionRatePlan__c> scopeRatePlan) 
    {
    system.debug('Query Results = ' + scopeRatePlan);
    List<Zuora__SubscriptionRatePlan__c> srplist = new List <Zuora__SubscriptionRatePlan__c> ();
       for(zqu__ProductRatePlan__c zq :zRatePlanMap.values())
       {
         for(zqu__ProductRatePlan__c zp :zProductPlanMap.values())
         {
           try
          { 
        for (Integer i=0;i<scopeRatePlan.size();i++)
        {
        system.debug('scopeRatePlan[i].Zuora__OriginalProductRatePlanId__c' +scopeRatePlan[i].Zuora__OriginalProductRatePlanId__c);
        system.debug('zq.zqu__ZuoraId__c' +zq.zqu__ZuoraId__c);
        system.debug('scopeRatePlan[i].Carrier_Url__c' +scopeRatePlan[i].Carrier_Url__c);
        system.debug('zq.CarrierURL__c' +zq.CarrierURL__c);
        If((scopeRatePlan[i].Name == zp.Name && scopeRatePlan[i].Carrier_Url__c !=  zp.CarrierURL__c) || (scopeRatePlan[i].Zuora__OriginalProductRatePlanId__c== zq.zqu__ZuoraId__c && scopeRatePlan[i].Carrier_Url__c !=  zq.CarrierURL__c))
                    {
                        scopeRatePlan[i].Carrier_Url__c =  zq.CarrierURL__c;
                        srplist.add(scopeRatePlan[i]);
                    }
        }
        
      }  
     
      Catch(AsyncException e)
      {
        system.debug('Exception In ZRatePlan Trigger Batch ------>' +e);
      }
      }
    }  
      if(srplist.size() >0)
        update srplist;
    }
     global void finish(Database.BatchableContext BC) {
       

  }
}