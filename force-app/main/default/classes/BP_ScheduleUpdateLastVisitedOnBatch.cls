/*Created Date: 19-07-2024  US 3240297
  Created By: Esoof Sk
  Description: This is the schedulable class for BP_UpdateLastVisitedOnBatch.
*/
global class BP_ScheduleUpdateLastVisitedOnBatch implements Schedulable {
    global void execute(SchedulableContext sc) {
        BP_UpdateLastVisitedOnBatch batch = new BP_UpdateLastVisitedOnBatch();
        Database.executeBatch(batch,200);
    } 
}