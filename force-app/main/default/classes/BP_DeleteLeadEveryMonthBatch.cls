/*Created Date: 21-06-2024  US 3207621
  Created By: Sayali J
  Description: This batch will pick all the disqualified and BP_IsDeleted__c lead and will delete lead on 1st of next month.
*/
global class BP_DeleteLeadEveryMonthBatch implements Database.Batchable<sObject> {
 
    global Database.QueryLocator start(Database.BatchableContext bc){
      String query;
            if(Test.isRunningTest()){
                 query = 'SELECT Id FROM Lead WHERE Bp_IsDeleted__c = true AND BP_Is_OHC_Lead__c = true LIMIT 100';  
            }
            else{
                 query = 'SELECT Id FROM Lead WHERE Bp_IsDeleted__c = true AND BP_Is_OHC_Lead__c = true';
            }
        system.debug('query-->'+query);
          return Database.getQueryLocator(query);
    }
 
    global void execute(Database.BatchableContext bc, List<Lead> scope) {
        try {
            system.debug('Lead to be deleted -->'+bc);
            delete scope;
            Database.emptyRecycleBin(scope); 
        } catch (DmlException e) {
            System.debug('Failed to delete leads: ' + e.getMessage());
        }
    }
 
    global void finish(Database.BatchableContext bc) {
        // Optional: Add any post-processing logic here
    }
}