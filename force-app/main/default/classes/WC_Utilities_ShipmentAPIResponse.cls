public without sharing class WC_Utilities_ShipmentAPIResponse {
    public static string encodingScheme = 'UTF-8';

    public static void createAttachment(String base64, String trackingNumber, WC_Claim__c claimToUpdate) {
        try{
            System.debug('## claimToUpdate==> '+claimToUpdate);
            WC_Country_Config__mdt  countryConfig = new WC_Country_Config__mdt();
            if(!string.isBlank(claimToUpdate.WC_Claim_Country__c)){
                 countryConfig=[Select Id,WC_SD_Email__c,WC_Country_ISO_Code__c,WC_SD_Phone_No__c
                                                       from WC_Country_Config__mdt 
                                                       where WC_Country_ISO_Code__c =:claimToUpdate.WC_Claim_Country__c];
            }
            String carrierName = 'FedEx';
            String fileTitle = 'Return_label '+ claimToUpdate.WC_Case__r.CaseNumber;
            String customerName = claimToUpdate.WC_Dealer_Ship_To_Identification__r.WC_Email__c != null ?
                claimToUpdate.WC_Dealer_Ship_To_Identification__r.Name : claimToUpdate.WC_Dealer_Sold_To_Identification__r.Name;
            String customerEmail = claimToUpdate.WC_Dealer_Ship_To_Identification__r.WC_Email__c != null ?
                claimToUpdate.WC_Dealer_Ship_To_Identification__r.WC_Email__c : claimToUpdate.WC_Dealer_Sold_To_Identification__r.WC_Email__c;
            ContentVersion contentVersion = new ContentVersion();
            contentVersion.Title = fileTitle; 
            contentVersion.PathOnClient = fileTitle + '.pdf'; 
            contentVersion.VersionData = EncodingUtil.base64Decode(base64); 
            contentVersion.IsMajorVersion = true; 
            
            if (claimToUpdate.Id != null) {
                contentVersion.FirstPublishLocationId = claimToUpdate.Id; 
            }

            insert contentVersion;
            ContentDocumentLink contentDocLink = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :claimToUpdate.Id LIMIT 1];

            claimToUpdate.WC_Shipment_Label_Tracking__c = trackingNumber;
            claimToUpdate.WC_Shipment_Inbound_Carrier_Name__c = carrierName;
            claimToUpdate.WC_Interim_Status__c  = WC_ConstantHelper.shipmentStatus;
            claimToUpdate.WC_ShipLabel_Date__c  = System.today();


            if (claimToUpdate.Id != null) {
                try{
                    update claimToUpdate;
                }
                catch(Exception ex){
                    WC_ErrorLoggerClass.createErrorLog('WCMS','','WC_Utilities_ShipmentAPIResponse',ex,'',claimToUpdate.Id,'Shipment');
           
                }
            }
           WC_claim__c c=[select id,WC_Shipment_Inbound_Carrier_Name__c,WC_Case__r.Id,WC_Dealer_Sold_To_Identification__r.WC_Language__c,
                     WC_Your_Reference__c,WC_Product_Model__r.Name,WC_Case__r.CaseNumber,
                     WC_Dealer_Sold_To_Identification__r.Name,WC_Exchange_by_Product__r.Name,
                     WC_Dealer_Ship_To_Identification__r.Name,WC_RIW_Tracking_URL__c,wc_ClaimType__c
                     from WC_claim__c where id=:claimToUpdate.Id];
            
            if(customerEmail != null && c.WC_Dealer_Sold_To_Identification__r.WC_Language__c !=null){
                System.debug('inside customerEmail ==>' +customerEmail);
                List<WC_Email_Template_Configuration_Setting__mdt> emailTemplateRecord = [SELECT Id,WC_Status__c, WC_Template_Name__c, WC_Country__c 
                                                                                            FROM WC_Email_Template_Configuration_Setting__mdt 
                                                                                            WHERE WC_Status__c  =: c.wc_ClaimType__c AND 
                                                                                            WC_Country__c =:c.WC_Dealer_Sold_To_Identification__r.WC_Language__c LIMIT 1];
                System.debug('## emailTemplateRecord==> '+emailTemplateRecord);
                if(emailTemplateRecord.size() > 0){
                    
                    String emailTemplateName = emailTemplateRecord[0].WC_Template_Name__c;
                    System.debug('inside customerEmail emailTemplateName==>' +emailTemplateName);
                    EmailTemplate emailTemplateId = [SELECT Id, Name, Subject, Body FROM EmailTemplate WHERE Name = :emailTemplateName LIMIT 1];
                    String orgWideName = System.label.WC_OrgWideEmailAddress;
                    OrgWideEmailAddress addressFrom = [SELECT Id, Address,DisplayName FROM OrgWideEmailAddress WHERE DisplayName = :orgWideName LIMIT 1];
                    
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    if(emailTemplateId != null && addressFrom != null){

                        
                        emailTemplateId.Body = (emailTemplateId.Body).replace('{!ClaimCustomer}', customerName);
                        emailTemplateId.Body = (emailTemplateId.Body).replace('{!LogisticianName}', carrierName );
                        emailTemplateId.Body = (emailTemplateId.Body).replace('{!YourReference}', c.WC_Your_Reference__c != null || c.WC_Case__r.CaseNumber !=null ? 
                        c.WC_Your_Reference__c +'/'+c.WC_Case__r.CaseNumber : '');
                        emailTemplateId.Body = (emailTemplateId.Body).replace('{!ClaimedProductModel}', c.WC_Product_Model__r.Name != null ? c.WC_Product_Model__r.Name : '');
                        emailTemplateId.Body = (emailTemplateId.Body).replace('{!ExchangebyProduct}', c.WC_Exchange_by_Product__r.Name != null ? c.WC_Exchange_by_Product__r.Name : '');
                        emailTemplateId.Body = (emailTemplateId.Body).replace('{!TrackingNumberwithhyperlink}', c.WC_RIW_Tracking_URL__c!= null ? c.WC_RIW_Tracking_URL__c : '');
                        emailTemplateId.Body = (emailTemplateId.Body).replace('{!ServiceDeskEmail}',countryConfig.WC_SD_Email__c  != null ? countryConfig.WC_SD_Email__c : '');
                        emailTemplateId.Body = (emailTemplateId.Body).replace('{!ServiceDeskPhoneNumber}',countryConfig.WC_SD_Phone_No__c  != null ? countryConfig.WC_SD_Phone_No__c : '');
                        emailTemplateId.Body = (emailTemplateId.Body).replace('{!header}',System.Label.WC_Email_Header);
                        emailTemplateId.Body = (emailTemplateId.Body).replace('{!footer}',System.Label.WC_Email_Footer);
            
                        mail.setToAddresses(new String[] { customerEmail });
                        if(c.WC_Case__r.Id != null){
                            mail.setWhatId(c.WC_Case__r.Id);
                        }   
                        mail.setSubject(emailTemplateId.Subject);
                        mail.setHtmlBody(emailTemplateId.Body);
                        mail.setBccSender(false);
                        mail.setUseSignature(false);
                        mail.setSaveAsActivity(true); 
                        mail.setOrgWideEmailAddressId(addressFrom.Id);
                        
                        if (contentDocLink != null) {
                            Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
                            attachment.setBody(EncodingUtil.base64Decode(base64));
                            attachment.setFileName(fileTitle + '.pdf');
                            mail.setFileAttachments(new Messaging.EmailFileAttachment[] { attachment });
                        }
                        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
                    
                    }
                }
              
            }

        }catch(Exception ex){
            WC_ErrorLoggerClass.createErrorLog('WCMS','','WC_Utilities_ShipmentAPIResponse',ex,'',claimToUpdate.Id,'Email Template');
        }
        
    }

    
    
}