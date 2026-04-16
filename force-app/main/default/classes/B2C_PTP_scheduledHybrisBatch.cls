global class  B2C_PTP_scheduledHybrisBatch implements Schedulable {
   global void execute(SchedulableContext SC) {
    database.executeBatch(new B2C_PTP_HybrisBatch(), 1);
   }
}