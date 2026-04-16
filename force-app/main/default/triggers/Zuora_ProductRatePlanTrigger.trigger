/**
@TriggerName:       Zuora_ProductRatePlanTrigger 
@Description :     US652107:This trigger is written to execute batch Zuora_ProductRatePlanHelperBatch .
@Author:           Prasad Suravkar

**/
trigger Zuora_ProductRatePlanTrigger on zqu__ProductRatePlan__c(After Insert, After Update) 
{
    Map < String, zqu__ProductRatePlan__c > zRatePlan = new Map < String, zqu__ProductRatePlan__c > ();
     Map < String, zqu__ProductRatePlan__c >zProductPlanMap = new Map < String, zqu__ProductRatePlan__c > ();
    If(Zuora_ProductRatePlanTrigger_Helper.canIRun()) 
    {
     If(Trigger.IsUpdate) 
      {
            For(zqu__ProductRatePlan__c prod: Trigger.New) 
            {
                If(prod.CarrierURL__c != NULL && Trigger.IsUpdate) 
                {
                    zProductPlanMap.put(prod.Name,prod); 
                    zRatePlan.put(prod.zqu__ZuoraId__c, prod);
                }
            }
       Database.executeBatch(new Zuora_ProductRatePlanHelperBatch(zRatePlan,zProductPlanMap),1);
       
       }
        If(Trigger.IsInsert) 
        {
            For(zqu__ProductRatePlan__c prod: Trigger.New) 
            {
                If(prod.CarrierURL__c != NULL && Trigger.IsInsert) 
                {
                     zProductPlanMap.put(prod.Name,prod); 
                    zRatePlan.put(prod.zqu__ZuoraId__c, prod);
                }
            }
        Database.executeBatch(new Zuora_ProductRatePlanHelperBatch(zRatePlan,zProductPlanMap),1);
        }
    }
}