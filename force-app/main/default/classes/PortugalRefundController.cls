/*Created Date: 1/07/2023
  Created By: Saheli Pal
  Description: Controller class for the lwc component portugalRefundComponent. 
*/
public without sharing class PortugalRefundController {

    public static boolean isEmailVerified = false;
    public static boolean isOTPVerified = false;
    public static boolean isAccountInfoSubmitted =false;
    
    @AuraEnabled
    public static boolean emailVerification(String emailId, String serialNo) {
        if (emailId != '' && serialNo != '') {
            try {
                List<Refund_Tracking__c> refundTrackingList = [select id, name, email__c from Refund_Tracking__c where name=:serialNo and email__c=:emailId];
                if (refundTrackingList.size() > 0) {
                    system.debug('email matches');
                    isEmailVerified = true;
                    generateOTP(serialNo);
                }
            } catch (exception ex) {
                system.debug('exception--'+ex.getMessage()+ex.getStackTraceString()+ex.getLineNumber());
            }
        }
        return isEmailVerified;
    }
    
    public static void generateOTP(String serialNo) {
        Integer len = 4;
        String str = string.valueof(Math.abs(Crypto.getRandomLong()));
        String randomNumber = str.substring(0, len);
        List<Refund_Tracking__c> rtList = new List<Refund_Tracking__c>();
        if (randomNumber != '' && serialNo != '') {
            List<Refund_Tracking__c> refundtrackingList = [select id, email__c, OTP__c from Refund_Tracking__c where name =: serialNo];
            for (Refund_Tracking__c rt: refundtrackingList) {
                rt.OTP__c = randomNumber;
                rt.auto_delete_OTP__c = true;
                rtList.add(rt);
            }
            update rtList;
            
            OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address =: Label.B2C_OC_noReply];
            EmailTemplate emailTemplate = [Select Id,Subject,Description,HtmlValue,DeveloperName,Body from EmailTemplate where DeveloperName ='refundProcessOTP'];
            List<Refund_Tracking__c> refundList = [select id, email__c, OTP__c, Name from Refund_Tracking__c where name =: serialNo];
            
            List<String> emailList = new List<String>();
            for (Refund_Tracking__c refundTracking : refundList) {
                emailList.add(refundTracking.email__c);
            }
            List<Contact> contactList = [select id,email from Contact where email IN :emailList limit 1];
            Map<String, String> emailIdContactIdMap = new Map<String,String>();
            for (Contact contact : contactList) {
                emailIdContactIdMap.put(contact.email, contact.Id);
            }
            
            for (Refund_Tracking__c refundTracking : refundList) {
                if (refundTracking.Email__c != '') {
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    mail.toAddresses = new String[] {refundTracking.Email__c};
                    mail.setTemplateID(emailTemplate.Id); 
                    mail.setOrgWideEmailAddressId(owea.get(0).Id);
                    mail.setWhatId(refundTracking.Id);
                    mail.setTargetObjectId(emailIdContactIdMap.get(refundTracking.email__c));
                    String htmlBody = emailTemplate.HtmlValue;
                    htmlBody = htmlBody.replace('{!OTP}',+refundTracking.OTP__c);
                    Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage> {mail};
                    Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
                    if (results[0].success) {
                        System.debug('The email was sent successfully.');
                    } else {
                        System.debug('The email failed to send: '+ results[0].errors[0].message);
                    }
                }
            }
        }
    }
    
    @AuraEnabled
    public static boolean otpVerification(String otp, String serialNo) {
        List<Refund_Tracking__c> refundTrackingList = [select id, name, email__c, otp__c, Document_Number__c, Product__c from Refund_Tracking__c where name=:serialNo and otp__c=: otp];
        if (refundTrackingList.size() > 0) {
            isOTPVerified = true;
        }
        return isOTPVerified;
    }
    
    @AuraEnabled
    public static boolean isLinkExpired(String serialNo) {
        isAccountInfoSubmitted = [select id, Is_Submitted__c from Refund_Tracking__c where name=:serialNo].Is_Submitted__c;
        return isAccountInfoSubmitted;
    }
    
    @AuraEnabled
    public static boolean insertIBAN(String IBAN, String serialNo) {
        List<Refund_Tracking__c> updateIBANList = new List<Refund_Tracking__c>();
        try {
            if (IBAN != '' && IBAN != null) {
                IBAN = IBAN.deleteWhitespace();
                List<Refund_Tracking__c> refundTrackingList = [select id, name, email__c from Refund_Tracking__c where name=:serialNo];
                if (refundTrackingList.size() > 0) {
                    for (Refund_Tracking__c rt : refundTrackingList) {
                        rt.IBAN__C = IBAN;
                        rt.IBANaccountNo__c = IBAN.subString(12, 23);
                        rt.IBANcountry__c = IBAN.subString(0, 2);
                        rt.Bank_Key__c = IBAN.subString(8, 16);
                        rt.Is_Submitted__c = true;
                        updateIBANList.add(rt);
                    }
                    update updateIBANList;
                } 
            }
        } catch(Exception ex) {
            system.debug('IBAN exception--'+ex.getMessage()+ex.getStackTraceString()+ex.getLineNumber());
        }
        
        String updatedIBAN = [select id, iban__c from Refund_Tracking__c where name=:serialNo].iban__c;
        if (updatedIBAN != '' && updatedIBAN != null) {
            sentEmailToRPA(serialNo);
            sentAcknowledgementEmailToCustomer(serialNo);
            return true;
        }
        else {
            return false;
        }
    }
     
    public static void sentEmailToRPA(String serialNo) {
        List<Refund_Tracking__c> refundTrackingData = [select id, Name, Email__c, IBAN__c, Refund_Amount__c,ConsumerName__c, ConsumerHomeStreet__c, ConsumerHomeCity__c, ConsumerHomePO__c,
                                                       Case__c, ProductMAGCode__c, ConsumerHomeCountryCode__c, IBANaccountNo__c, IBANcountry__c from Refund_Tracking__c where name=:serialNo];
        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address =: Label.B2C_OC_noReply];
        EmailTemplate emailTemplate = [Select Id,Subject,Description,HtmlValue,DeveloperName,Body from EmailTemplate where DeveloperName ='refundProcessEmailToRPABot'];
		//------------------
		Date dToday = Date.today();
        String dateStr = Date.today().format();
        DateTime dt = DateTime.newInstance(dToday.month(),dToday.day(),dToday.year());
        String dateStr1 = dt.format('MM/dd/yyyy');
        id conid;
        List<Contact> conList = [select id, Email from Contact where Email = 'donotreply@test.com'];
        if (conList.isEmpty()) {
            Contact con = new Contact();
            con.FirstName = 'donot';
            con.LastName = 'reply';
            con.Email = 'donotreply@test.com';
            conList.add(con);
            insert conList;
            conid = conList[0].id;
        }
        if (!conList.isEmpty()) {
            conid = conList[0].id;   
        }
		//------------------
        List<String> emailList = new List<String>();
        for (Refund_Tracking__c refundTracking : refundTrackingData) {
            emailList.add(refundTracking.email__c);
        }
        List<Contact> contactList = [select id,email from Contact where email IN :emailList limit 1];
        Map<String, String> emailIdContactIdMap = new Map<String,String>();
        for (Contact contact : contactList) {
            emailIdContactIdMap.put(contact.email, contact.Id);
        }
        
        for (Refund_Tracking__c refundTracking : refundTrackingData) {
            if (refundTracking.Email__c != '') {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                String body = emailTemplate.HtmlValue;
				body = body.replace('!Refund_Tracking__c.Invoice_Date__c',dateStr1);
                mail.toAddresses = new String[] {Label.RPAemail};
                mail.setTemplateID(emailTemplate.Id); 
                mail.setOrgWideEmailAddressId(owea.get(0).Id);
                mail.setWhatId(refundTracking.Id);
                mail.setTargetObjectId(conid);
                Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage> {mail};
                Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
                if (results[0].success) {
                    System.debug('The email was sent successfully.');
                } else {
                    System.debug('The email failed to send: '+ results[0].errors[0].message);
                }
            }
        }
    }
    
    public static void sentAcknowledgementEmailToCustomer(String serialNo) {
        List<Refund_Tracking__c> refundTrackingData = [select id, Name, email__c from Refund_Tracking__c where name=:serialNo];

        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address =: Label.B2C_OC_noReply];
        EmailTemplate emailTemplate = [Select Id,Subject,Description,HtmlValue,DeveloperName,Body from EmailTemplate where name ='refundAcknowledgement'];

        List<String> emailList = new List<String>();
        for (Refund_Tracking__c refundTracking : refundTrackingData) {
            emailList.add(refundTracking.email__c);
        }
        List<Contact> contactList = [select id,email from Contact where email IN :emailList limit 1];
        Map<String, String> emailIdContactIdMap = new Map<String,String>();
        for (Contact contact : contactList) {
            emailIdContactIdMap.put(contact.email, contact.Id);
        }
        
        for (Refund_Tracking__c refundTracking : refundTrackingData) {
            if (refundTracking.Email__c != '') {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.toAddresses = new String[] {refundTracking.Email__c};
                mail.setTemplateID(emailTemplate.Id); 
                mail.setOrgWideEmailAddressId(owea.get(0).Id);
                mail.setWhatId(refundTracking.Id);
                mail.setTargetObjectId(emailIdContactIdMap.get(refundTracking.email__c));
                Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage> {mail};
                Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
                if (results[0].success) {
                    System.debug('The email was sent successfully.');
                } else {
                    System.debug('The email failed to send: '+ results[0].errors[0].message);
                }
            }
        }
    }
    
    class customerInfo {
        @AuraEnabled
        public decimal refundAmount {get;set;}
        @AuraEnabled
        public String product {get;set;}       
    }
    
    @AuraEnabled
    public static customerInfo getProductAndRefundInfo (String serialNo) {
        customerInfo csInfo = new customerInfo();
        List<Refund_Tracking__c> refundList = [select id, name, ProductName__c, Refund_Amount__c from Refund_Tracking__c where name=:serialNo];
        for (Refund_Tracking__c refundData : refundList) {
            csInfo.refundAmount = refundData.Refund_Amount__c;
            csInfo.product =  refundData.ProductName__c;   
        }
        return csInfo;
    }
}