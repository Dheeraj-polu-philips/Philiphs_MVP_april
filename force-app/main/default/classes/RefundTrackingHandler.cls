/*Created Date: 1/07/2023
  Created By: Saheli Pal
  Description: handler class for the refund trigger. 
  Last Modified By Mehaboob Arshiya - 5th JAN 2026 - US4045103:PIL:ATHR Apex P1 US -17 - Avoid using Approval class methods, Email sending, 
																						async scheduling or queueing within loops.
*/

public without sharing class RefundTrackingHandler {
	
    /*consumer received the email once PT refund submitted by agent in XC*/
    public static void sendEmail(list<Refund_Tracking__c> refundTrackingList) {
        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address =: Label.B2C_OC_noReply];
        EmailTemplate emailTemplate = [Select Id,Subject,Description,HtmlValue,DeveloperName,Body from EmailTemplate where DeveloperName ='refundProcessFirstEmail'];
        
        List<String> emailList = new List<String>();
        for (Refund_Tracking__c refundTracking : refundTrackingList) {
            emailList.add(refundTracking.email__c);
        }
        List<Contact> contactList = [select id,email from Contact where email IN :emailList limit 1];
        Map<String, String> emailIdContactIdMap = new Map<String,String>();
        for (Contact contact : contactList) {
            emailIdContactIdMap.put(contact.email, contact.Id);
        }
        
        List<Messaging.SingleEmailMessage> lstSingleEmailMessage = new List<Messaging.SingleEmailMessage>();
        for (Refund_Tracking__c refundTracking : refundTrackingList) {
            if (refundTracking.Email__c != null) {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.toAddresses = new String[] {refundTracking.Email__c};
                mail.setTemplateID(emailTemplate.Id); 
				mail.setOrgWideEmailAddressId(owea.get(0).Id);
                mail.setWhatId(refundTracking.Id);
                mail.setTargetObjectId(emailIdContactIdMap.get(refundTracking.email__c));
                String htmlBody = emailTemplate.HtmlValue;
    			htmlBody = htmlBody.replace('{!Refund_Tracking__c.Name}', +refundTracking.Name);
                lstSingleEmailMessage.add(mail);                 
            }
        }
        if(!lstSingleEmailMessage.isEmpty()){
            Messaging.SendEmailResult[] results = Messaging.sendEmail(lstSingleEmailMessage);
            if (results[0].success) {
                System.debug('The email was sent successfully.');
            } else {
                System.debug('The email failed to send: '+ results[0].errors[0].message);
            }
        }
        
    } 
    
    /*consumer received the email once RPA BOT sends closed refund status*/
    public static void sendRefundClosedConfirmation(list<Refund_Tracking__c> refundTrackingList) {
        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address =: Label.B2C_OC_noReply];
        EmailTemplate emailTemplate = [Select Id,Subject,Description,HtmlValue,DeveloperName,Body from EmailTemplate where DeveloperName ='refundProcessClosedEmail'];
        
        List<String> emailList = new List<String>();
        for (Refund_Tracking__c refundTracking : refundTrackingList) {
            emailList.add(refundTracking.email__c);
        }
        List<Contact> contactList = [select id,email from Contact where email IN :emailList limit 1];
        Map<String, String> emailIdContactIdMap = new Map<String,String>();
        for (Contact contact : contactList) {
            emailIdContactIdMap.put(contact.email, contact.Id);
        }
        
        List<Messaging.SingleEmailMessage> messages = new List<Messaging.SingleEmailMessage> ();
        for (Refund_Tracking__c refundTracking : refundTrackingList) {
            if (refundTracking.status__c == 'closed') {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.toAddresses = new String[] {refundTracking.Email__c};
                mail.setTemplateID(emailTemplate.Id); 
				mail.setOrgWideEmailAddressId(owea.get(0).Id);
                mail.setWhatId(refundTracking.Id);
                mail.setTargetObjectId(emailIdContactIdMap.get(refundTracking.email__c));
                String htmlBody = emailTemplate.HtmlValue;
                messages.add(mail);
            }
            break;
        }
        
        If(!messages.isEmpty()){
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
            if (results[0].success) {
                System.debug('The email was sent successfully.');
            } else {
                System.debug('The email failed to send: '+ results[0].errors[0].message);
            }
        }
        
    }
}