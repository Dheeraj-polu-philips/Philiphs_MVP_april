/**
@Classname        :  B2C_KMFT_MassRecordDeletionBatch
@Description      :  This class is written to delete KM Feature tracking records for past 3 months at the last day of each month .
@Author           :  Prasad
@Created:   :  10/15/2020
@Created By :  Prasad         909890-KM::Quarterly Deletion of "KM Features Tracking" Records
**/

global class B2C_KMFT_MassRecordDeletionBatch implements Database.Batchable<sObject>,Schedulable,Database.Stateful{
 
  List<KM_Feature_Tracking__c> kmft = new List<KM_Feature_Tracking__c>();
    global B2C_KMFT_MassRecordDeletionBatch (){
     }
// Query to fetch the records which are more than 90 days old
//label to store the number of days the records should be older than
    global Database.QueryLocator start(Database.BatchableContext BC){
     Datetime dt= System.now()-Integer.valueof(System.Label.B2C_KMFT_Record_Deletion_Days);
     //String formatedDt = dt.format('yyyy-MM-dd'T'HH:mm:ss'Z'');
    String query='select Id from KM_Feature_Tracking__c where CreatedDate <:dt';
        return Database.getQueryLocator(query);
    }
//added record in the list to avoid getting sfdc governor limit error
    global void execute(Database.BatchableContext BC, List<KM_Feature_Tracking__c>scope){
      for(KM_Feature_Tracking__c km :scope)
      {
       kmft.add(km);
       }
        
    }

   global void execute(SchedulableContext ctx) 
    {
        Database.executeBatch(new B2C_KMFT_MassRecordDeletionBatch());
    }
   //delete the records from the list 
     global void finish(Database.BatchableContext BC){
            // Logic to be Executed at finish
            delete kmft;
            
       }
}