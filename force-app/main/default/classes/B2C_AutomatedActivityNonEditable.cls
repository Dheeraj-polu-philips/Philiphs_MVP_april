/*===================================================================================
* Class :          	B2C_AutomatedActivityNonEditable 
* Author :          Anshuman Pratap Singh
* Version :         1.0
* Description :     US3060004 - XCARE Simplification : Case Activity - Activity Type to be Non-Edited
* Created Date :    24-April-2024
* Iteration :       1
* Test class:       B2C_AutomatedActivityNonEditable_Test
* Date Modified             Modified By             Description of the update

==================================================================================*/
public without sharing class B2C_AutomatedActivityNonEditable {    
    
    public static boolean isSameTransaction=false;
    
    public static void assignRecordType(List<Task>newTasks,Map<Id,Task>oldTaskMap , boolean isupdate){            
        Id troubleshootRecId = Schema.SObjectType.Task.getRecordTypeInfosByName().get('Troubleshoot Task').getRecordTypeId();            
        for(task tsk : newTasks ){                        
            if( tsk.RecordTypeId == null && tsk.type == 'Troubleshoot' ){
                tsk.RecordTypeId = troubleshootRecId;
            }
            if(isupdate && tsk.Type != oldTaskMap.get(tsk.Id).Type && tsk.type != 'Troubleshoot' ){
                tsk.RecordTypeId = null;
            }
        }
        
    }    
    public static void checkTaskUpdate(List<Task>newTasks,Map<Id,Task>oldTaskMap){        
        B2C_PTP_ByPassSetting__c bp =B2C_PTP_ByPassSetting__c.getInstance(UserInfo.getProfileId());
        B2C_PTP_ByPassSetting__c bc = B2C_PTP_ByPassSetting__c.getOrgDefaults();       
        if(bp.B2C_Task_Trigger_Bypass__c || bc.B2C_Task_Trigger_Bypass__c){            
            return;
        }  
        if(isSameTransaction){
            return;
        }
        isSameTransaction=true;
        if(trigger.isInsert){
            return;
        }
        
        // Retreive all task types from custom metadata
        List<B2C_Task_Types_Bypass_validation__mdt> typeList= B2C_Task_Types_Bypass_validation__mdt.getAll().values();
        List<String>taskTypeList = new List<String>();
        
        for(B2C_Task_Types_Bypass_validation__mdt typ: typeList){
            taskTypeList.add(typ.Label);
        }
        
         //Added Good Faith Attempt Week cond. to bypass Process Builder - B2C TW RequestDate Update
        for(Task newTask: newTasks){
            if(newTask.Automated_Activity__c && (((string)newTask.get('whatId')).startsWith('500')) && oldTaskMap.get(newTask.Id).Status=='Completed'&& (!taskTypeList.contains(newTask.Type) || (!taskTypeList.contains(oldTaskMap.get(newTask.Id).Type)))   
               && (String.isBlank(newTask.Subject) || (String.isNotBlank(newTask.Subject) && !newTask.Subject.contains('Good Faith Attempt Week')) )) {
                  newTask.adderror('Automated activity is non-editable');
               }
        }
        
    }
    
}