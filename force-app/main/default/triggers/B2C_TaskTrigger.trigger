/**
@Triggername :   B2C_TaskTrigger
@Description :   This trigger captures events on Tasks and invokes service classes based on conditions.
@Author:         Vishal Kashyap
@Last Modified:  06/18/2014 
@last Modified:  06/21/2021 by Saheli Pal (US1183592)
@last Modified:  17-June-2021 by Srijan Saurya (US1409956 - Conversion and insert/update of fields coming form Genesys in interation details on Task)
@last Modified:  Nandan S on 2023 Nov Release (US2718628: PIL : Technical Debt - Fix too many SOQL queries Made)
@last Modified: Anshuman on 2024 May release ( US3060004 - XCARE Simplification : Case Activity - Activity Type to be Non-Edited)
**/

trigger B2C_TaskTrigger on Task (after update, after insert, before insert, before update) {
    //Bypass B2C_CAPA_AbandonedChats_Batch Class  
    If ((Trigger.isBefore || Trigger.isAfter) && B2C_CAPA_AbandonedChats_Batch.BypassAbandonedChatEmail ){
        return;
    }
    if(Trigger.IsInsert && Trigger.IsAfter) {
        B2C_CheckWhiteMailActivityAddressService.taskTriggerHelper(Trigger.New, true, false);
        B2C_MacroUpdate.updateMacroCounter(Trigger.New);
    }
    if(Trigger.IsUpdate && Trigger.IsAfter) {
        B2C_CheckWhiteMailActivityAddressService.taskTriggerHelper(Trigger.New, false, true);
        B2C_UpdateAccountOptInService.setPermissionGrantedonAccount(Trigger.oldMap,Trigger.new);
        //Added by Srijan Saurya for US1409956 on  17-June-2021
        B2C_ActivityInteractionDetails.updateInterationDetail(Trigger.new);
    }        
    // Code block added for checking Automated Activity true for chat transcript generated email send event
    // For Entitlement Process Task Update Modified by Namrata Bhatt for US258633
    if(Trigger.isBefore && Trigger.isInsert){
        //Added by Srijan Saurya for US1409956 on  17-June-2021
        B2C_ActivityInteractionDetails.insertInterationDetail(Trigger.new);
        B2C_CheckWhiteMailActivityAddressService.activityHelperMethod(Trigger.new);
    }
    //added by Anshuman on 24/4/2024
    if(Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)){
        B2C_AutomatedActivityNonEditable.checkTaskUpdate(Trigger.new,Trigger.oldMap);
    }
    //added by Saheli Pal on 21/06/2021 (US1183592)    
    if(Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)){        
        B2C_AutomatedActivityNonEditable.assignRecordType(Trigger.new,Trigger.oldMap , Trigger.isUpdate);
        B2C_TW_GFEHandler.requestDateCheck(Trigger.new);
    }
    
}