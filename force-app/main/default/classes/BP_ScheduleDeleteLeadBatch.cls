/*Created Date: 21-06-2024  US 3207621
  Created By: Sayali J
  Description: This is the schedulable class for BP_DeleteLeadEveryMonthBatch.
*/
global class BP_ScheduleDeleteLeadBatch implements Schedulable {
    global void execute(SchedulableContext sc) {
        BP_DeleteLeadEveryMonthBatch batch = new BP_DeleteLeadEveryMonthBatch();
        Database.executeBatch(batch, 200); 
    }
}