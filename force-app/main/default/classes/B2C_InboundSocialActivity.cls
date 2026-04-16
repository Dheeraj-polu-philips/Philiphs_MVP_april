/**
@Classname :       B2C_InboundSocialActivity
@Description :     This class is written Create inbound open activity when inbound post is recieved .
@Author:           Neha Garg
@Last Modified:    08/02/2014
**/


/***************************************************************************************************************************
Name: B2C_InboundSocialActivity
Copyright © Philips
============================================================================================================================
Purpose: This class is written to Create inbound open activity when inbound post is recieved 
============================================================================================================================
Test Class:  B2C_InboundSocialActivityTest
History
 
VERSION     AUTHOR                  Modified DATE             DETAIL
1.0         Anshuman Pratap Singh   22/Feb/2024              Automated activity and Customer interaction has been set to true on Task
                                    11 june 2024             Automated activity logice removed
***************************************************************************************************************************/
public with sharing class B2C_InboundSocialActivity {

// This method will create the inbound actiity on case

    public static void createOpenActivity(list <SocialPost>newSocialPost){
        List<Task> taskList = new List <Task>();
        Set<id> caseId =new Set<id>();    
        for ( SocialPost post : newSocialPost ){
            if (post.ParentId != null){
                caseId.add(post.ParentId);
            }
        }   
        Map<Id,Case> caseMap= new Map <Id,Case>([Select id ,OwnerId from Case where Id IN :caseId]);
        for ( SocialPost post : newSocialPost ){
            Task caseTask = new Task();
            if (post.IsOutbound == false){              
                caseTask.WhatId=post.ParentId;
                caseTask.status='Not Started';
                caseTask.Priority='High';
                caseTask.Type='Social Inbound';
                caseTask.B2C_Customer_Interaction__c=true;
                caseTask.Subject=post.Content;           
                caseTask.ReminderDateTime=System.now();
                caseTask.IsReminderSet=true;
                taskList.add(caseTask);
            }
        }
    B2C_ActivityDAO.insertTaskList(taskList);
    }
}