/*===================================================================================
* Class :            B2C_CAPA_FirstEmailSend 
* Author :          Neha Wakchaware
* Version :         1.0
* Description :     Story no -2226768. Class Used in flow CAPA Safety Email Send 
* Created Date :    16-Sept-2022
* Iteration :       1
* Date Modified             Modified By             Description of the update
16-Sept-2022                  Neha W                 
==================================================================================*/
public class B2C_CAPA_FirstEmailSend {
    @invocablemethod(label='sendFirstEmail') 
    public static void sendFirstEmail(List<Case> caseList){
        system.debug('CaseList>>>'+CaseList.size());
        List<String> languageList = new List<String>(); //List Of case country language
        Map<String,EmailTemplate> EmailtempIdMap = new map<String,EmailTemplate>();
        List<id> AccId = new List<id>();
		Map<id,id> Con_Acc_Id = new Map<id,id>();
        For(Case c: caseList){
            if(String.isEmpty(c.Language_Of_Country__c)){
                languageList.add('English_Email1');
            } else {
                languageList.add(c.Language_Of_Country__c+'_Email1');
            }
            If(c.AccountId != Null){
			AccId.add(c.AccountId);   
            }
        } 

        system.debug('languageList>>>'+languageList.size());
        If (AccId != Null){
		 For(Contact contactObj : [Select Id,AccountId from Contact where AccountId =: AccId ]){
			 Con_Acc_Id.put(contactObj.AccountId,contactObj.Id);
         }}

        For(EmailTemplate et :[Select Id,name,Subject,Description,HtmlValue,DeveloperName,Body 
                               from EmailTemplate 
                               where Description IN: languageList])
        {
            EmailtempIdMap.put(et.Description,et);
        }

        
        List<Messaging.SingleEmailMessage> EmailList = new List<Messaging.SingleEmailMessage>();
        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address =:Label.Capa_Email];//Get the Sender address Id
        For(Case SCase : caseList)
        {
            If (EmailtempIdMap.Containskey(SCase.Language_Of_Country__c+'_Email1') || EmailtempIdMap.Containskey('English_Email1')){
                //Send Email For All Safety Case
                Messaging.SingleEmailMessage message = new  Messaging.SingleEmailMessage();
                If(SCase.AccountId == Null){
                  message.setTargetObjectId(Label.ContactId);  
                }Else{
                message.setTargetObjectId(Con_Acc_Id.get(SCase.AccountId));
                }
                if(!String.isEmpty(owea.get(0).Id)){
                    
                    message.setOrgWideEmailAddressId(owea.get(0).Id);//Sender Address  
                }
                String templateName;
                if(!String.isEmpty(SCase.Language_Of_Country__c)){
                    
                    templateName = SCase.Language_Of_Country__c+'_Email1';
                } else {
                     templateName = 'English_Email1';
                }
                message.setUseSignature(false); 
                message.setBccSender(false); 
                message.setSaveAsActivity(true); 
                EmailTemplate emailTemplate =  EmailtempIdMap.get(templateName);
                Message.setTemplateID(emailTemplate.Id); 
                Message.setWhatId(SCase.Id); //This is important for the merge fields in template to work
                Message.toAddresses = new String[] {SCase.SuppliedEmail};
                    EmailList.add(Message);//Creating a list to send Email        
            } }  
        B2C_CAPA_AbandonedChats_Batch.BypassAbandonedChatEmail = true; // trigger bypass logic 
        Try{
            Messaging.SendEmailResult[] results = Messaging.sendEmail(EmailList);//Sending Email to the List   
            if(results[0].isSuccess()){
                                
                            }   else{
                                Error_Log__c errLogRec = new Error_Log__c(Source__c = 'CAPA Error', Message_Body__c = 'CAPA First Email Send Error ', Error_Status__c = 'New', Error_Description__c = results[0].getErrors().get(0).getMessage());
                                insert errLogRec;
                            }
                            
                        }
                Catch(Exception e){
                    Error_Log__c errLogRec = new Error_Log__c(Source__c = 'CAPA Error', Message_Body__c = 'CAPA First Email Send Error ', Error_Status__c = 'New', Error_Description__c = e.getMessage()+' '+e.getStackTraceString());
                    insert errLogRec;
                }
    }
}