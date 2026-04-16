/*Created Date: 04-07-2024  US 3234470
  Created By: Sayali J
  Description: This is the schedulable class for BP_DeleteContactDailyBatch.
*/
public class BP_ScheduleDeleteContactDailyBatch implements Schedulable {
public void execute(SchedulableContext sc) {
        BP_DeleteContactDailyBatch batch = new BP_DeleteContactDailyBatch();
        Database.executeBatch(batch,200);
    }
}