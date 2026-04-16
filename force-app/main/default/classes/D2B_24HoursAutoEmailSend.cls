/**
*Classname :       D2B_24HoursAutoEmailSend 
*Description :     This class is written to send emails to cases created From D2B Account 
*Author:           Rohit Saraogi

*Date Modified              Modified By             Description of the update
**/
public class D2B_24HoursAutoEmailSend {
    @InvocableMethod
    public static void IdentifyScenarios(List<String> IDList){
        system.debug('IDList' +IDList);
        System.Debug(LoggingLevel.Info,'some text');
        if(!IDList.isEmpty())
        {
            system.debug('IDList' +IDList);
            map<String,String> countryDataMap = new map<String,string>();
            List<case> CaseList = [Select Language__c,Id,Status,AccountId,ContactEmail,ContactId from Case where id =:IDList[0] ];
            system.debug('CaseList' +CaseList); system.debug('CaseList[0].Status' +CaseList[0].Status);
           if(CaseList[0].Status == 'New' || CaseList[0].Status == 'Escalated' || CaseList[0].Status == 'In Progress') {
           system.debug('CaseList[0].Status' +CaseList[0].Status);
               if(CaseList[0].Language__c != null)
            {
               LanguageVsEmailTemplateName__mdt[] mappingRecords = LanguageVsEmailTemplateName__mdt.getAll().Values();
                system.debug('MappingRecords' +mappingRecords);
                for(LanguageVsEmailTemplateName__mdt cet : mappingRecords)
                {
                    countryDataMap.put(cet.Language__c ,cet.EmailTemplateDeveloperName__c);
                }
                String TemplateName = countryDataMap.get(CaseList[0].Language__c);
                if(templateName != null && CaseList[0].ContactEmail != null)
                {
                    sendEmailOverCriteriaSatisfaction(CaseList[0].Id,CaseList[0].ContactId,CaseList[0].AccountId,TemplateName,CaseList[0].ContactEmail);
                }
            }    Else{
                 String TemplateName = countryDataMap.get(Label.HybrisEnglishEmailDefault);
                 if(templateName != null && CaseList[0].ContactEmail != null)
                {
                    sendEmailOverCriteriaSatisfaction(CaseList[0].Id,CaseList[0].ContactId,CaseList[0].AccountId,TemplateName,CaseList[0].ContactEmail);
                }
                
            }
          }
        }
    }

    
    
    public static void sendEmailOverCriteriaSatisfaction(String CaseId,String ContactId, String AccountId, String TemplateName, String SenderEmail){
        system.debug('CaseId: '+ CaseId);
        system.debug('ContactId: '+ ContactId);
        system.debug('AccountId: '+ AccountId);
        system.debug('TemplateName: '+ TemplateName);
        system.debug('SenderEmail: '+ SenderEmail);
        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address =: Label.B2C_D2B24hrsEAddress];//Get the Sender address Id
        Messaging.SingleEmailMessage message = new  Messaging.SingleEmailMessage();
        message.setTargetObjectId(ContactId); 
        message.setOrgWideEmailAddressId(owea.get(0).Id);//Sender Address
        //message.setSenderDisplayName(Label.B2C_D2B24hrsEAddress); 
        message.setReplyTo(Label.B2C_D2B24hrsEAddress);
        message.setUseSignature(false); 
        message.setBccSender(false); 
        message.setSaveAsActivity(true); 
        EmailTemplate emailTemplate = [Select Id,Subject,Description,HtmlValue,DeveloperName,Body from EmailTemplate where name =:TemplateName];
        message.setTemplateID(emailTemplate.Id); 
        message.setWhatId(CaseId); //This is important for the merge fields in template to work
        message.toAddresses = new String[] {SenderEmail};
        Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage> {message};
        Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
        
        if (results[0].success) 
        {
            System.debug('The email was sent successfully.');
        } else {
            System.debug('The email failed to send: ' +  results[0].errors[0].message);
        }
    }     
}