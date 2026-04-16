/**===================================================================================
* Class         :   WC_OnHoldClaimReprocessBatch 
* Author        :   Lakshmiprashanth
* Version       :   1.0
* Description   :   Batch class to reprocess the on-hold claims to complete the claims process.
* Created Date  :   06-May-2024
* Date Modified             Modified By             Description of the update
==================================================================================*/

global class WC_OnHoldClaimReprocessBatch implements Database.Batchable<SObject> {
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(
            'SELECT Id, WC_Previous_CaseId__c, WC_Previous_Status__c,WC_Claim_Origin__c, WC_Case__c, WC_Status__c ' +
            'FROM WC_Claim__c ' +
            'WHERE WC_Status__c IN (\'Valorization on-hold\', \'Submission on-hold\') '
        );
    }
    
    global void execute(Database.BatchableContext bc, List<WC_Claim__c> scope){
        List<WC_Claim__c> claimList = new List<WC_Claim__c>();
        
        for(WC_Claim__c claim : scope) {
            if((claim.WC_Claim_Origin__c == 'EACEM' || claim.WC_Claim_Origin__c == 'EXCEL') && claim.WC_Status__c == 'Submission on-hold'){
                claim.WC_Status__c = 'Submitted';
                claim.WC_Interim_Status__c = '';
            }else{
                if(String.isNotBlank(claim.WC_Previous_Status__c)){
                    claim.WC_Status__c = claim.WC_Previous_Status__c;
                }
                if(String.isNotBlank(claim.WC_Previous_CaseId__c)){
                    claim.WC_Case__c = claim.WC_Previous_CaseId__c;
                }
            }
            claimList.add(claim);
        }
        if(!claimList.isEmpty()){
            try{
                update claimList;
            }catch(DmlException error){
                WC_ErrorLoggerClass.createErrorLog('WCMS','','WC_OnHoldClaimReprocessBatch',error,'',null,'EC1');
            }
        }
    }
    
    global void finish(Database.BatchableContext bc){
        System.debug('updated claim');
    }
    
}