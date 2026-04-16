trigger Zuora_UpdateSubscriptionRatePlanCarrierUrl on Zuora__SubscriptionRatePlan__c(before insert, before update)
{
  //get a list of all the program block ID's contained in the records 
  //to be updated.
    List<String> Str1 = new List<String>();
    List<String> Str2 = new List<String>();
    List<String> Str3 = new List<String>();
    for (Zuora__SubscriptionRatePlan__c Ite:trigger.new){
        if(Ite.Name != null){
            Str1.add(Ite.Name);
        }
        if(Ite.Zuora__OriginalProductRatePlanId__c != null){
    		Str2.add(Ite.Zuora__OriginalProductRatePlanId__c);
        }
    //str3.add(Ite.Carrier_Url__c);
  }  
  //now get a list of all the records for program block that contain the 
  //above IDs
       //List<Zuora__SubscriptionRatePlan__c> Pros = new List<Zuora__SubscriptionRatePlan__c>([select id, Carrier_Url__c,Name,Zuora__OriginalProductRatePlanId__c from Zuora__SubscriptionRatePlan__c where Carrier_Url__c Not in:str3 AND (Name in:str1 OR Zuora__OriginalProductRatePlanId__c in:str2 )]);
       //List<zqu__ProductRatePlan__c > Prosrp = new List<zqu__ProductRatePlan__c >([select id, CarrierURL__c,Name,zqu__ZuoraId__c from zqu__ProductRatePlan__c where Name in:str1 OR zqu__ZuoraId__c in:str2 ]);
   
    // added by Naveen
    map<string,string> carMap = new map<string,string>();
    map<string,string> carMap2 = new map<string,string>();
    for(zqu__ProductRatePlan__c zPRP : [select id, CarrierURL__c,Name,zqu__ZuoraId__c from zqu__ProductRatePlan__c where Name in:str1 OR zqu__ZuoraId__c in:str2]){
        carMap.put(zPRP.Name,zPRP.CarrierURL__c); 
        if(zPRP.zqu__ZuoraId__c != null){
        	carMap2.put(zPRP.zqu__ZuoraId__c,zPRP.CarrierURL__c);
        }
    }
    //now loop again for all   program block records retrieved above.
       for (Zuora__SubscriptionRatePlan__c obj: trigger.new)
       {
           if(carMap.containsKey(obj.Name)){
               obj.Carrier_Url__c= carMap.get(obj.Name);
           }
           else if(carMap.containsKey(obj.Zuora__OriginalProductRatePlanId__c)){
               obj.Carrier_Url__c= carMap.get(obj.Zuora__OriginalProductRatePlanId__c);
           }
       }
  //update all the program block records
  //update Pros;
}