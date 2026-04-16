/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   28-Jun-2018
* Description   :   Class to Send PDF file as an attachment after live chat ends and need transcript is checked
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Vishal          28-Jun-2018       Created  
*****************************************************************************************/
//Class to send pdf file
global inherited sharing class B2C_LiveChatPdfConverter_XC
{
    //method to send pdf file as an attachment from Java script button which 
    //is available in Live chat transcript object
    public List<LiveChatTranscript> bodycontents {get;set;}
    
    webservice static boolean sendPdf(Id livechatId) {
        
        List<String> emailTo = new List<String>();
        String caseNum;
        String caseCountry;
        Boolean emailisSuccess = false;
        for(LiveChatTranscript lct :[Select caseId,case.caseCustomEmail__c,case.CaseNumber, case.Country__c 
                                     from LiveChatTranscript where id=:livechatId and Status = 'Completed'])
        {
            if(lct.CaseId <> null)
            {
                emailTo.add(lct.case.caseCustomEmail__c);
                caseNum = lct.case.CaseNumber;
                caseCountry = lct.case.Country__c;
            }
        }
        if(caseNum == null && caseCountry == null && emailTo.isEmpty())
        {
            return emailisSuccess;
        }
        else
        {
           PageReference pdf = Page.B2C_LiveChatPdfConverter_VF_XC;
        // add parent id to the parameters for standardcontroller
        pdf.getParameters().put('id',livechatId);
        
        // the contents of the attachment from the pdf
        Blob body;
        
        try {
            // returns the output of the page as a PDF
            body = pdf.getContent();      
        } catch (VisualforceException e) {
            body = Blob.valueOf('Some Text');
        }
        
        if(!emailTo.isEmpty())
        {
            Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
            attach.setContentType('application/pdf');
            attach.setFileName('ChatTranscript_'+caseNum+'.pdf');
            attach.setInline(false);
            attach.Body = body;
            
            Map<String,B2C_OmniChan_Countries_Map__c> countryCodes = B2C_OmniChan_Countries_Map__c.getAll();
            List<EmailTemplate> templateId = new List<EmailTemplate>(); // US-2738257 converted to list to handle the exception
            templateId = [Select id from EmailTemplate where name =: countryCodes.get(caseCountry).Email_Template_Name_XC__c ];
            if(! templateId.isEmpty()){
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setUseSignature(false);
            mail.setToAddresses(emailTo);
            
            Id orgEmailId = [SELECT Id FROM OrgWideEmailAddress WHERE DisplayName =: label.Omni_Channel_Org_Address].id;
            if(!string.isEmpty(orgEmailId))
            {
                mail.setOrgWideEmailAddressId(orgEmailId);
            }
            
            mail.setSubject('Live Chat Transcript : '+'ChatTranscript_'+caseNum);
            mail.setTemplateID(templateId[0].Id);
            mail.setFileAttachments(new Messaging.EmailFileAttachment[] { attach }); 
            
            // Send the email
            try{
                Messaging.SendEmailResult[] result = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
                
            }catch(Exception e){
                emailisSuccess = false;
            }
            }
        }
        return emailisSuccess; 
        }
        
        
    }
    
    
    //Method to send pdf file as an attachment from the 
    //Process builder, when consumer is selected the need transcript option 
    //while initiating chat from pre chat window
    
    @InvocableMethod(label='Send PDF' description='Send PDF document as an attachment from Live chat Transcript')
    public static void sendPdfProcessBuilder(List<Id> livechatId)
    {
        sendPdfProcessBuilder1(livechatId);
    }
    @future(callout=true)
   	 public static void sendPdfProcessBuilder1(List<Id> livechatId) {
                  
        List<String> emailTo = new List<String>();
        String caseNum;
        String Bodychat;
        String caseCountry;
        String caseId;
       	List<LiveChatTranscript> lct = new List<LiveChatTranscript>(); 
        List<EmailTemplate> templateId = new List<EmailTemplate>(); // US-2738257 converted to list to handle the exception
        try{
        lct = [Select Id,EmailSent__c,case.caseCustomEmail__c,caseId,case.CaseNumber,Body,case.Country__c,case.Account.PersonEmail,case.D2B_Case_Category__c,case.Account.LastName 
                from LiveChatTranscript where id=:livechatId and Status ='Completed' limit 1];
        if(!lct.isEmpty() && lct[0].caseId != NULL){
            emailTo.add(lct[0].case.caseCustomEmail__c);
            caseNum = lct[0].case.CaseNumber;
            Bodychat = lct[0].Body;
            caseId = lct[0].caseId;
            caseCountry = lct[0].case.Country__c;
            
        PageReference pdf = Page.B2C_LiveChatPdf;
        // add parent id to the parameters for standardcontroller
        pdf.getParameters().put('id',lct[0].Id); 
        // the contents of the attachment from the pdf
        Blob body;
        body = pdf.getContent();
		//blank transcript body size 789
        //added pdf body size logic US2330735
        if(!emailTo.isEmpty() && body != NULL && body.size() > 800)
        {
            Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
            attach.setContentType('application/pdf');
            attach.setFileName('ChatTranscript_'+caseNum+'.pdf');
            attach.setInline(false);
            attach.Body = body;
           
            Map<String,B2C_OmniChan_Countries_Map__c> countryCodes = B2C_OmniChan_Countries_Map__c.getAll();
            Map<String,D2B_OmniChan_Countries_Map__c> countryCodesD2B = D2B_OmniChan_Countries_Map__c.getAll();
            if(lct[0].case.D2B_Case_Category__c == null && countryCodes.get(caseCountry) != NULL && countryCodes.get(caseCountry).Email_Template_Name_XC__c != NULL) {
                templateId = [Select id, HtmlValue, Subject, Body from EmailTemplate where 
                              name =: countryCodes.get(caseCountry).Email_Template_Name_XC__c ];
            }
            else if(countryCodes.get(caseCountry) != NULL && countryCodesD2B.get(caseCountry).Email_Template_Name_XC__c != NULL) {
                templateId = [Select id, HtmlValue, Subject, Body from EmailTemplate where 
                              name =: countryCodesD2B.get(caseCountry).Email_Template_Name_XC__c ];                    
            }     
            String htmlValue = '';
            // US-2738257 Empty check
            if(! templateId.isEmpty()){
           	if(templateId[0].HtmlValue!=null && lct[0].case.Account.LastName != NULL){
            htmlValue = templateId[0].HtmlValue.replace('{!Account.LastName}',lct[0].case.Account.LastName);
            }else if(lct[0].case.Account.LastName != NULL){
            htmlValue = templateId[0].Body.replace('{!Account.LastName}',lct[0].case.Account.LastName);
            }
            //New Code for Chat Trasnscript Issue adding Created Date filter in Where clause
                List<contact> contct = new List<contact>(); 
                if(Test.isRunningTest()){
                  contct = [SELECT CreatedDate,Email,Id FROM Contact WHERE Email != null LIMIT 1];
               }else{
                   //optimise the code as a part of US-2596080
                   contct = [SELECT CreatedDate,Email,Id FROM Contact WHERE Email IN: emailTo LIMIT 1]; 
                   if(contct.isEmpty())
                       contct = [SELECT CreatedDate,Email,Id FROM Contact WHERE Email != null And CreatedDate = LAST_WEEK LIMIT 1];    
               }
                  
            // Added EmailSent check to reduce the recursion as a part of US-2596080
            if(!contct.isEmpty()){
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setUseSignature(false);
            
            Id orgEmailId = [SELECT Id FROM OrgWideEmailAddress WHERE DisplayName =: label.Omni_Channel_Org_Address].id;
            
            if(!string.isEmpty(orgEmailId) && orgEmailId != NULL)
            {
                mail.setOrgWideEmailAddressId(orgEmailId);
            }
            
            mail.setToAddresses(emailTo);
            mail.setTemplateID(templateId[0].Id); 
            
            mail.setFileAttachments(new Messaging.EmailFileAttachment[] { attach }); 
            mail.setWhatId(caseId);
            mail.setTargetObjectId(contct[0].Id);
            mail.setTreatTargetObjectAsRecipient(false);
                Messaging.SendEmailResult[] result = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
                if(result[0].isSuccess())
                {
                    LiveChatTranscript Ltran = new LiveChatTranscript();
                    Ltran.id = livechatId[0];
                    Ltran.EmailSent__c = true;
                    update Ltran;
                }
             }
        	}
          }
        }
        }catch(Exception e){
            Error_Log__c errLogRec = new Error_Log__c(Source__c = 'B2C_LiveChatPdfConverter_XC class Error', Message_Body__c = 'Errors List', Error_Status__c = 'New', Error_Description__c = e.getMessage()+' '+e.getStackTraceString());
            insert errLogRec;
        }
   }
}