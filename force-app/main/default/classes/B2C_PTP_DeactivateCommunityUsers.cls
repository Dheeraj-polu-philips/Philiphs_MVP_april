/************************************story-854386*************************************************/
global class B2C_PTP_DeactivateCommunityUsers implements Database.Batchable<sObject>,Database.stateful{
    global Integer activeRec = 0; 
    global Integer revokeRec = 0; 
    global string num;
    global string selected_locale;
    global string profile1;
    global Integer revokeRecFail= 0;
    global string query;
    global List<String> errors = new List<String>();
    global B2C_PTP_UserDeactivation__c deactiveValues;
    global list<string> Locale_val;
    global list<string> email_Ids;
    global string qry_limit='0';
    
    global Database.QueryLocator start(Database.BatchableContext bc){
        
        deactiveValues = B2C_PTP_UserDeactivation__c.getall().values();
        selected_locale= deactiveValues.Locale__c;
        num = deactiveValues.Days__c;
        if(deactiveValues.Limit__c !=null){
        	qry_limit = deactiveValues.Limit__c;
        }
        profile1 = 'Customer Community Login Profile'; 
        Locale_val = selected_locale.split(',');
        system.debug('Locale : '+Locale_val);
        system.debug('qry_limit : ' +qry_limit);
        
        query = 'SELECT Id, IsActive, Locale__c FROM User WHERE IsActive = TRUE ';
        if(deactiveValues.all_Locale__c == TRUE){
            query +=  'AND Profile.Name =:profile1 AND (LastLoginDate < LAST_N_DAYS:'+ num + ' OR (LastLoginDate = null AND CreatedDate < LAST_N_DAYS:'+ num +')) LIMIT ' +qry_limit;
        }else if(deactiveValues.all_Locale__c == FALSE){
            query +=  'AND Profile.Name =:profile1 AND (LastLoginDate < LAST_N_DAYS:'+ num + ' OR (LastLoginDate = null AND CreatedDate < LAST_N_DAYS:'+ num +'))  AND Locale__c =: Locale_val LIMIT ' +qry_limit;
        }
        system.debug('Query : ' +query);
        system.debug('qry_limit2 : ' +qry_limit);
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<User> Scope){
        //process each batch of records default size is 200
        System.debug('Scope : '+Scope);
        for(User usr: scope){
            activeRec = activeRec+1;
            usr.IsActive= FALSE;          
        }
        try{
            List<Database.SaveResult> saveResults = Database.update(scope, false);
            for (Database.SaveResult sr : saveResults) {
                if (sr.isSuccess()) {
                    revokeRec = revokeRec+1;                        
                }
                else {
                    // Operation failed, so get all errors                
                    for (Database.Error err : sr.getErrors()) {
                        revokeRecFail = revokeRecFail+1;
                        System.debug('The following num of error has occurred.'+ revokeRecFail);                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('User fields that affected this error: ' + err.getFields());
                        errors.add(err.getMessage());
                    }
                }
            }
        }
        catch(Exception e){
            system.debug(e);
        } 
    }
    
    global void finish(Database.BatchableContext BC){
        system.debug('Inside Finish' );
        AsyncApexJob a = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email
                          FROM AsyncApexJob 
                          WHERE Id = :BC.getJobId()];
        email_Ids = deactiveValues.Email_IDs__c.split(',');
        
        //string sendEmail_Ids = email_Ids;
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(email_Ids); 
        mail.setSubject('Deactivate Community User Apex Job Status: ' + a.Status);
        mail.setPlainTextBody('The batch Apex job processed deactivating ' + revokeRec + ' users from '+ activeRec + ' eligible users and ' +revokeRecFail+' failed.');
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}