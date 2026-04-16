/*===================================================================================
* Class :           WC_ClaimClosureBatchCls 
* Author :          Nancy Gopale
* Version :         1.0
* Description :     Claim and Case closure based after all the required steps are completed
* Created Date :    15-Aug-2024
* Iteration :       1 
* Date Modified            Modified By             Description of the update
________________________________________________________________________________
  1 April 2025               LTIMindtree           Second version (MVP 1.0)
==================================================================================*/
/**
 * @description : Claim cloasure along with Case closure and some other related object updates
 */
public without sharing class WC_ClaimClosureBatchCls implements Database.Batchable<sObject>, Database.Stateful,Schedulable {
    /**
 * @description : execute
 * @param sc
 */   
    public void execute(SchedulableContext sc) {
        WC_ClaimClosureBatchCls batchJob = new WC_ClaimClosureBatchCls();
        Database.executeBatch(batchJob,200);
    }
    
     /**
 * @description  start prepare the record query to fetch the record which are eligible for claim closue
 * @param BC
 * @return Database.QueryLocator
 */ 
    public Database.QueryLocator start(Database.BatchableContext BC) {
        String query;
        query='SELECT Id, wc_status__c FROM wc_Claim__c  where  wc_status__c = \'Valorised\' and WC_Is_Claim_Closure_Applicable__c=True AND CreatedDate = LAST_N_DAYS:365 ' ;
        return Database.getQueryLocator(query);
    }
    /**
 * @description  execute or process the the records for claim closure
 * @param BC
 * @param scope
 */ 
    public void execute(Database.BatchableContext BC, List<wc_Claim__c> scope) {
        SET<id> claimid=new SET<id> ();
        for (wc_Claim__c cl: scope){
            claimid.add(cl.id);
        }
        if (!claimid.isEmpty()){
            try{
                List<WC_Claim__c> claimList=[SELECT Id , WC_Status__c FROM WC_Claim__c WHERE Id IN:claimid];
                Set<id> erroredClaimIDs=new Set<id>();
                if(!claimid.isEmpty()){
                    for(WC_Claim__c  cli: claimList){
                        cli.WC_Status__c='Closed';                       
                    }
                    Database.SaveResult[] saveResults = Database.update(claimList, false);
                    for(Database.SaveResult sr : saveResults) {
                        if (!(sr.isSuccess()) ) {
                            erroredClaimIDs.add(sr.getId());
                        }                    
                    }
                    claimid.removeAll(erroredClaimIDs);
                }
               
                /**
                * @description call Queueable Class to update case which takes claim ids as input
                * @param BC
                */
                System.enqueueJob(new WC_CaseProcessQueueable(claimid));
                
                List< WC_ClaimReimbursement__c> claimReimList=[SELECT Id FROM WC_ClaimReimbursement__c WHERE WC_Claims__c IN:claimid];
                List<WC_Claim_Repair_Data__c> crdList=[SELECT ID,WC_Price_Sales_Area__c FROM WC_Claim_Repair_Data__c WHERE WC_Claims__c IN : claimid AND WC_Price_Sales_Area__c!=null];
                if(!claimid.isEmpty()){
                    for(WC_Claim_Repair_Data__c crd:crdList){
                        crd.WC_Price_Sales_Area__c=null;
                    }
                    delete claimReimList;
                    update crdList;          
                }
            }
            catch(DmlException e) {
                System.debug('Error updating records: ' + e.getMessage());
                B2C_ErrorLoggerClass.ErrorLog log = new B2C_ErrorLoggerClass.ErrorLog();
                log.errorDescription = 'Error in Claim closure: ' + e.getMessage();
                log.messageBody = e.getCause() + ' - Line Number : ' + e.getLineNumber() + ' - Stack Trace ' + e.getStackTraceString();
                B2C_ErrorLoggerClass.addErrorLog(log);
            }
        }
    }
    /**
 * @description  finish the claim closure batch job
 * @param BC
 */ 
    public void finish(Database.BatchableContext BC) {
    }
}