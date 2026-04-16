/*===================================================================================
* Class :           WC_CaseProcessQueueable 
* Author :          Thanusha Malave
* Version :         1.0
* Description :     This queueable class updates a list of Case records asynchronously using a background process.
* Created Date :    06-Jun-2025
* Iteration :       1 
* Date Modified            Modified By             Description of the update
________________________________________________________________________________
==================================================================================*/
public class WC_CaseProcessQueueable implements Queueable{

	// Set to hold the Claim Ids
	private Set<Id> queueableclaimId;

	// Constructor
	public WC_CaseProcessQueueable(Set<Id> claimid) {
		this.queueableclaimId = claimid;
	}

	/**
		@description start
		@description start Execute method to process the Case update
		@param BC
		@return Database.QueryLocator
	*/
	public void execute(QueueableContext context) {
		List<Case> caseList=[SELECT Id ,status,Account.isPersonAccount,Case_Reason__c,Case_Action_Resolution__c,createdbyId,ownerId 
        FROM Case WHERE WC_Claims__c IN:queueableclaimId 
        AND case_type__c='Product Related' AND Status != 'Closed'];
		for (Case caseRecord : caseList) {
			caseRecord.Status = 'Closed'; 
			if(!caseRecord.Account.isPersonAccount){
				caseRecord.Case_Reason__c='Product Issue';
				caseRecord.Case_Action_Resolution__c='Order/ Delivery';
            }else{
                caseRecord.ownerid=caseRecord.createdbyId;
            }
		}
		if(!caseList.isEmpty()){
			Database.SaveResult[] saveResults = Database.update(caseList, false);       
		}
	}
}