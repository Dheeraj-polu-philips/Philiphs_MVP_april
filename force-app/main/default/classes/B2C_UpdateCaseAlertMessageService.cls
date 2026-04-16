/**
@Classname :      B2C_UpdateCaseAlertMessageService
@Description :    This class is written to update the Alert Message field when a product or an asset gets Alert gets updated
@Last Modified:   03/27/2017
@Last Modification Desc : US241653 - Solve issue with missed updates from SFDC in WOs 117 with Product Alert Message - Disabling Tasks creation for Integration Agent
@Author:          Sujit

10/03/2024	Vedha S				US3023153 : PIL : Resolve Prod issues from Feb Release- Task Trigger 

**/

/***************************************************************************************************************************
Name: B2C_UpdateCaseAlertMessageService
Copyright © Philips
============================================================================================================================
Purpose: This class is written to update the Alert Message field when a product or an asset gets Alert gets updated
============================================================================================================================

History
 
VERSION     AUTHOR                  Modified DATE             DETAIL
1.0         Anshuman Pratap Singh   22/Feb/2024              Automated activity has been set to true on Task
                                    11 june 2024             Automated activity logic removed
***************************************************************************************************************************/
public with sharing class B2C_UpdateCaseAlertMessageService {
    
    
    /**
@Description: Creates a map of Case to Tasks on Cases being updated to close
@Param :      List of Cases being updated(Trigger.new,Trigger.old,Isinsert boolean,Isafter boolean)
@Return:      Void
**/
    public static void insertCaseAlertMessage(List<case> newTriggerList,List<case> oldTriggerList,Boolean isInsert,Boolean isAfter) {
        list<case> updateCasesList = new list<case>();
        for(Case newCase:newTriggerList) {
            if(isInsert && !isAfter) {
                if(newCase.Alert_Message__c!= null && newCase.Alert_Message__c!='' && newCase.Status!=Label.B2C_Case_Status) {
                    newCase.Previous_Alert_Message__c=newCase.Alert_Message__c.substring(0,newCase.Alert_Message__c.indexOf(label.B2C_HTML_Image_UpdateCaseAlertMessageService));
               }
            }else if(isInsert && isAfter) {
                if(newCase.Alert_Message__c!= null && newCase.Alert_Message__c!='' && newCase.Status!=Label.B2C_Case_Status) {                  
                    updateCasesList.add(newCase);    
                }
            }//US3023153
            else if(newCase.Alert_Message__c!= null && newCase.Alert_Message__c!='' && newCase.Alert_Message__c.substring(0,newCase.Alert_Message__c.indexOf(' '+label.B2C_HTML_Image_UpdateCaseAlertMessageService))!=newCase.Previous_Alert_Message__c && newCase.Status!=Label.B2C_Case_Status) {  
                if((!isInsert && !isAfter)){
                    newCase.Previous_Alert_Message__c=newCase.Alert_Message__c.substring(0,newCase.Alert_Message__c.indexOf(label.B2C_HTML_Image_UpdateCaseAlertMessageService));
                }else if(!isInsert && isAfter){
                    updateCasesList.add(newCase);
                }
            }
        }
        //US3023153 after update 
        if( (isInsert && isAfter) || (!isInsert && isAfter) ) { 
            if(B2C_CheckRecursive.runOnce()) {     
                //US241653 - Disabling tasks creation for integration agent on alert message.
                //Author - Sujit 
                List<Profile> integrationAgentProfileList=B2C_UserDAO.getIntegrationAgentProfileInfo();
                Profile intAgentProfile = new Profile();
                if(integrationAgentProfileList.size()>0)
                    intAgentProfile = integrationAgentProfileList[0];
                if(userinfo.getProfileId() != intAgentProfile .Id)
                    addTasktoCase(updateCasesList);
            }
        } 
        
    }
    
    
    /**
@Description: Sets the values for the  tasks and inserts them
@Param :    List of cases
@Return:    Void
**/
    
    public static void addTasktoCase(List<case> updatedCasesList) {    
        list<task> taskToInsertList = new list<task>();
        task caseTask;
        if(updatedCasesList.size()>0) {
            for(Case upCases:updatedCasesList ) {
                caseTask = new task();
                caseTask.WhatId=upCases.Id;
                caseTask.OwnerId=UserInfo.getUserId();
                caseTask.status='Not Started';
                caseTask.Priority='High';
                caseTask.Type='Alert Message';
                caseTask.Subject=upCases.Alert_Message__c.substring(0,upCases.Alert_Message__c.indexOf(label.B2C_HTML_Image_UpdateCaseAlertMessageService));           
                caseTask.ReminderDateTime=System.now();
                caseTask.IsReminderSet=true;
                taskToInsertList.add(caseTask);
            }
            B2C_ActivityDAO.insertTaskList(taskToInsertList);
        }
    }    
    
}