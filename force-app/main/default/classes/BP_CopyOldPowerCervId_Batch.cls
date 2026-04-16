/*===================================================================================
* Class :          	BP_CopyOldPowerCervId_Batch 
* Author :          Srijan Saurya
* Version :         1.0
* Description :     This is a batch class which will copy PowercervId to new field called Old PowerCerv Id
* Created Date :    01-September-2021
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/

global class BP_CopyOldPowerCervId_Batch implements Database.Batchable<sObject> {
    
    global Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator([Select Id, BP_PowerCerv_Account_Id__c, Old_BP_PowerCerv_Account_Id__c, BP_is_OHC_Account__c 
                                         From Account 
                                         Where BP_is_OHC_Account__c = true and BP_Market__c = 'ANZ']);
    }
    
    global void execute(Database.BatchableContext bc, List<Account> accScope){
        List<Account> accList = new List<Account>();
        For(Account acc: accScope){
            if(acc.BP_PowerCerv_Account_Id__c != Null || acc.BP_PowerCerv_Account_Id__c != ''){
                acc.Old_BP_PowerCerv_Account_Id__c = acc.BP_PowerCerv_Account_Id__c;
                accList.add(acc);
            }
        }
        try{
            update accList;
        }catch(Exception e){
            System.debug('***Error description***'+e);
        }
    }
    
    global void finish(Database.BatchableContext bc){
        // finish method is called after all batches are processed and We don't need perform anything here Hence it is blank.
    } 
    
}