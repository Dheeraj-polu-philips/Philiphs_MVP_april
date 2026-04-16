global class ST_Email2UserSC implements Schedulable {
    
    global void execute(SchedulableContext SC)
    {
        
        ST_Email2User B = new ST_Email2User();//batch class
        database.executebatch(B,200);
    }
}