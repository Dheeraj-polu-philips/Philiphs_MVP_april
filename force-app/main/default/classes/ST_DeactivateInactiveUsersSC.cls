global class ST_DeactivateInactiveUsersSC implements Schedulable {
    
    global void execute(SchedulableContext SC)
    {
        
        ST_DeactivateInactiveUsers B = new ST_DeactivateInactiveUsers();//batch class
        database.executebatch(B,200);
    }
}