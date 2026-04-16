/**
* @description         : This class is created for LWC component b2CTimeTracker. 
* @author              : Nandan S
* @created on          : Sept-2024
* @modified on			: 14/07/2025 - Added Task object to show timer on task object by Nithin Vemula (US-3754700)
**/
public without sharing class B2C_TimeTrackerController {

    public class TabDataWrap{
        @AuraEnabled public String tabId{get;set;}
        @AuraEnabled public Boolean subTab{get;set;} 
        @AuraEnabled public String parentTabName{get;set;}
        @AuraEnabled public String parentTabId{get;set;}
        @AuraEnabled public String tabName{get;set;}
        @AuraEnabled public Long timeFocused{get;set;}
        @AuraEnabled public String caseNumber{get;set;}
        @AuraEnabled public String secCaseId{get;set;}
    }
    
    public class CaseDataWrap{
        @AuraEnabled public Boolean isCase{get;set;}
        @AuraEnabled public String caseId{get;set;}
        @AuraEnabled public String linkedCase{get;set;}
        @AuraEnabled public String caseNumber{get;set;} 
        @AuraEnabled public Double timeDuration{get;set;}
    }
    
    @AuraEnabled
    public static void saveTimeNew(String tabFocusedData) {
        if(tabFocusedData != NULL){
            TabDataWrap tabWrapperData = (TabDataWrap) System.JSON.deserialize(tabFocusedData, TabDataWrap.class); 
            string objName = getObjectTypeName(tabWrapperData.tabId);
            List<B2C_Record_Timer__c> caseRecord = getExistingTimeRec(tabWrapperData.tabId, objName);
            if(caseRecord != NULL && !caseRecord.isEmpty()){
                caseRecord[0].B2C_Time_Spent_Seconds__c = tabWrapperData.timeFocused;
                if(objName== 'Case'){
                    caseRecord[0].B2C_Reporting_Case__c = tabWrapperData.tabId;
                }
                update caseRecord;
            }else{
                B2C_Record_Timer__c caseTracker = new B2C_Record_Timer__c();
                if(objName == 'Case'){
                    caseTracker.B2C_Case__c = tabWrapperData.tabId;
                    caseTracker.B2C_Reporting_Case__c = tabWrapperData.tabId;
                } else if(objName == 'LiveChatTranscript'){
                    caseTracker.B2C_Chat_Transcript__c = tabWrapperData.tabId;
                } else if(objName == 'MessagingSession'){
                    caseTracker.B2C_Messaging_Session__c = tabWrapperData.tabId;
                } else if(objName == 'Account'){
                    caseTracker.B2C_Account__c = tabWrapperData.tabId;
                }
                //Added By Nithin
                else if(objName == 'Task'){
                    List<Task> taskLst = [SELECT Id,Subject,WhoId, WhatId FROM Task WHERE Id =:tabWrapperData.tabId limit 1];
                    caseTracker.B2C_Task_Id__c = taskLst[0].Id;
                    caseTracker.B2C_Task_Subject__c = taskLst[0].Subject;
                }
                caseTracker.B2C_Time_Spent_Seconds__c = tabWrapperData.timeFocused;
                insert caseTracker;
            }
        }
    }
    
    @AuraEnabled
    public static String linkSecondaryCaseRecord(String parRecId, String parRecName, String caseRecId) {
        List<B2C_Record_Timer__c> timerRecords = getExistingTimeRec(parRecId, parRecName);
        if( (!timerRecords.isEmpty()) && timerRecords[0].B2C_Reporting_Case__c != caseRecId){
            timerRecords[0].B2C_Reporting_Case__c = caseRecId;
            update timerRecords[0];
            return timerRecords[0].B2C_Reporting_Case__c;
        }
        return null;
    }
    
    @AuraEnabled
    public static CaseDataWrap getTimeNew(String objRecId) {
        CaseDataWrap csWp = new CaseDataWrap();
        if(objRecId != NULL){
            Id caseId;
            string objName = getObjectTypeName(objRecId);
            List<B2C_Record_Timer__c> caseTimers = getExistingTimeRec(objRecId, objName);
            csWp.isCase = false;
            if(caseTimers != NULL && !caseTimers.isEmpty()){
                csWp.linkedCase = caseTimers[0].B2C_Reporting_Case__c;
                csWp.timeDuration = caseTimers[0].B2C_Time_Spent_Seconds__c;
                if(objName == 'Case'){
                    csWp.caseId = caseTimers[0].B2C_Case__c;
                    csWp.caseNumber = caseTimers[0].B2C_Case__r.CaseNumber;
                    csWp.isCase = true;
                } else if(objName == 'LiveChatTranscript'){
                    csWp.caseId = caseTimers[0].B2C_Chat_Transcript__c;
                    csWp.caseNumber = caseTimers[0].B2C_Chat_Transcript__r.Name;
                }else if(objName == 'MessagingSession'){
                    csWp.caseId = caseTimers[0].B2C_Messaging_Session__c;
                    csWp.caseNumber = caseTimers[0].B2C_Messaging_Session__r.Name;
                }else if(objName == 'Account'){
                    csWp.caseId = caseTimers[0].B2C_Account__c;
                    csWp.caseNumber = caseTimers[0].B2C_Account__r.Name;
                //Added By Nithin
                }else if(objName == 'Task'){
                    csWp.caseId = caseTimers[0].B2C_Task_Id__c;
                    csWp.caseNumber = caseTimers[0].B2C_Task_Id__c;
                }
            }
            if(csWp.caseId != NULL){
                return csWp;
            }else{
                if(objName == 'Case'){
                    List<Case> caseLst = [SELECT Id, CaseNumber FROM Case WHERE Id =:objRecId limit 1];
                    csWp.caseNumber = caseLst[0].CaseNumber;
                    csWp.isCase = true;
                }else if(objName == 'LiveChatTranscript'){
                    List<LiveChatTranscript> chatLst = [SELECT Id,Name FROM LiveChatTranscript WHERE Id =:objRecId limit 1];
                    csWp.caseNumber = chatLst[0].Name;
                }else if(objName == 'MessagingSession'){
                    List<MessagingSession> msgSessionLst = [SELECT Id,Name FROM MessagingSession WHERE Id =:objRecId limit 1];
                    csWp.caseNumber = msgSessionLst[0].Name;
                }else if(objName == 'Account'){
                    List<Account> accLst = [SELECT Id,Name FROM Account WHERE Id =:objRecId limit 1];
                    csWp.caseNumber = accLst[0].Name;
                //Added By Nithin
                }else if(objName == 'Task'){
                    List<Task> taskLst = [SELECT Id,Subject,WhoId, WhatId FROM Task WHERE Id =:objRecId limit 1];
                    csWp.caseNumber = (taskLst[0].Subject != null)? taskLst[0].Subject:taskLst[0].Id;
                }
                return csWp;
            }
        }
        return csWp;
    }
    
    @AuraEnabled
    public static List<B2C_Record_Timer__c> getExistingTimeRec(String objRecId, String objectName) {
        String curUsr;
        curUsr=UserInfo.getUserId();
        String objName = objectName;
        if(objName == NULL){
            objName = getObjectTypeName(objRecId);
        }
        String[] validObjList = new String[] {'Case', 'LiveChatTranscript', 'MessagingSession', 'Account', 'Task'};
            if(validObjList.contains(objName)){                
                String innerQuery1 = 'SELECT Id,B2C_Task_Id__c, B2C_Time_Spent_Seconds__c,B2C_Reporting_Case__c,B2C_Case__c,B2C_Case__r.CaseNumber,B2C_Chat_Transcript__c,B2C_Chat_Transcript__r.Name,';
                String innerQuery2 = 'B2C_Messaging_Session__c,B2C_Task_Subject__c, B2C_Messaging_Session__r.Name,B2C_Account__c,B2C_Account__r.Name,';
                String query = innerQuery1 + innerQuery2 +'CreatedById FROM B2C_Record_Timer__c WHERE CreatedDate = TODAY AND CreatedById =:curUsr ';
                String caseFilterStr='AND B2C_Case__c =:objRecId ';
                String chatFilterStr='AND B2C_Chat_Transcript__c =:objRecId ';
                String msgFilterStr='AND B2C_Messaging_Session__c =:objRecId ';
                String accFilterStr='AND B2C_Account__c =:objRecId ';
                String taskFilterStr='AND B2C_Task_Id__c =:objRecId '; //Added By Nithin
                String orderByStr='ORDER BY CreatedDate DESC LIMIT 1';
                if(objName != NULL && objName == 'Case'){
                    query += caseFilterStr;
                }else if(objName != NULL && objName == 'LiveChatTranscript'){
                    query += chatFilterStr;
                }else if(objName != NULL && objName == 'MessagingSession'){
                    query += msgFilterStr;
                }else if(objName != NULL && objName == 'Account'){
                    query += accFilterStr;
                }
                //Added By Nithin
                else if(objName != NULL && objName == 'Task'){
                     query += taskFilterStr;
                }
                query += orderByStr;
                List<B2C_Record_Timer__c> recList  = dataBase.query(query);
                if(recList.size()>0){
                    return recList;
                }
            }
        return null;
    }   
    
    public static String getObjectTypeName(String recId) {
        if(String.isNotBlank(recId)){
            Id currentRecordId = Id.valueOf(recId);
            String objName = currentRecordId.getSObjectType().getDescribe().getName();
            return objName;
        }
        return null;
    }
    
}