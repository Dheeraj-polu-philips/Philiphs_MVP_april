public class B2C_CaseEscalation_AutoEmail {
    
    @invocablemethod(label='Send Escalation Mail')
    public static void sendMails(List<id> listIds){
        Set<id> isSet = new Set<id>();
        for(id i : listIds)
        {
            isSet.add(i);
            
        }
        System.debug('isSet'+isSet);
        
        List<Case_Escalation__c> escList = [Select id,ASC_WorkShop_Name__c,Case_Type__c,Reason_of_Escalation_by_CC__c,Record_URL__c,Customer_Name__c,ASC_Region__c,ASC_Branch__c,ASC_Name__c,Customer_Email__c,Customer_Phone__c,
                                            Product_Number__c,Service_Request_Number__r.CaseNumber,Description_of_the_Escalation__c,Source_of_Escalation__c,
                                            Escalation_To__c,Warranty_Status__c,Name,Case_Contact__c  from Case_Escalation__c where id in :isSet];
        System.debug('escList'+escList);
        Messaging.SingleEmailMessage[] emailMessageList = new Messaging.SingleEmailMessage[]{};
            OrgWideEmailAddress owemail = [select Id,DisplayName, Address from OrgWideEmailAddress where Address =: label.CaseEscalationEmailAddress];
        for(Case_Escalation__c c:escList)   
        {
            
            //Set receipient emails
            System.debug('ASC Wrkshp name'+c.ASC_Workshop_Name__c);
            B2C_ASC_List__c ascDetail = B2C_ASC_List__c.getInstance(c.ASC_WorkShop_Name__c);
            String ascEmail = ascDetail.ASC_Email__c;System.debug('ascEmail-->'+ascEmail);
            String cscEmail = ascDetail.CSC_Email__c;System.debug('cscEmail-->'+cscEmail);
            String cscEmail1 = ascDetail.CSC_Email_1__c;System.debug('cscEmail1-->'+cscEmail1);
            String cscEmail2 = ascDetail.CSC_Email_2__c;System.debug('cscEmail2-->'+cscEmail2);
            String BSHemail = ascDetail.BSH_Email__c;System.debug('BSHemail-->'+BSHemail);
            String RCCMEmail = ascDetail.RCCM_Email__c;System.debug('RCCMEmail-->'+RCCMEmail);
            
            
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            
            email.setWhatId(c.Id);
            
            List<String> tomail = new list<String>();
            List<String> ccmail = new list<String>();
            
            if (c.Escalation_To__c=='BSH' && BSHemail!=null && BSHemail!='')
            {
                tomail.add(BSHemail);	
                if (cscEmail!='' && cscEmail!=null)
                {
                    ccmail.add(cscEmail);
                }
                if(cscEmail1!='' && cscEmail1!=null) { 
                    ccmail.add(cscEmail1);
                }
                if(cscEmail2!='' && cscEmail2!=null)
                {
                    ccmail.add(cscEmail2);
                }
                if(ascEmail!='' && ascEmail!=null)
                {
                    ccmail.add(ascEmail);
                }
                if(RCCMEmail!='' && RCCMEmail!=null)
                {
                    ccmail.add(RCCMEmail);
                }
            }
            
            if (c.Escalation_To__c=='ASC' && ascEmail!='' && ascEmail!=null)
            {
                tomail.add(ascEmail);
                
                if (cscEmail!='' && cscEmail!=null)
                {
                    ccmail.add(cscEmail);
                }
                if(cscEmail1!='' && cscEmail1!=null) { 
                    ccmail.add(cscEmail1);
                }
                if(cscEmail2!='' && cscEmail2!=null)
                {
                    ccmail.add(cscEmail2);
                }
                if(BSHemail!='' && BSHemail!=null)
                {
                    ccmail.add(BSHemail);
                }
                if(RCCMEmail!='' && RCCMEmail!=null)
                {
                    ccmail.add(RCCMEmail);
                }
                
            }
            
            if (c.Escalation_To__c=='CSE' && cscEmail!='' && cscEmail!=null)
            {
                tomail.add(cscEmail);
                if(cscEmail1!='' && cscEmail1!=null ) { 
                    tomail.add(cscEmail1);
                }
                if(cscEmail2!='' && cscEmail2!=null)
                {
                    tomail.add(cscEmail2);
                }
                if(ascEmail!='' && ascEmail!=null)
                {
                    ccmail.add(ascEmail);
                }
                if(BSHEmail!='' && BSHEmail!=null)
                {
                    ccmail.add(BSHEmail);
                }
                if(RCCMEmail!='' && RCCMEmail!=null)
                {
                    ccmail.add(RCCMEmail);
                }
            }
            
            if (c.Escalation_To__c=='RCCM' && RCCMEmail!='' && RCCMEmail!=null)
            {
                tomail.add(RCCMEmail);
                if (cscEmail!='' && cscEmail!=null)
                {
                    ccmail.add(cscEmail);
                }
                if(cscEmail1!='' && cscEmail1!=null) { 
                    ccmail.add(cscEmail1);
                }
                if(cscEmail2!='' && cscEmail2!=null)
                {
                    ccmail.add(cscEmail2);
                }
                if(ascEmail!='' && ascEmail!=null)
                {
                    ccmail.add(ascEmail);
                }
                if( BSHemail!='' && BSHemail!=null)
                {
                    
                    ccmail.add(BSHemail);
                }
            }
            
            if(tomail.size()>0)
            {
                email.setToAddresses(tomail);
            }
            if(ccmail.size()>0)
            {
                ccmail.add(label.EscalationCCEmailAddress);
                email.setCcAddresses(ccmail);
            }
            else {
                ccmail.add(label.EscalationCCEmailAddress);
                email.setCcAddresses(ccmail);
            }
            email.setOrgWideEmailAddressId(owemail.id);
            email.setSubject(c.Case_Type__c+' : '+c.Customer_Name__c+' - '+c.Name);
            String genericBody = '<html lang="en"><body><header></header>Dear Service Partner,<br><br>A new '+ c.Case_Type__c+' has been created with the details as below :<br>Region - '+c.ASC_Region__c+'<br>Branch - '+c.ASC_Branch__c+'<br>ASC Name - '+c.ASC_WorkShop_Name__c+'<br>Customer Name - '+c.Customer_Name__c+'<br>Customer Email - '+c.Customer_Email__c+'<br>Customer phone - '+c.Customer_Phone__c+'<br>Product Number - '+c.Product_Number__c+'<br>Service Request Number - '+c.Service_Request_Number__r.CaseNumber+'<br>Description of the Escalation - '+c.Description_of_the_Escalation__c+'<br>Source of Escalation - '+c.Source_of_Escalation__c+'<br>Reason of Escalation by CC - '+c.Reason_of_Escalation_by_CC__c+'<br>Escalation To - '+c.Escalation_To__c+'<br>Warranty Status - '+c.Warranty_Status__c+'<br><br>To view/update the Case escalation '+c.Record_URL__c+'. (update/view can be done by Call center Executive)<br>With kind regards,<br>Consumer Desk</body></html>';
            String safetyBody = '<html lang="en"><body><header></header>Dear Service Partner,<br><br>A new Safety Compaint has been created with the details as below :<br>Region - '+c.ASC_Region__c+'<br>Branch - '+c.ASC_Branch__c+'<br>ASC Name - '+c.ASC_WorkShop_Name__c+'<br>Customer Name - '+c.Customer_Name__c+'<br>Customer Email - '+c.Customer_Email__c+'<br>Customer phone - '+c.Customer_Phone__c+'<br>Product Number - '+c.Product_Number__c+'<br>Service Request Number - '+c.Service_Request_Number__r.CaseNumber+'<br>Description of the Escalation - '+c.Description_of_the_Escalation__c+'<br>Source of Escalation - '+c.Source_of_Escalation__c+'<br>Reason of Escalation by CC - '+c.Reason_of_Escalation_by_CC__c+'<br>Escalation To - '+c.Escalation_To__c+'<br>Warranty Status - '+c.Warranty_Status__c+'<br><br>To view/update the Case escalation '+c.Record_URL__c+'. (update/view can be done by Call center Executive)<br>With kind regards,<br>Consumer Desk</body></html>';
            
            //set the body of email
            if(c.Case_Type__c =='Fresh Complaint' || c.Case_Type__c=='No Call back to Consumer' || c.Case_Type__c=='AVENT CARE' || c.Case_Type__c=='Mail Channel Escalation' || c.Case_Type__c=='Escalated by Call Center')
            {  
                email.setHtmlBody(genericBody);
                
            }
            
            else if(c.Case_Type__c=='Safety Case')
            {
                email.setHtmlBody(safetyBody);        
                
            }
            
            else
            {
                email.setHtmlBody(genericBody); 
            }
            
            //end of email template
            email.setUseSignature(false);
            email.setSaveAsActivity(false);
            emailMessageList.add(email);
        }
        try{
            List<Messaging.SendEmailResult> results = Messaging.sendEmail(emailMessageList); 
            System.debug('results'+results);
        }
        catch(Exception e){
            System.debug('error+'+e.getmessage());
        }
        
    }
}