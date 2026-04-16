/*===================================================================================
* Class :           WC_PO_BatchScheduler
* Author :          Vinod Beniwal
* Version :         1.0
* Description :     Schedulable class for PO
* Created Date :    10 March 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________
07 April 2025               LTIMindtree           Second version (MVP 1.0)
==================================================================================*/
public class WC_PO_BatchSchedulerWeekly implements Schedulable {
    
   
    
    // Execute method
    public void execute(SchedulableContext sc) {
        string weekly='Weekly';
            Database.executeBatch(new WC_CreatePO_BatchClass(weekly),1);
        
    }
    
    // Scheduling Job
    public static void scheduleWeeklyBatch() {
        String cronExp = '0 0 4 ? * 2'; // Runs every Monday at 4 AM
        String jobName = 'WeeklyPOBatchJob';
        System.schedule(jobName, cronExp, new WC_PO_BatchSchedulerWeekly());
    }
}