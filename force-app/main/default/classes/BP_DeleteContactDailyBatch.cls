/*Created Date: 04-07-2024  US 3234470
  Created By: Sayali J
  Description: This batch will pick all the OHC  Contacts whose BP_IsDeleted__c is true  and will delete contact after 24 hours.
*/

public class BP_DeleteContactDailyBatch implements Database.Batchable<SObject>, Database.Stateful{
	  public Database.QueryLocator start(Database.BatchableContext bc) {
        DateTime cutoffTime = System.now().addHours(-24);
        return Database.getQueryLocator([
            SELECT Id
            FROM Contact
            WHERE BP_IsDeleted__c  = TRUE AND BP_Is_OHC_Contact__c = TRUE AND WC_WCMS_Contact__c = FALSE 
            AND BP_DeletionScheduledTime__c <= :cutoffTime
        ]);
    }
 
    public void execute(Database.BatchableContext bc, List<Contact> scope) {
        try {
            delete scope;
            Database.emptyRecycleBin(scope); 
        } catch (DmlException e) {
            System.debug('Failed to delete contacts: ' + e.getMessage());
        }
    }
 
    public void finish(Database.BatchableContext bc) {
        // Optional: add logic to run after batch completes
    }
}