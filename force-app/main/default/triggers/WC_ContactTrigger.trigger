/*===================================================================================
* Trigger :         WC_ContactTrigger
* Author :          Tarun Prasad (LTIMindtree)
* Version :         1.0
* Description :     This trigger is related to Contact object. Invoke the 
*                   WC_UserAutoOnboardingController class to auto onboard the community user for WCMS.
* Created Date :    26-Mar-2024
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
trigger WC_ContactTrigger on Contact (After insert, After update){    
    List<Id> wcConIdList = new List<Id>();
    for(Contact con : Trigger.new){
        if(con.WC_WCMS_Contact__c == true){
            wcConIdList.add(con.Id);
        }
    }  
    if(Trigger.isAfter && Trigger.isInsert){
        if(!wcConIdList.isEmpty()){
            WC_UserAutoOnboardingController.createUser(wcConIdList);
        }        
    }
    if(Trigger.isAfter && Trigger.isUpdate){
        if(!wcConIdList.isEmpty()){
            WC_UserAutoOnboardingController.updateUserDetails(wcConIdList);
        }          
    }
}