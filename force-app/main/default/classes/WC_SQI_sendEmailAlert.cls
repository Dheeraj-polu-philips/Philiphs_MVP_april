/*===================================================================================
* Class :           WC_SQI_sendEmailAlert 
* Author :          LTIMindtree
* Version :         1.0
* Description :     Used to send the notification
* Created Date :    11-Mar-2025
* Iteration :       1 
* Date Modified            Modified By             Description of the update
__________________________________________________________________________________
  17 July 2025			LTIMindtree			Email will send to the email addresses set in the field
											on claimer account .
											Updated the email templates and set some attribute for emails
==================================================================================*/
/**
* @description : This class is used to send the email to SC or call center support agent
*/
public without Sharing class WC_SQI_sendEmailAlert {
    /**
* @description  sendEmails
* @param emailRequest
*/ 
    @InvocableMethod(label='Send Email' description ='Send Email to service center or back liner')
    public static void sendEmails(List<EmailRequest> emailRequests){
        String templateId;
        Id relatedRecordId;
        String commEmails;
        List<String> toAddress;
        for (EmailRequest emailWrap:emailRequests){
            templateId=emailWrap.templateId;
            relatedRecordId=emailWrap.relatedRecordId;
            toAddress =new List<String>(emailWrap.toAddress);
            commEmails = emailWrap.commEmails;
        }
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        if(commEmails != null){
            List<String> toAddressEmailsList = commEmails.split(',');
            emails=prepareEmails(toAddressEmailsList,relatedRecordId,templateId);
        }else{
            emails=prepareEmails(toAddress,relatedRecordId,templateId);
        }
        if(!emails.isEmpty()){
            try{
                Messaging.sendEmail(emails);
            }catch(Exception ex){
                WC_PrintDebugLogs.printMessage('Failed--'+ex.getMessage());
            }
        }
    }
    /**
* @description  prepareEmails : Prepare the emails
* @param toAddressEmailsList
* @param relatedRecordId
* @param templateId
* @param List<Messaging.SingleEmailMessage>
*/ 
    public static  List<Messaging.SingleEmailMessage> prepareEmails(List<String> toAddressEmailsList,Id relatedRecordId,Id templateId ){
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        Set<String> processedEmails = new Set<String>();
        WC_Safety_Quality_Information__c  sqi=[Select id,name,Consumer_Name__c,WC_Case_Number_Text__c,Type__c,Service_Center__r.name,Destination_Address__c 
        from WC_Safety_Quality_Information__c  where id=:relatedRecordId];
        EmailTemplate et = [SELECT Id,Subject,Body FROM EmailTemplate WHERE  Id =:templateId];
        for(String emailAddr : toAddressEmailsList){
                if(!processedEmails.contains(emailAddr)){
                    Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                    email.setToAddresses(new List<String>{emailAddr});
                    email.setTemplateId(templateId);
                    //String link = 'https://philipsb2c--b2cpartial.sandbox.my.site.com/philipsclaims/s/wc-safety-quality-information/' + sqi.id;Community_URL
                    String link = System.Label.WCMS_Community+'wc-safety-quality-information/' + sqi.id;
                    et.Body = et.Body.replace('{!SQIName}','<a href="' + link + '">' + sqi.Name + '</a>');
                    et.Body = (et.Body).replace('{!ServiceCenter}',sqi.Service_Center__r.name);
                    et.Body = (et.Body).replace('{!SQIConsumerName}',sqi.Consumer_Name__c);
                    et.Body = (et.Body).replace('{!SQICaseNumber}',sqi.WC_Case_Number_Text__c);
                    et.Body = (et.Body).replace('{!SQIType}',sqi.Type__c);
                    et.Body = (et.Body).replace('{!header}',System.Label.WC_Email_Header);
            		et.Body = (et.Body).replace('{!footer}',System.Label.WC_Email_Footer);
                    if(sqi.Destination_Address__c!=null){
                        et.Body = (et.Body).replace('{!SQIDestination}',sqi.Destination_Address__c);
                    }
                    email.setHtmlBody(et.Body);
                    email.setSubject(et.Subject);
                    email.setSaveAsActivity(true);
                    email.setUseSignature(true);
                    if(relatedRecordId != null){
                        email.setWhatId(relatedRecordId);
                    }
                    emails.add(email);
                    processedEmails.add(emailAddr);
                }
            }
        return emails;
    }
    /**
* @description  EmailRequest wrapper class
*/
    public class EmailRequest {
        @InvocableVariable(label='To Address' required=false)
        public List<String> toAddress;
        
        @InvocableVariable(label='Email Template ID' required=true)
        public Id templateId;
        
        @InvocableVariable(label='Related Record Id' required=false)
        public Id relatedRecordId;
        
        @InvocableVariable(label='Communication Emails' required=false)
        public String commEmails;
    }
}