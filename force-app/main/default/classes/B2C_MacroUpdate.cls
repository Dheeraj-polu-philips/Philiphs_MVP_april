/**
@Triggername :   B2C_MacroUpdate
@Description :   This class updates run count field on Macro
@Author:         Anjali Shukla
@Last Modified:  05/09/2018
**/
/*@ Modification Log =======================================
* @Modification Description ://US 2543078: : code optimization for B2c_TaskTrigger
* @Author      : Sayali
* @Last Modified :06/03/2023
@Last Modified:  Nandan S on 2023 Nov Release, US-2718628 Moved the code of the Method CountCampaignIdonCase(List<Task>) to the B2C_CheckWhiteMailActivityAddressService.taskTriggerHelper to fix too many SOQL queries. 
*/

public inherited sharing class B2C_MacroUpdate {
    
    public static void updateMacroCounter(List<Task> TaskList){
        try{
            List<Macro> mListUpdate = new List<Macro>();
            
            //List<Macro> mList = [Select id, Name, Run_Count__c from Macro limit 49999];
            
            Set<String> macroNameSet = new Set<String>();
            if(Tasklist != null){
                for (Task taskalias: Tasklist)  {
                    if(taskalias.Macro_Name__c!= ''){
                        macroNameSet.add(taskalias.Macro_Name__c);
                    }
                }
            }
            if(macroNameSet.size() >0){
                
                for(Macro m : [Select id, Run_Count__c from Macro where Name IN : macroNameSet]){
                    if(m.Run_Count__c == null)
                        m.Run_Count__c =0;
                    m.Run_Count__c ++;
                    mListUpdate.add(m);
                } 
                
                if(mListUpdate != Null){
                    update mListUpdate;
                }
                
            }
        }
        Catch(DmlException e){
            System.debug('An error occurs :- '+ e.getMessage());
        }
    }
    
}