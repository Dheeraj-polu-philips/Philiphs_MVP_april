public class B2C_SendEmailTemplateController {
    @AuraEnabled 
    public static void sendEmailMethod(String recordId ,String ToAddress, String ccAddress, String SubjectString ,String bodystring,String templateId ){
       
        string EscalationName = '';
        String EscalationOwnerName = '' ;
        String EscalationType ='';
        string Region ='';
        string Branch ='';
        string AscName='';
        string customerEmail='';
        string customerphone='';
        string prodcutnumber='';
        string casenumber='';
        string source='';
        string escalationTo='';
        string warrantryStatus=''; 
        string Description=''; 
        string recID=''; 
        string recordURL='';

        System.debug('templateid'+templateId);

        Case_Escalation__c conid = [select id,Service_Request_Number__r.ContactId from Case_Escalation__c where id = :recordId];
        system.System.debug('contact id-->'+conid.Service_Request_Number__r.ContactId);
        
        list<EmailTemplate> em = new list<EmailTemplate>();
        em = [SELECT Id,Subject,Body,HtmlValue,BrandTemplateId From EmailTemplate where id =: templateId limit 1];

        System.debug('em-->'+em);

    

        if(recordId != null ){ 
            Case_Escalation__c EscalationObj = [select id,name,Record_URL__c,Source_of_Escalation__c,Customer_Name__c,Description_of_the_Escalation__c,Customer_Email__c,Case_Type__c,Customer_Phone__c,Region__c,Branch__c,ASC_Name__c,Service_Request_Number__r.CaseNumber,Product_Number__c,Escalation_To__c,Warranty_Status__c from Case_Escalation__c where Id =: recordId];
            EscalationName = EscalationObj.Name;
            EscalationType =EscalationObj.Case_Type__c;
            if(EscalationObj.Customer_Name__c != null){
                EscalationOwnerName = String.ValueOf(EscalationObj.Customer_Name__c);    
            }
            if(EscalationObj.Region__c != null){
                Region = String.ValueOf(EscalationObj.Region__c);    
            }
			if(EscalationObj.Branch__c != null){
                Branch = String.ValueOf(EscalationObj.Branch__c);    
            }
				if(EscalationObj.ASC_Name__c != null){
                AscName = String.ValueOf(EscalationObj.ASC_Name__c);    
            }
				if(EscalationObj.Customer_Email__c != null){
                customerEmail = String.ValueOf(EscalationObj.Customer_Email__c);    
            } 
				if(EscalationObj.Customer_Phone__c != null){
                customerphone = String.ValueOf(EscalationObj.Customer_Phone__c);    
            }
				if(EscalationObj.Service_Request_Number__c != null){
                casenumber = String.ValueOf(EscalationObj.Service_Request_Number__r.CaseNumber);    
            }
				if(EscalationObj.Product_Number__c != null){
                prodcutnumber = String.ValueOf(EscalationObj.Product_Number__c);    
            }
			
				if(EscalationObj.Escalation_To__c != null){
                EscalationTo = String.ValueOf(EscalationObj.Escalation_To__c);    
            }
			if(EscalationObj.Warranty_Status__c != null){
                warrantryStatus = String.ValueOf(EscalationObj.Warranty_Status__c);    
            }
            if(EscalationObj.Source_of_Escalation__c != null){
                source = String.ValueOf(EscalationObj.Source_of_Escalation__c);    
            }
            if(EscalationObj.Description_of_the_Escalation__c != null){
                Description = String.ValueOf(EscalationObj.Description_of_the_Escalation__c);    
            }
            if(EscalationObj.Id != null){
                recID = String.ValueOf(EscalationObj.Id);    
            }
            if(EscalationObj.Record_URL__c != null){
                recordURL = String.ValueOf(EscalationObj.Record_URL__c);    
            }
        }

        List<EmailMessage> emailmessageList =  new List<EmailMessage>();
        emailmessageList = [select id, Subject,TextBody from emailmessage where EmailTemplateId =: templateId order By createddate desc limit 1];
        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address =: label.CaseEscalationEmailAddress];
        
      
    List<Messaging.SingleEmailMessage> mails =  new List<Messaging.SingleEmailMessage>(); 
    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

    
    //String[] toAddresses = new String[] {ToAddress}; 
    String[] ccAddresses = new String[] {ccAddress};
    if ( owea != null && owea.size() > 0 ) {
        mail.setOrgWideEmailAddressId(owea.get(0).Id);
    }
    mail.setBccSender(true);
    if(ToAddress != null && ToAddress!='')
    {
    list<string> emailList = new list<string>();
    emailList = ToAddress.split(',');
    mail.setToAddresses(emailList);
    }

    
    if(ccAddress != null && ccAddress !='')
    {
        list<string> ccList = new list<string>();
        ccList = ccAddress.split(',');
        ccList.add(label.EscalationCCEmailAddress);
        mail.setccAddresses(ccList);
    }else {
        list<string> ccList1 = new list<string>();
        ccList1.add(label.EscalationCCEmailAddress);
        mail.setccAddresses(ccList1);
    }
    //mail.setSenderDisplayName('Case Escalation'); 
    mail.setSubject(SubjectString);
    string htmlReplace = '' ;
		if(bodystring != null && bodystring != ''){
            System.debug('bodystring--->'+bodystring);
			htmlReplace = bodystring; 
        
		if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.Name}')){
			htmlReplace = htmlReplace.replace('{!Case_Escalation__c.Name}',EscalationName)+'<br/>'; 
		}
		if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.Customer_Name__c}')){
			htmlReplace = htmlReplace.replace('{!Case_Escalation__c.Customer_Name__c}',EscalationOwnerName)+'<br/>'; 
		}
        if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.Case_Type__c}')){
            htmlReplace = htmlReplace.replace('{!Case_Escalation__c.Case_Type__c}',EscalationType)+'<br/>'; 
        }
        if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.Region__c}')){
            htmlReplace = htmlReplace.replace('{!Case_Escalation__c.Region__c}',Region)+'<br/>'; 
        }
        if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.Branch__c}')){
            htmlReplace = htmlReplace.replace('{!Case_Escalation__c.Branch__c}',Branch)+'<br/>'; 
        }
        if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.ASC_Name__c}')){
            htmlReplace = htmlReplace.replace('{!Case_Escalation__c.ASC_Name__c}',AscName)+'<br/>'; 
        }
        if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.Customer_Email__c}')){
            htmlReplace = htmlReplace.replace('{!Case_Escalation__c.Customer_Email__c}',customerEmail)+'<br/>'; 
        }
        if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.Customer_Phone__c}')){
            htmlReplace = htmlReplace.replace('{!Case_Escalation__c.Customer_Phone__c}',customerphone)+'<br/>'; 
        }
        if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.Service_Request_Number__c}')){
            htmlReplace = htmlReplace.replace('{!Case_Escalation__c.Service_Request_Number__c}',casenumber)+'<br/>'; 
        }
        if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.Product_Number__c}')){
            htmlReplace = htmlReplace.replace('{!Case_Escalation__c.Product_Number__c}',prodcutnumber)+'<br/>'; 
        }
        if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.Escalation_To__c}')){
            htmlReplace = htmlReplace.replace('{!Case_Escalation__c.Escalation_To__c}',EscalationTo)+'<br/>'; 
        }
        if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.Warranty_Status__c}')){
            htmlReplace = htmlReplace.replace('{!Case_Escalation__c.Warranty_Status__c}',warrantryStatus)+'<br/>'; 
        }
        if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.Source_of_Escalation__c}')){
            htmlReplace = htmlReplace.replace('{!Case_Escalation__c.Source_of_Escalation__c}',source)+'<br/>'; 
        }
        if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.Description_of_the_Escalation__c}')){
            htmlReplace = htmlReplace.replace('{!Case_Escalation__c.Description_of_the_Escalation__c}',Description)+'<br/>'; 
        }
        if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.Id}')){
            htmlReplace = htmlReplace.replace('{!Case_Escalation__c.Id}',recID)+'<br/>'; 
        }
        if(htmlReplace != null &&  htmlReplace.containsIgnoreCase('{!Case_Escalation__c.Record_URL__c}')){
            htmlReplace = htmlReplace.replace('{!Case_Escalation__c.Record_URL__c}',recordURL)+'<br/>'; 
        }
    }
    System.debug(htmlReplace);
    bodystring=htmlReplace;
    mail.setHtmlBody(bodystring);
    mail.setSaveAsActivity(false); 
    mail.setTreatTargetObjectAsRecipient(false);
    mail.setTreatBodiesAsTemplate(false);
    //mail.setTemplateId(em.get(0).id);
    mails.add(mail);
    
    //Messaging.sendEmail(mails);

    try{
        List<Messaging.SendEmailResult> results = Messaging.sendEmail(mails); 
        System.debug('results'+results);
    }
    catch(Exception e){
        System.debug('error+'+e.getmessage());
    }


    }

    @AuraEnabled
    public static list<emailTemplateWrapper> getEmailTempaltes(){
        list<emailTemplateWrapper> emailTemplateWrapperlist = new list<emailTemplateWrapper>();
        map<String,emailTemplateWrapper> folderIdVsTemplateMap = new map<String,emailTemplateWrapper>();
        Folder folderObj = new folder();
        folderObj= [SELECT Id,Name FROM Folder where DeveloperName = 'B2C_Case_Escalation' limit 1];
        for(sobject emailtemp : [ SELECT Id, FolderId, HtmlValue, FolderName, isActive, body,Name,subject,BrandTemplateId FROM EmailTemplate where isActive= true and FolderId =: folderObj.Id ]){ 
            if( folderIdVsTemplateMap.containskey( String.valueof(emailtemp.get('FolderId'))) ){
                EmailTemplates template = new EmailTemplates();
                template.emailTemplateId = String.valueOf(emailtemp.get('Id'));
                template.emailTemplatename = String.valueOf(emailtemp.get('Name'));
                template.emailbody = (emailtemp.get('HtmlValue') != null ? String.valueOf(emailtemp.get('HtmlValue')) : '' );
                template.emailSubject = String.valueOf(emailtemp.get('subject'));
                folderIdVsTemplateMap.get( String.valueof(emailtemp.get('FolderId')) ).emailtemplatelist.add( template );
                
            }else{
                emailTemplateWrapper tempWrap = new emailTemplateWrapper();
                tempWrap.folderId = String.valueOf(emailtemp.get('FolderId'));
                tempWrap.folderName = String.valueOf(emailtemp.get('FolderName'));
                
                emailTemplates template = new emailTemplates();
                template.emailTemplateId = String.valueOf(emailtemp.get('Id'));
                template.emailTemplatename = String.valueOf(emailtemp.get('Name'));
                template.emailbody = (emailtemp.get('HtmlValue') != null ? String.valueOf(emailtemp.get('HtmlValue')) : '' );
                template.emailSubject = String.valueOf(emailtemp.get('subject'));
                tempWrap.emailtemplatelist = new list<emailTemplates>{ template };
                folderIdVsTemplateMap.put( String.valueof(emailtemp.get('FolderId'))  , tempWrap );
            }   
        }
        
        if( !folderIdVsTemplateMap.isEmpty() ){
            emailTemplateWrapperlist.addAll( folderIdVsTemplateMap.values() );
            
            return emailTemplateWrapperlist;
        }
        return null;
    }
    
    public class emailTemplateWrapper{
        
        @AuraEnabled 
        public String folderName{get;set;}
        
        @AuraEnabled 
        public String folderId{get;set;}
        
        @AuraEnabled
        public list<emailTemplates> emailtemplatelist{get;set;}
        
    }
    
    public class emailTemplates{
        
        @AuraEnabled 
        public String emailTemplateId{get;set;}
        
        @AuraEnabled 
        public String emailbody{get;set;}
        
        @AuraEnabled
        public String emailSubject {get;set;}
        
        @AuraEnabled 
        public String emailTemplatename{get;set;}
    }  

    @AuraEnabled
    public static Case_Escalation__c getEscRec(String recordId){
        Case_Escalation__c EscObj = new Case_Escalation__c();
        EscObj = [select id,name,Customer_Email__c from Case_Escalation__c where id=: recordId Limit 1];
        return EscObj;
        
    }

    
}