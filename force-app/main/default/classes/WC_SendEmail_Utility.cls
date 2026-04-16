public without sharing class WC_SendEmail_Utility {
    @InvocableMethod(label = 'sendEmailWC')
    public static void sendMail(List<InputVariables> inputVariables) {
        
        String emailTempName='';
        Id caseId;
        Id claimId;
        Boolean hasAttachment;
       	EmailTemplate et;
        WC_Country_Config__mdt  countryConfig = new WC_Country_Config__mdt();
        for (InputVariables input:inputVariables){
            emailTempName=input.emailTempName;
            caseId=input.caseId;
            claimId = input.claimId;
            hasAttachment = input.hasAttachment;
        }
        if(String.IsBlank(emailTempName)){
            return;
        }
        WC_Claim__c claimObj = new WC_Claim__c();
        try { 
            claimObj =[Select id,WC_Consumer_Name__c,WC_Your_Reference__c,WC_Product_Model__r.Name,WC_Exchange_by_Product__r.Name,
                       WC_Dealer_Sold_To_Identification__r.WC_Email__c,WC_Dealer_Sold_To_Identification__r.Name,WC_Dealer_Ship_To_Identification__c,
                       WC_Dealer_Sold_To_Identification__c,WC_Dealer_Ship_To_Identification__r.Name,WC_Dealer_Ship_To_Identification__r.WC_Email__c,
                       WC_Quantity__c,WC_FOC_Tracking_URL__c,WC_RIW_Tracking_URL__c,WC_FOC_Delivery_Date__c,WC_FOC_Carrier_Name__c,WC_Shipment_Inbound_Carrier_Name__c,
                       WC_Claim_Rejection_reason__c,WC_Shipment_Actual_Delivery_Date__c,WC_FOC_Order_Number__c,WC_RIW_Order_Number__c,
                       WC_Dealer_Ship_To_Identification__r.WC_Home_Address__Street__s,WC_FOC_Requested_Delivery_Date__c,CreatedBy.Profile.Name,
                       WC_Dealer_Ship_To_Identification__r.WC_Home_Address__StateCode__s,WC_Dealer_Ship_To_Identification__r.WC_Home_Address__CountryCode__s,
                       WC_Dealer_Ship_To_Identification__r.WC_Home_Address__PostalCode__s,WC_Credit_Billing_Number__c,WC_FOC_Actual_Delivery_Date__c,
                       WC_Credit_Order_Number__c,WC_Credit_Order_Date__c,WC_FOC_Order_Date__c,WC_Case__r.CaseNumber,WC_Claim_Country__c,
                       WC_Dealer_Ship_To_Identification__r.WC_Home_Address__c, WC_ShipLabel_Date__c,Owner.Email from WC_Claim__c where Id =:claimId];
            
            if(!string.isBlank(claimObj.WC_Claim_Country__c)){
                countryConfig=[Select Id,WC_SD_Email__c,WC_Country_ISO_Code__c,WC_SD_Phone_No__c
                               from WC_Country_Config__mdt 
                               where WC_Country_ISO_Code__c =:claimObj.WC_Claim_Country__c];
            }
            
            string shipToEmail = claimObj.WC_Dealer_Ship_To_Identification__r.WC_Email__c;
            string soldToEmail = claimObj.WC_Dealer_Sold_To_Identification__r.WC_Email__c;
            String toAddress = shipToEmail != null ? shipToEmail : soldToEmail;
            if(claimObj.CreatedBy.Profile.Name != 'System Administrator' && (emailTempName =='WC_Send_Email_On_Rejection' || emailTempName =='WC_Send_Email_On_Rejection_FR')){
                 toAddress = claimObj.Owner.Email;
            }
            String homeAddress = claimObj.WC_Dealer_Ship_To_Identification__r.WC_Home_Address__Street__s +' '+ claimObj.WC_Dealer_Ship_To_Identification__r.WC_Home_Address__StateCode__s+
                ' '+claimObj.WC_Dealer_Ship_To_Identification__r.WC_Home_Address__CountryCode__s +' '+ claimObj.WC_Dealer_Ship_To_Identification__r.WC_Home_Address__PostalCode__s;
            
            
            OrgWideEmailAddress addressFrom = [SELECT Id, Address,DisplayName FROM OrgWideEmailAddress WHERE DisplayName = :System.Label.WC_OrgWideEmailAddress LIMIT 1];
            if(!string.isBlank(emailTempName)){
                et = [SELECT Id,Subject,Body FROM EmailTemplate WHERE DeveloperName =:emailTempName]; 
            }
            List<string> toAddressList = new List<string>();
            toAddressList.add(toAddress);
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            if(et != null){
            mail.setTemplateId(et.Id);
            mail.setToAddresses(toAddressList);
            mail.setSubject(et.Subject);
            et.Body = (et.Body).replace('{!claimCustomer}',claimObj.WC_Dealer_Ship_To_Identification__r.Name != null ? claimObj.WC_Dealer_Ship_To_Identification__r.Name : '');
            et.Body = (et.Body).replace('{!YourReference}', claimObj.WC_Your_Reference__c != null || claimObj.WC_Case__r.CaseNumber != null ?
                                        claimObj.WC_Your_Reference__c +'/'+claimObj.WC_Case__r.CaseNumber : '');
            et.Body = (et.Body).replace('{!ClaimedProductModel}', claimObj.WC_Product_Model__r.Name != null ?claimObj.WC_Product_Model__r.Name : '');
            et.Body = (et.Body).replace('{!ExchangebyProduct}', claimObj.WC_Exchange_by_Product__r.Name != null ? claimObj.WC_Exchange_by_Product__r.Name : '');
            et.Body = (et.Body).replace('{!Quantity}','1');
            et.Body = (et.Body).replace('{!orderCreationDate}',claimObj.WC_FOC_Order_Date__c != null ? string.valueOf(claimObj.WC_FOC_Order_Date__c) :'');
            et.Body = (et.Body).replace('{!reqDeliveryDate}',claimObj.WC_FOC_Requested_Delivery_Date__c !=null ? string.valueOf(claimObj.WC_FOC_Requested_Delivery_Date__c) : '');
            et.Body = (et.Body).replace('{!shipToAddress}',homeAddress !=null ? homeAddress : '');
            et.Body = (et.Body).replace('{!FOCTrackingURL}',claimObj.WC_FOC_Tracking_URL__c != null ? claimObj.WC_FOC_Tracking_URL__c : '');
            et.Body = (et.Body).replace('{!ShipmentTrackingURL}',claimObj.WC_RIW_Tracking_URL__c != null ?claimObj.WC_RIW_Tracking_URL__c : '');
            et.Body = (et.Body).replace('{!LogisticianDeliveryDate}',claimObj.WC_FOC_Actual_Delivery_Date__c != null ? string.valueOf(claimObj.WC_FOC_Actual_Delivery_Date__c) : '');
            et.Body = (et.Body).replace('{!FOCCarrierName}',claimObj.WC_FOC_Carrier_Name__c != null ? claimObj.WC_FOC_Carrier_Name__c : '');
            et.Body = (et.Body).replace('{!ShipmentInboundCarrierName}',claimObj.WC_Shipment_Inbound_Carrier_Name__c != null ? claimObj.WC_Shipment_Inbound_Carrier_Name__c : '');
            et.Body = (et.Body).replace('{!RejectionReasonEnteredByReviewer}',claimObj.WC_Claim_Rejection_reason__c != null ? claimObj.WC_Claim_Rejection_reason__c : '');
            et.Body = (et.Body).replace('{!ShipmentActualDeliveryDate}',claimObj.WC_Shipment_Actual_Delivery_Date__c != null ? string.valueOf(claimObj.WC_Shipment_Actual_Delivery_Date__c):'');
            et.Body = (et.Body).replace('{!FOCOrderNumber}',claimObj.WC_FOC_Order_Number__c != null ? claimObj.WC_FOC_Order_Number__c :'');
            et.Body = (et.Body).replace('{!RIWOrderNumber}',claimObj.WC_RIW_Order_Number__c != null ? claimObj.WC_RIW_Order_Number__c : '');
            et.Body = (et.Body).replace('{!CreditOrderNumber}',claimObj.WC_Credit_Order_Number__c  != null ? claimObj.WC_Credit_Order_Number__c : '');
            et.Body = (et.Body).replace('{!CreditBillingNumber}',claimObj.WC_Credit_Billing_Number__c  != null ? claimObj.WC_Credit_Billing_Number__c : '');
            et.Body = (et.Body).replace('{!CreditOrderDate}',claimObj.WC_Credit_Order_Date__c  != null ? string.valueOf(claimObj.WC_Credit_Order_Date__c) : '');
            et.Body = (et.Body).replace('{!ServiceDeskEmail}',countryConfig.WC_SD_Email__c  != null ? countryConfig.WC_SD_Email__c : '');
            et.Body = (et.Body).replace('{!ServiceDeskPhoneNumber}',countryConfig.WC_SD_Phone_No__c  != null ? countryConfig.WC_SD_Phone_No__c : '');
            et.Body = (et.Body).replace('{!header}',System.Label.WC_Email_Header);
            et.Body = (et.Body).replace('{!footer}',System.Label.WC_Email_Footer);
            et.Body = (et.Body).replace('{!ShipmentCreatedDate}',claimObj.WC_ShipLabel_Date__c != null ? string.valueOf(claimObj.WC_ShipLabel_Date__c) :'');
            
            mail.setHtmlBody(et.Body);
            }
            if (!string.isBlank(String.valueOf(caseId))){
                mail.setWhatId(caseId);
            }
            
            mail.setSaveAsActivity(true);
            mail.setUseSignature(false);
            mail.setOrgWideEmailAddressId(addressFrom.Id);
            List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
            allmsg.add(mail);
            if(hasAttachment){
                List<ContentDocumentLink> contentDocLink = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :claimId LIMIT 1];
                if (contentDocLink.size() >0) {
                    List<ContentVersion> contentVersion = [SELECT VersionData, Title 
                                                           FROM ContentVersion 
                                                           WHERE ContentDocumentId = :contentDocLink[0].ContentDocumentId 
                                                           ORDER BY CreatedDate DESC 
                                                           LIMIT 1];
                    
                    if (contentVersion.size() >0) {
                        Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
                        attachment.setBody(contentVersion[0].VersionData); 
                        attachment.setFileName(contentVersion[0].Title + '.pdf');
                        mail.setFileAttachments(new Messaging.EmailFileAttachment[] { attachment });
                    }
                }
            }
            if(!String.isBlank(toAddress) && !string.isBlank(String.valueOf(caseId))){
                Messaging.sendEmail(allmsg,false);
            }
            return;
        } catch (Exception ex) {
            WC_ErrorLoggerClass.ErrorLog log=new WC_ErrorLoggerClass.ErrorLog();
            log.appName='WCMS';
            log.direction='';
            log.errorDescription='Error in WC_SendEmail_Utility - ' + ex.getMessage();
            log.errorStatus='New';
            log.externalSystem='';
            log.internalId=claimObj.Id;
            log.messageBody=ex.getCause()+' - Line Number : '+ex.getLineNumber()+' - Stack Trace '+ex.getStackTraceString();
            log.opType='Send Email';
            WC_ErrorLoggerClass.addErrorLog(Log);
        }
    }
    
    public class InputVariables{
        @InvocableVariable
        public Id caseId;
        @InvocableVariable
        public Id claimId;
        @InvocableVariable
        public String emailTempName;       
        @InvocableVariable
        public Boolean hasAttachment;       
    }
}