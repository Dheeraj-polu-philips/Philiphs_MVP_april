global class B2C_PTP_DeactiveCommunityUsrScheduler implements Schedulable {

    global void execute(SchedulableContext sc) {
    B2C_PTP_DeactivateCommunityUsers b = new B2C_PTP_DeactivateCommunityUsers();
    database.executebatch(b);
    } 
}