/*ClassName: B2C_Future_Utility
Description:This is a class to call methods in future to avoid CPU time limit exceptions.
Author: Anustup Biswal
@Last Modified: 29/01/2021

@ Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
1     27/01/2021    Anustup Biswal        Added future method futureupdate to avoid CPU timelimit exceptions
2       29/01/2021  Anustup Biswal        Added future method futuredynamicFieldsForRMA to extend the CPU time limit
3     25/02/2021  Prashant Chordia      Commented RMA_DynamicFields__c before recreation of field so it impact is nowhere(Will remove comments once completed) 
4 	  14/08/2024	   Vedha S  		  US3312762	PIL: Increase the length of the field: RMA_DynamicFields__c of Case object
*/
public class B2C_Future_Utility {

/**
  @Description : US1059823 : This method is used to update the contract program on cases as a future method to avoid CPU timeout exceptions.
  @Author : Anustup Biswal      
**/     
   @future
    public static void futureupdate(Set<id> newsrvcid,Map <id,id> newMapContractProgram)
    {
        List<Case> newcasetoupdate = new List<Case>();
        List<Case> newlstcases = [Select Id,Program__c,Service_Contract__c from case where Service_contract__c In: newsrvcid ];
        
      for(case casealias : newlstcases)
      {
        Id Program = newMapContractProgram.get(casealias.Service_Contract__c);
        if(Program != Null)
        {
          casealias.Program__c= program;
          newcasetoupdate.add(casealias);
        }
      }
        Database.update(newcasetoupdate,false);
    }

/**
  @Description : US1059823 : This method is used to update RMA information on cases as a future method to avoid CPU timeout exceptions.
  @Author : Anustup Biswal      
**/     
    @future
    public static void futuredynamicFieldsForRMA(String jsonstring, String jsonnewMapAccountMap)
    {
        Map<Id,List<Case>> accountCaseMap = (Map<Id,List<Case>>)json.deserialize(jsonstring, Map<Id,List<Case>>.class);
        Map<Id,Account> newMapAccountMap = (Map<Id,Account>)json.deserialize(jsonnewMapAccountMap, Map<Id,Account>.class);
        
        List<Case> casesToUpdate = new List<Case>();
        for(Id aId : accountCaseMap.keySet())
        {
            Account acc= newMapAccountMap.get(aId);
            
            for(Case c: accountCaseMap.get(aId))
            {                
               c.RMA_DynamicFields__c ='-';
                //check added to run the code only for Product record type as it is used for PH only - as confirmed by Dhruv Gupta //Bug-1200357
				casesToUpdate.add(B2C_FraudComsumerAlertService.updateDynamicField(acc,c, true)); //US3312762
                // casesToUpdate .add(c);                
            }
        }
        
        if(casesToUpdate.size() > 0){
            try {
                update casesToUpdate;
             }
            catch(Exception e) {                
                system.debug('exception'+e.getMessage());
            }
        }
        
    }

}