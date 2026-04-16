public class B2C_ContentDocumentLinkHandler {
    
    public static void sendCaseEscFiles(List<ContentDocumentLink> docLink)
    {
        System.debug('docLink'+docLink);
        Set<id> caseEscID = new Set<id>();
        Map<id,Set<id>> fileTosend = new Map<id,Set<id>>();
        for(ContentDocumentLink d : docLink)
        {
            caseEscID.add(d.LinkedEntityId);
            if(fileTosend.containsKey(d.LinkedEntityId))
            {
                Set<id> newDoc = new Set<id>();
                newDoc = fileTosend.get(d.LinkedEntityId);
                newDoc.add(d.ContentDocumentId);
                fileTosend.put(d.LinkedEntityId, newDoc);
            }
            else
            {
                Set<id> newDoc = new Set<id>();
                newDoc.add(d.ContentDocumentId);
                fileTosend.put(d.LinkedEntityId,newDoc);
            }  
        }
        List<Case_Escalation__c> caseEscList = [select id,Service_Request_Number__r.Workshop__r.Name,Escalation_To__c,Case_Type__c,Customer_Name__c,Branch__c,ASC_Name__c,Name from Case_Escalation__c where id in:caseEscID];
        Map<id,List<Case_Escalation__c>> caseEscMap = new Map<id,List<Case_Escalation__c>>();
        for(Case_Escalation__c d : caseEscList)
        {
            if(caseEscMap.containsKey(d.id))
            {
                List<Case_Escalation__c> newEsc = new List<Case_Escalation__c>();
                newEsc = caseEscMap.get(d.id);
                newEsc.add(d);
                caseEscMap.put(d.id, newEsc);
            }
            else
            {
                List<Case_Escalation__c> newEsc = new List<Case_Escalation__c>();
                newEsc.add(d);
                caseEscMap.put(d.id,newEsc);
            }    
        }
        Map<id,set<id>> escConMap = new Map<id,set<id>>();
        
        Messaging.SingleEmailMessage[] emailMessageList = new Messaging.SingleEmailMessage[]{};
            OrgWideEmailAddress owemail = [select Id,DisplayName, Address from OrgWideEmailAddress where Address =: label.CaseEscalationEmailAddress];
        for(Case_Escalation__c c : caseEscList)
        {
            if(c.Service_Request_Number__r.Workshop__c!=null)
            {
                System.debug('fileTosend'+fileTosend.get(c.id));
                List<Messaging.EmailFileAttachment> attachList = B2C_ContentDocumentLinkHandler.prepareAttachments(fileTosend.get(c.id));
                
                //Set receipients emails for managers
                //Set receipient emails for asc,csc
                System.debug('Asc name'+c.ASC_Name__c);
                B2C_ASC_List__c ascDetail = B2C_ASC_List__c.getInstance(c.Service_Request_Number__r.Workshop__r.Name);
                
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
                    if(cscEmail1!='' && cscEmail1!=null) { 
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
                
                
                
                system.debug('TOSize--->'+tomail.size());
                system.debug('CCSize--->'+ccmail.size());
                system.debug('tomail--->'+tomail);
                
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
                email.setSubject(c.Case_Type__c+' : '+c.Customer_Name__c+' - '+c.Name);
                email.setUseSignature(false);
                email.saveAsActivity = false;
                //email.setTargetObjectId('0037Z00001AvN7cQAF');
                email.setPlainTextBody('Please find attached documents with reference to the Escalation');
                email.setOrgWideEmailAddressId(owemail.id);
                email.setFileAttachments(attachList);
                emailMessageList.add(email);
            }
        }
        
        try{
            List<Messaging.SendEmailResult> results = Messaging.sendEmail(emailMessageList); 
            System.debug('results'+results);
        }
        catch(Exception e){
            System.debug('Error'+e.getMessage());
        }
    }
    
    public static List<Messaging.EmailFileAttachment> prepareAttachments(Set<Id> fileIDs)
    {
        System.debug('fileIDs'+fileIDs);
        List<Messaging.EmailFileAttachment> finalattachList = new List<Messaging.EmailFileAttachment>();
        for(ContentVersion cv : [Select id,Title,VersionData,FileType from ContentVersion where ContentDocumentId in:fileIDs ])
        {
            System.debug('CV'+cv);
            Messaging.Emailfileattachment efa = new Messaging.Emailfileattachment();
            efa.setFileName(cv.Title);
            efa.setFileName(cv.Title+'.'+cv.FileType);
            System.debug('cv.Title'+cv.Title);
            blob blb= cv.VersionData;
            efa.setBody(blb);
            System.debug('cv.VersionData'+cv.VersionData);
            //efa.setContentType('image/png');
            //System.debug('typeee'+efa.getContenttype());
            if(cv.FileType =='PNG' || cv.FileType =='JPEG' || cv.FileType =='JPG' || cv.FileType =='PDF')
                finalattachList.add(efa);
        }
        return finalattachList;
    }
}