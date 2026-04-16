/**
@Classname :       B2C_CheckWhiteMailActivityAddress
@Description :     Merge the Helper functionality related to Task
@Author:           Anurag Singh
@Last Modified:    07/17/2020
@Last Modified: Nandan S on 2023 Nov Release, US-2718628: PIL : Technical Debt - Fix too many SOQL queries.
@Last Modified: Vedha S US 3176078: PIL : Prod Errors- Investigate and Fix

**/
public without sharing class B2C_CheckWhiteMailActivityAddressService {
    
    //Added Below line as suggested in US 2250115
    public static  Map<String,Schema.SobjectType> describe = Schema.getGlobalDescribe();
    
    //US 2543078: START: code optimization
    Public static String cseDescribe = describe.get('Case').getDescribe().getKeyPrefix();
    //US 2543078: END code optimization
    
    Public static String emailOutbound = 'Email Outbound';
    
    /**
@Description: US-2718628 taskTriggerHelper method used to handle the B2C_TaskTrigger logic on Task object for after insert/update .
@Param :      List of new Trigger, Map of Old Trigger, Boolean, Boolean.
@Return:      Void.
**/
    public static void taskTriggerHelper(List<Task> newTriggerList, Boolean isAfterInsert, Boolean isAfterUpdate) {
        
        Set<ID> caseIdSet = new Set<ID>();
        List<Task> listRelatedTask = new List<Task>();
        List<Task> outbndListRelTask = new List<Task>();
        Map<ID,Case> caseMapQuery = new Map<ID, Case>();
        Map<ID,List<Task>> caseIDToRelTaskMap = new Map<ID,List<Task>>();
        Map<Id,Set<String>> caseCampaignIdCountMap = new Map<Id,Set<String>>();
        Map<ID,Case> caseMapToUpdate = new Map<ID,Case>();
        
        /* -----------------------START---------------------------*/
        
        for(Task taskLoopVar : newTriggerList) {
            if(taskLoopVar.WhatID !=NULL && String.valueOf(taskLoopVar.WhatID).substring(0,3) == cseDescribe){
                caseIdSet.add(taskLoopVar.WhatID);
            }
        }
        
        if(!caseIdSet.isEmpty()){
            caseMapQuery.putAll([SELECT Id,Origin,Status,B2C_Messaging_User__c,Last_Inbound_Activity_Date__c,Last_Activity_Type__c,Account_Billing_Country__c,IsBillingAddressAccount__c,IsHomeAddressAccount__c,IsMailingAddressAccount__c,
                                 IsShippingAddressAccount__c,Customer_Contact_Attempts__c,First_Outbound_Activity_Status__c,AccountId,Account.Permission_Granted__c FROM Case where ID IN : caseIdSet]); 
            listRelatedTask = [Select Id,WhatID,CreatedDate,LastModifiedDate,Type,SoundBiteCampaignId__c from Task where WhatID IN : caseIdSet order by CreatedDate asc limit 500];
        }
        
        //updateServiceLevel Method Logic start
        if(isAfterInsert){
            for(Task taskVar : listRelatedTask){
                if(taskVar.Type != NULL && taskVar.Type.contains(Label.B2C_Outbound))
                    outbndListRelTask.add(taskVar);
            }
            caseIDToRelTaskMap = serviceLevelMethodLogic(outbndListRelTask);
        }
        //updateServiceLevel Method Logic end
        
        //CountCampaignIdonCase Method Logic
        caseCampaignIdCountMap = countCampaignIdOnCaseLogic(listRelatedTask);
        
        if(!caseMapQuery.isEmpty())
        {            
            for(Task taskLoopVar : newTriggerList) {
                Boolean updateCase = false;
                Case taskCase = new Case();
                taskCase = caseMapToUpdate.containsKey(taskLoopVar.WhatID) ? caseMapToUpdate.get(taskLoopVar.WhatID) : caseMapQuery.get(taskLoopVar.WhatID);
                Boolean isTaskToCase = (taskLoopVar.WhatID != null && (String.valueOf(taskLoopVar.WhatID).substring(0,3) == cseDescribe));
                
                //sendTaskInsertToCase Logic and sendTaskUpdateToCase Logic
                Boolean inbndVal = (isTaskToCase && taskLoopVar.Type != NULL && taskLoopVar.Type.Contains('Inbound') && newTriggerList.size() == 1);
                Boolean outbndVal = (isTaskToCase && taskLoopVar.Type != NULL && !taskLoopVar.Type.Contains('Inbound') && newTriggerList.size() == 1);
                //3176078 
                if(taskCase.Status == 'New' && taskCase.B2C_Messaging_User__c != Null && taskCase.origin == 'WhatsApp'){
                	System.debug('Status of this case cannot be New. Please select a different value');
                }
                else{
                    if(isAfterInsert && inbndVal) {
                        updateCase = true;
                        taskCase.Last_Inbound_Activity_Date__c = System.Now();
                        taskCase.Last_Activity_Type__c = taskLoopVar.Type;
                    }else if((isAfterInsert && outbndVal) || (isAfterUpdate && (outbndVal || (taskLoopVar.Status != NULL && !taskLoopVar.Status.Contains('Started') && inbndVal))) ) {
                        updateCase = true;
                        taskCase.Last_Outbound_Activity_Date__c = System.Now();
                        taskCase.Last_Activity_Type__c = taskLoopVar.Type;
                    }
                    
                    //checkWhiteMailActivityAddress Method Logic
                    if (taskLoopVar.Type == Label.B2C_White_Mail_Task_Type && taskLoopVar.WhatID !=null && String.valueOf(taskLoopVar.WhatID).substring(0,4) == Label.B2C_Case_ID_Prefix && taskCase.IsBillingAddressAccount__c == False && taskCase.IsHomeAddressAccount__c == False && taskCase.IsMailingAddressAccount__c == False && taskCase.IsShippingAddressAccount__c == False) {
                        taskLoopVar.addError(Label.B2C_White_Mail_Validation_Message);
                    }
                    
                    //updateServiceLevel Method Logic continued
                    if(isAfterInsert && isTaskToCase && taskLoopVar.Type !=null && taskLoopVar.Type.contains(Label.B2C_Outbound) && caseMapQuery.get(taskLoopVar.WhatID).Origin != NULL && (caseMapQuery.get(taskLoopVar.WhatID).Origin == Label.B2C_Case_Origin_Email || caseMapQuery.get(taskLoopVar.WhatID).Origin == Label.B2C_Case_Origin_Web) 
                       && caseIDToRelTaskMap != NULL && caseIDToRelTaskMap.get(taskLoopVar.WhatID) != null && caseIDToRelTaskMap.get(taskLoopVar.WhatID).size() > 1 && (caseIDToRelTaskMap.get(taskLoopVar.WhatID)[1].ID == taskLoopVar.Id)) 
                    {
                        Double timeDifference = 0;
                        timeDifference = (caseIDToRelTaskMap.get(taskLoopVar.WhatID)[1].createddate.getTime() - caseIDToRelTaskMap.get(taskLoopVar.WhatID)[0].createddate.getTime())/3600000;
                        //serviceLevel = (timeDifference < 8)?Label.B2C_8_hours:(timeDifference < 24?Label.B2C_24_hours:Label.B2C_SL_crossed);
                        /*Added by - Sujit : US268673 new email service level for 4hrs and 48 hrs */
                        String serviceLevel = (timeDifference < 4)?Label.B2C_4_hours :(timeDifference < 8)?Label.B2C_8_hours : (timeDifference < 24)?Label.B2C_24_hours:(timeDifference < 48?Label.B2C_48_hours :Label.B2C_SL_crossed);
                            updateCase = true;
                        taskCase.Service_Level_Indicator__c = serviceLevel;
                        timeDifference = 0;
                    }
                    
                    //CountCampaignIdonCase Method Logic continued
                    if(isTaskToCase && !caseCampaignIdCountMap.isEmpty()){
                        Set<String> campaignSet = caseCampaignIdCountMap.get(taskLoopVar.WhatID);
                        if(campaignSet != Null){
                            updateCase = true;
                            taskCase.Customer_Contact_Attempts__c = campaignSet.size();
                        }
                    }
                    
                    //updateFirstOutboundActivityStatus Method Logic
                    if(isAfterInsert && isTaskToCase && taskLoopVar.Type !=null && (taskLoopVar.Type == 'Call Outbound'|| taskLoopVar.Type == emailOutbound || taskLoopVar.Type == 'Social Outbound' || taskLoopVar.Type == 'White Mail Outbound')
                       && String.valueOf(userInfo.getProfileId()) != B2C_UserDAO.getintegrationagentprofileid() && UserInfo.getUserId() != B2C_UserDAO.getCurrentUserId() && taskCase.First_Outbound_Activity_Status__c == NULL ) {
                           updateCase = true;
                           taskCase.First_Outbound_Activity_Status__c = system.now();
                       } 
                    
                    if(updateCase)
                        caseMapToUpdate.put(taskCase.Id,taskCase);
                }		
            }  
        }
        
        //Update Case
        If(!caseMapToUpdate.isEmpty()){
            try {
                update caseMapToUpdate.values();
            }catch (Exception ex) {
                Error_Log__c errLogRec = new Error_Log__c(Source__c = 'B2C_CheckWhiteMailActivityAddressService', Message_Body__c = 'B2C_TaskTrigger.taskTriggerHelper', Error_Status__c = 'New', Error_Description__c = ex.getMessage()+' '+ex.getStackTraceString());
                insert errLogRec;
            }
        }
        
        /* -----------------------END---------------------------*/
    }
    
    public static Map<ID,List<Task>> serviceLevelMethodLogic(List<Task> outbndListRelTask){
        Map<ID,List<Task>> mapCaseIDToRelTask = new Map<ID,List<Task>>();
        List<Task> listTaskVar = new List<Task>();
        Integer loopCount;
        //updateServiceLevel Method Logic.
        //Added below if condition for US :2543078 (Only null check)
        for(loopCount = 0; loopCount < outbndListRelTask.size(); loopCount++) {
            if(mapCaseIDToRelTask.get(outbndListRelTask[loopCount].WhatID) == null) {
                listTaskVar.add(outbndListRelTask[loopCount]);
                mapCaseIDToRelTask.put(outbndListRelTask[loopCount].WhatID,listTaskVar);
            } else if(mapCaseIDToRelTask.get(outbndListRelTask[0].WhatID) != null) {
                listTaskVar = mapCaseIDToRelTask.get(outbndListRelTask[loopCount].WhatID);
                listTaskVar.add(outbndListRelTask[loopCount]);
                mapCaseIDToRelTask.put(outbndListRelTask[loopCount].WhatID,listTaskVar);
            }
        }
        return mapCaseIDToRelTask;
    }
    
    public static Map<Id,Set<String>> countCampaignIdOnCaseLogic(List<Task> listRelatedTask){
        Map<Id,Set<String>> mapofCaseandCampaignIdCount = new Map<Id,Set<String>>();
        //CountCampaignIdonCase Method Logic
        //checked size under if condition and commented the queries and insert with for loops under US :2543078 : code optimization
        //List<Task> ListofTask = [Select Id,SoundBiteCampaignId__c,WhatId from Task where WHatid In: CaseId limit 500];
        for(Task Taskalias1: listRelatedTask){
            if(taskalias1.SoundBiteCampaignId__c != Null && taskalias1.SoundBiteCampaignId__c!=''){
                Set<String> campaignId = new Set<String>();
                if(mapofCaseandCampaignIdCount.containskey(Taskalias1.WhatId)){                                     
                    campaignId = mapofCaseandCampaignIdCount.get(Taskalias1.WhatId);
                    mapofCaseandCampaignIdCount.remove(Taskalias1.WhatId);
                    campaignId.add(taskalias1.SoundBiteCampaignId__c);
                    mapofCaseandCampaignIdCount.put(Taskalias1.WhatId,campaignId);
                }
                else{
                    campaignId.add(taskalias1.SoundBiteCampaignId__c);
                    mapofCaseandCampaignIdCount.put(Taskalias1.WhatId,campaignId);
                }    
            }
        }
        return mapofCaseandCampaignIdCount;
    }
    
    /*
* Description:B2C_TaskTrigger Logic added in helper method
* Parameter: List<Task> coming from Task trigger
* Return: void
*/
    public static void activityHelperMethod(List<Task> tskListParam){
        //B2C_TaskTrigger Logic added in helper method
        for (task tsk : tskListParam) 
        {
            if (tsk.Subject == '2 Days Waiting Reminder Email Outbound' || tsk.Subject == '4 Days Waiting Reminder Email Outbound'||tsk.Subject == 'Automated Case Closure Email') {
                tsk.Automated_Activity__c = true;
                tsk.Type = emailOutbound;
            }
            // Added B2C_MacroUpdate.check_TaskAutomatedActivityTrue(Trigger.New) Logic from B2C_TaskTrigger to Here;
            if(tsk.Type == emailOutbound && tsk.Status=='Completed' && tsk.Priority=='Low' && String.isNotBlank(tsk.Description) && String.isNotBlank(tsk.Subject) && tsk.Description.contains('Attachment: ChatTranscript_') && tsk.Subject.contains('Email:')){
                tsk.Automated_Activity__c = true;
            }
        }
    }
    
}