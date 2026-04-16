public  without sharing class  B2C_checkWithinBusinessHours {
	
    public class BotInput
    {
        @InvocableVariable (label='Messaging Session')
        public String MsgSession;
         @InvocableVariable (label='Business Hour')
        public String BHName;
    }
    
    public class BotOutput
    {
        @InvocableVariable (required=true)
        public boolean MsgOutput ;
    }
    
    @InvocableMethod(label = 'Within Business Hours Check')
    public static List<Boolean> makeGetCallout(List<botInput> messChan) {
        
        BotInput msg = new BotInput();        
        if(messChan.size() > 0){
            msg = messChan[0];
        }
        
        String bhname= msg.BHName;        
        // Get Business hours based on name, input from bot
        BusinessHours bh = [SELECT Id FROM BusinessHours WHERE name= :bhname];
        
        // Create Datetime with current date/time in local time zone
        Datetime targetTime = Datetime.now();
        
        // Find whether the time is within business hours
        Boolean isWithin= BusinessHours.isWithin(bh.id, targetTime);
        MessagingSession ms = new MessagingSession(ID=msg.MsgSession);  
        if(isWithin == false) {
            ms.isOutOfBusinessHour__c = true;            
            try{
            update ms;
            }catch(Exception e){
                 system.debug('--Exception--'+ e.getMessage() + '--at line no--' + e.getLineNumber());
            }
        } 
        return new List<Boolean>{isWithin};
    }
}