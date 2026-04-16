/**
@Classname        :  B2C_KM_ArticleExportBatch
@Description      :  This class is written to generate the XML of Articles.
@Author           :  Chiranjeeb
@Last Modified:   :  7/20/2017
@Last Modified By :  Sujit         US256496-Limit Batch size to 1
@Last Modified By : Subhro - US239433 - Making the query string in such a way so that it can be run both via scheduler and dev console.
@Last Modified By :  Piyush Sharma - 1708507 - Sending an email to IT admin and KM Product Owner on failure of Batch.
**/

global class B2C_KM_ArticleExportBatch implements Schedulable,Database.Batchable<sObject>,Database.AllowsCallouts,Database.Stateful
{
    Global Static Datetime Batchtime;
    global integer count = 0;
    global integer size;
    global List<KnowledgeArticle> listKM = new List<KnowledgeArticle>();
    global string CQ5folderId = string.valueof(Label.B2C_CQ5_Articles_Folder_Id);
    String RunBatchORArticleId = Label.B2C_KM_Batch_Article_ID;
    
    global List<KnowledgeArticle> start(Database.BatchableContext BC) 
    {
        if(RunBatchORArticleId == 'batch')
        {
            Batchtime = system.now();
            listKM = [Select Id from KnowledgeArticle where MasterLanguage='en_US']; 
        }
        else
        {
            listKM = [Select Id from KnowledgeArticle where MasterLanguage='en_US' and id=:RunBatchORArticleId];
        }
        return listKM;
        
    }  
    
    //Batch Scheduler Execute Method
    global void execute(SchedulableContext SC)
    {
        B2C_KM_ArticleExportBatch batchInstance = new B2C_KM_ArticleExportBatch();
        database.executebatch(batchInstance,Integer.valueOf(Label.B2C_KM_XML_Generation_Batch_Size));
    }
    
    //Execute method 
    global void execute(Database.BatchableContext BC, List<KnowledgeArticle> scope) 
    {
        
        if(scope.size()>0 && !scope.IsEmpty())
        {
            try {
                B2C_KM_ArticleXMLGeneration XMLgeneration = new B2C_KM_ArticleXMLGeneration();
                XMLgeneration.KMArticleXMLGeneration(scope);
            } catch(Exception e) {
                // Email Logic to send Exception to IT admin
                String errorBody = '';
                errorBody += 'Knowledge Article Id (KnowledgeArticleId) - ' + scope[0].Id + '<br/>';
                errorBody += 'Error at Line number - ' + e.getLineNumber() + '<br/>';
                errorBody += 'Error Message - ' + e.getMessage() + '<br/>';
                errorBody += 'Error Cause - ' + e.getCause() + '<br/>';
                errorBody += 'Error Type Name - ' + e.getTypeName() + '<br/>';
                errorBody += 'Error Stack Trace - ' + e.getStackTraceString() + '<br/>';
                sendEmail(errorBody);
            }
        }
        
    }   
    //Finish method  
    global void finish(Database.BatchableContext BC) 
    {
        AsyncApexJob AsyncApexJob  = [SELECT Id, Status, NumberOfErrors,ExtendedStatus, JobItemsProcessed,TotalJobItems, CreatedBy.Email,CreatedDate FROM AsyncApexJob WHERE Id =:BC.getJobId()];
        //Update only when the whole batch runs.
        if(RunBatchORArticleId == 'batch') {
            // 1708507 - Send an email to Product owner and IT Admin on failure of Batch Job.
            if(AsyncApexJob.NumberOfErrors > 0 || Test.isRunningTest()) {
                sendEmail(AsyncApexJob.ExtendedStatus);
            }
            
            B2C_KM_DateTime__c updateTime = new B2C_KM_DateTime__c();
            updateTime = [Select Id, Name, Batch_DateTime__c from B2C_KM_DateTime__c limit 1];
            updateTime.Batch_DateTime__c = AsyncApexJob.CreatedDate;
            //Adding Try/Catch as part of US: 322344 - Code Review fixes
            try {
                update updateTime;
            } catch(Exception e) {
                system.debug('Exception:'+e.getMessage());
            }
            
            // Code added for #CHG0031784, Author Vivek Kumar
            B2C_KM_Count__c updateCount = new B2C_KM_Count__c();
            count = [SELECT count() FROM Document WHERE FolderId = :CQ5folderId];
            updateCount = [Select Id, Name, Batch_DateTime__c, Count__c from B2C_KM_Count__c limit 1];
            updateCount.Batch_DateTime__c = AsyncApexJob.CreatedDate;
            updateCount.Count__c = count;
            //Adding Try/Catch as part of US: 322344 - Code Review fixes
            try{
                update updateCount;
            }
            catch(Exception e){
                system.debug('Exception:'+e.getMessage());
            }
            // Code block line 57 ends 
        }
    }
    
    public void sendEmail(String errorMessage) {
        List<String> emailList = new List<String>();
        String strEmail = System.Label.B2C_KM_Email_Addresses_KM_Team;
        if(strEmail != '') {
            emailList = strEmail.split(',');
        } else {
            return;
        }
        String emailRegex = '^[a-zA-Z0-9._|\\\\%#~`=?&/$^*!}{+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}$';
        Set<String> toEmailAddressesSet = new Set<String>();
        for(String ea : emailList) {
            String strEmailAddress =  ea.trim();
            Pattern MyPattern = Pattern.compile(emailRegex);
            Matcher EmailMatcher = MyPattern.matcher(strEmailAddress);
            if(EmailMatcher.matches()) {
                toEmailAddressesSet.add(strEmailAddress);
            } 
        }
        System.debug(toEmailAddressesSet);
        List<String> toEmailAddresses = new List<String>(toEmailAddressesSet);
        // Send an EMail to IT admin and KM Product Owner for Batch failure.
        if(toEmailAddresses != null && toEmailAddresses.Size() > 0) {
            List<OrgWideEmailAddress> owemails = [select Id from OrgWideEmailAddress where Address =: 'no-reply-consumercare@philips.com' LIMIT 1];
            Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
            message.toAddresses = toEmailAddresses;
            if(!owemails.isEmpty()) {
                message.setOrgWideEmailAddressId(owemails[0].id);
            }
            message.subject = 'Notification - Article Export Batch failed';
            String messageBody = '<html><body>This to inform you that your Article export batch failed and the error is as follows:-<br/><br/>"' + errorMessage +'"<br/><br/>Thanks.<br/><br/></body></html>';
            message.setHtmlBody(messageBody);
            Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage> {message};
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
        }

    }
}