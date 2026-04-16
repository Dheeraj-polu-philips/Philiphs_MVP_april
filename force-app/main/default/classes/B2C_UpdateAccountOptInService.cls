/**
@Classname :       B2C_UpdateAccountOptInService
@Description :     This class is written to update the Permission Granted Field on Account
@Author:           Anurag Singh
@Last Modified:    03/27/2015
**/
public with sharing  class B2C_UpdateAccountOptInService {
    
    /**
    @Description: Update Permission Granted  field on activity creation.
    @Param :      List of activities  being inserterd(Trigger.new).
    @Return:      Void.
    **/
    public static void setPermissionGrantedonAccount (Map<Id,Task> oldTriggerMap,List<Task>newTriggerList) {
     set<Account> updateAccountset = new set<Account>();
     List<Account> updateAccountList = new List<Account>();
     List<case> associatedCaseList = new List<case>();
     set<Id> caseIdSet= new set<id>();
         for(Task newTask :newTriggerList) {
             If(newTask.WhatId!=null && oldTriggerMap.get(newTask.Id).WhatId==null && newTask.IsOptIn__c  &&  newTask.CallObject!=null) {
                     caseIdSet.add(newTask.WhatId);
                 }
         }
         If(caseIdSet!=null && !caseIdSet.isEmpty()) {
             associatedCaseList =B2C_OneContact_CaseDAO.getCaseAccountInfo(caseIdSet);
             If(associatedCaseList!=null && !associatedCaseList.IsEmpty()) {
                 for(case caseLoopvar:associatedCaseList) {
                     If(caseLoopvar.AccountId!=null && caseLoopVar.Account.Permission_Granted__c!='Opt In') {
                         account updateAccount = new Account();
                         updateAccount.Id=caseLoopvar.AccountId;
                         UpdateAccount.Permission_Granted__c='Opt In';
                         updateAccountset.add(UpdateAccount);                     
                     }
                 }
                 If(updateAccountset!=null && !updateAccountset.Isempty()) {
                          updateAccountList.addAll(updateAccountset);
                 }
                 
             }
         }

     If(UpdateAccountList!=null && !UpdateAccountList.Isempty()) {
         B2C_OneContact_AccountDAO.updateAccountList(UpdateAccountList);
     }
    }
}