/**
@Classname:		B2C_KM_Non_US_ArticleExportBatch
@Description:	This batch class is written to generate XML for non US master articles.
@Author:		Nithin Vemula

**/
global class B2C_KM_Non_US_ArticleExportBatch implements Schedulable,Database.Batchable<sObject>,Database.AllowsCallouts,Database.Stateful{
    
    global List<KnowledgeArticle> listKM = new List<KnowledgeArticle>();
    //fetching label for laguage codes
    
    global List<KnowledgeArticle> start(Database.BatchableContext bc) 
    {
        String countries = Label.B2C_KM_Article_Import_Country;
        //fetching label for laguage codes
        List<String> countryCodeList = new List<String>();
        for(String str :countries.split(',')){
            countryCodeList.add(str.trim());
        }
        B2C_KM_DateTime__c dateTimeVal = new B2C_KM_DateTime__c ();
        dateTimeVal = [Select Id, Name, B2C_KM_Non_US_Batch_Time__c from B2C_KM_DateTime__c limit 1]; 
        
        listKM = [Select Id from KnowledgeArticle where MasterLanguage IN :countryCodeList AND LastPublishedDate >=:dateTimeVal.B2C_KM_Non_US_Batch_Time__c];
        return listKM;
        
    }
    //Batch Scheduler Execute Method
    global void execute(SchedulableContext sc)
    {
        B2C_KM_Non_US_ArticleExportBatch batchInstance = new B2C_KM_Non_US_ArticleExportBatch();
        database.executebatch(batchInstance,Integer.valueOf(Label.B2C_KM_XML_Generation_Batch_Size));
    }
    //Execute method 
    global void execute(Database.BatchableContext bc, List<KnowledgeArticle> scope) 
    {
        
        if(scope.size()>0 && !scope.IsEmpty())
        {
            try {
                Set<Id> kmIds = new Set<Id>();
                for(KnowledgeArticle km : scope){
                    kmIds.add(km.Id);
                }
                B2C_KM_ArticleImportXMLGeneration xmlGeneration = new B2C_KM_ArticleImportXMLGeneration();
                xmlGeneration.kmArticleXMLGeneration(kmIds);
            } catch(Exception e) {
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
    global void finish(Database.BatchableContext bc) 
    {
        AsyncApexJob asyncApexJob  = [SELECT Id, Status, NumberOfErrors,ExtendedStatus, JobItemsProcessed,TotalJobItems, CreatedBy.Email,CreatedDate FROM AsyncApexJob WHERE Id =:BC.getJobId()];
        B2C_KM_DateTime__c updateTime = new B2C_KM_DateTime__c();
        updateTime = [Select Id, Name, B2C_KM_Non_US_Batch_Time__c from B2C_KM_DateTime__c limit 1];
        updateTime.B2C_KM_Non_US_Batch_Time__c = asyncApexJob.CreatedDate;
        if(asyncApexJob.NumberOfErrors > 0 || Test.isRunningTest()) {
                sendEmail(asyncApexJob.ExtendedStatus);
        }
        try {
            update updateTime;
        } catch(Exception e) {
            system.debug('Exception:'+e.getMessage());
        }
        
        
    }
    
    global void sendEmail(String errorMessage) {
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
                Pattern myPattern = Pattern.compile(emailRegex);
                Matcher emailMatcher = myPattern.matcher(strEmailAddress);
                if(emailMatcher.matches()) {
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
                message.subject = 'Notification - B2C_KM_Non_US_ArticleExportBatch failed';
                String messageBody = '<html><body>This to inform you that your B2C_KM_Non_US_ArticleExportBatch failed and the error is as follows:-<br/><br/>"' + errorMessage;
                messageBody+= '"<br/><br/>Thanks.<br/><br/></body></html>';
                message.setHtmlBody(messageBody);
                Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage> {message};
               	Messaging.sendEmail(messages);
            }
            
        }
    
    
}