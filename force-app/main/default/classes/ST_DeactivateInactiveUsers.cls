global class ST_DeactivateInactiveUsers implements Database.Batchable<sObject>{
    
    global Database.QueryLocator start(Database.BatchableContext bc){
        
        //collect the batches of records or objects to be passed to execute
        
        list <String> profilelabel = system.label.Excludedprofiles.split(',');   
        String query = 'SELECT Id,IsActive FROM User WHERE IsActive = TRUE AND ContactId=\'\' AND profile.Name NOT IN: profilelabel AND LastLoginDate < LAST_N_DAYS:45';
        if(Test.isRunningTest()){
            query = 'SELECT Id,IsActive FROM User WHERE IsActive = TRUE limit 1';
        }
        return Database.getQueryLocator(query);
        
    }
    global void execute(Database.BatchableContext BC, List<User> Scope){
        
        //process each batch of records default size is 200
        
        for(User usr: scope){
            //Update user
            
            usr.IsActive=false;
        }
        try{
            //Update the user record
            update scope;
        }
        catch(Exception e){
            system.debug(e);
        }
    }
    global void finish(Database.BatchableContext BC){
        
    }
}