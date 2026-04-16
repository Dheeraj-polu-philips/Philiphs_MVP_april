/**
@Classname :       B2C_OneContact_ActivityDAO
@Description :     This class is written to perform query/DML operation on activity Object.
@Author:           Anurag Singh
@Last Modified:    08/04/2015
**/
public with sharing class B2C_OneContact_ActivityDAO {

 /**
    @Description:Query on activity Object to get List of activities
    @Param: set(id)
    @return:list<task>
    **/
   
    public static List<task> getTaskAttachmentList(set<Id>taskIdSet) {
     List<task> taskAttachmentList; 
        If(taskIdSet!= null && !taskIdSet.Isempty()) {
            try {
               taskAttachmentList= [SELECT Id,WhatId,WhoId,IsChatTranscript__C,Chat_Email__c,CallObject from task where Id=:taskIdSet and CallObject!=null];
            } catch(QueryException qexp) {
              system.debug('Query Failed ' + qexp);
            }
        }
        return taskAttachmentList;
    } 
    
 }