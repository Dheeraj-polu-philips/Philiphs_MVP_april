global class ST_Email2User implements Database.Batchable<sObject>
{
    List<String> lstids = new List<String>();
    global Database.QueryLocator Start(Database.BatchableContext BC)
    {
        String query ='';
        list <String> profilelabel = system.label.Excludedprofiles.split(',');  
        query = 'SELECT Id,email,IsActive FROM User WHERE IsActive = TRUE AND ContactId=\'\' AND profile.Name NOT IN: profilelabel AND  LastLoginDate < LAST_N_DAYS:40';
        if(Test.isRunningTest()){
            query = 'SELECT Id,IsActive FROM User WHERE IsActive = TRUE limit 1';
        }
        return Database.getQuerylocator(query);
    }
    global void execute(Database.BatchableContext BC, List<User> scope)
    {
        for(User userobj:scope){
            
            lstids.add(userobj.Id);
            
            
        }
        
        Messaging.MassEmailMessage mail = new Messaging.MassEmailMessage();
        mail.setTargetObjectIds(lstids);
        mail.setSenderDisplayName('System Admin');
        EmailTemplate emailTemplate = [Select Id,Subject,Description,HtmlValue,DeveloperName,Body from EmailTemplate where Name='ST_emailNotification2user'];   
        mail.setTemplateId(emailTemplate.Id);
        mail.setSaveASActivity(False);
        
        Messaging.sendEmail(new Messaging.MassEmailMessage[] {mail});
    }
    
    global void finish(Database.BatchableContext BC)
    {
    }
}