/**
* @ClassName : B2C_TriggerStatusHelper
* @Description : CHG0037146 : This is generic apex class for adding the logic for dynamically execute/bypass trigger code, 19 July 2017
  @Author :       
* @Last Modified : 
* @Discussionpoints : No Info
*/

public with sharing class B2C_TriggerStatusHelper {
/**
@ Methodname    : IsTriggerEnabled
@ Params        : Instance name(String) of B2C Trigger Status Custom Setting
@ Description   :  
@ Author        : 
@ Last Modified : 19 July 2017
**/
    public static boolean IsTriggerEnabled(string instanceName){
        if(instanceName == null || instanceName == ''){
            return true;
        }
        if (B2C_Set_Trigger_Status__c.getInstance(instanceName) != null) { 
            if (B2C_Set_Trigger_Status__c.getInstance(instanceName).isTriggerActive__c == false){
                return false;
            }
        }
        return true;
    }    
}