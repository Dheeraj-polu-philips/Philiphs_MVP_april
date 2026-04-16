public class B2C_businessHourcheckinBot {

    public class botInput
    {
        @InvocableVariable (label='Messaging Channel' required=true)
        public String MsgChannel;
        
        @InvocableVariable (label='Messaging Session' required=true)
        public String MsgSession;  
    }
    public class botOutput
    {
        @InvocableVariable (required=true)
        public boolean MsgOutput ;
    }
    @InvocableMethod(label='Get Business Hours') 
    public static List<botOutput> checkHours(List<botInput> messChan)
    {
        botInput msg = new botInput();
        
        if(messChan.size() > 0){
            msg = messChan[0];
        }
        MessagingSession ms = [select id,StartTime,isOutOfBusinessHour__c,MessagingChannelId from MessagingSession where id=:msg.MsgSession];
        MessagingChannel mc = [select id,BusinessHoursId from MessagingChannel where id=:ms.MessagingChannelId];
        BusinessHours bh= [select id from BusinessHours where Id=:mc.BusinessHoursId limit 1];
        
        Datetime dt = ms.StartTime;
        system.debug('dt-->' +dt);
        Boolean isWithin= BusinessHours.isWithin(bh.id,dt);
        system.debug('Boolean---> ' +isWithin);
      // US Whats2.0 Phase 2 : we are checking business hour for setting isOutOfBusinessHour__c filed to true so that we can set the messaging status as Out of business hour.
        
        if(isWithin == false) {
            ms.isOutOfBusinessHour__c = true;
            try{
            update ms;
            }catch(Exception e){
                 system.debug('--Exception--'+ e.getMessage() + '--at line no--' + e.getLineNumber());
            }
        }
        
        List<botOutput> msgOptList = new List<botOutput>();
        botOutput msgOpt = new botOutput();
        msgOpt.MsgOutput=isWithin;
        msgOptList.add(msgOpt);
        system.debug('msgOptList-->' +msgOptList);
        return msgOptList;
        
    
        
    }
    
}