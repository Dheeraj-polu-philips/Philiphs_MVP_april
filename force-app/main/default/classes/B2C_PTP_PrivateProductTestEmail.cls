/*
User Story 932619:Optin Story Mass Email
Developer: Nishant Wavhal
*/
public class B2C_PTP_PrivateProductTestEmail{
    
    
    public static void sendOptin(String strQuery,String locale){
        try{
            List<Locale__c> loc = new List<Locale__c>([select id,PTP_Mass_Email_Template__c from Locale__c where name=: locale limit 1]);
            List<Account> accListquery=database.query(strQuery);   
            Map<Id, Contact> contactMap = new Map<Id, Contact>([SELECT Id, Email FROM Contact WHERE AccountId IN :accListquery]);
            List<Account> aList=new List<Account>();   
            List<Id> conIds= new List<Id>(contactMap.keySet());
            
            if(conIds.size()>0){    
                EmailTemplate template =  [SELECT Id, Name FROM EmailTemplate WHERE DeveloperName =:loc[0].PTP_Mass_Email_Template__c LIMIT 1];
                Messaging.MassEmailMessage emails=new Messaging.MassEmailMessage(); 
                emails.setTargetObjectIds(conIds);
                emails.setTemplateId(template.Id);
                emails.setSaveAsActivity(true);
                Messaging.SendEmail(New Messaging.MassEmailMessage[]{emails});
                
                for(Account a:accListquery)
                {
                    a.B2C_PTP_OptinEmail__c=true;
                    aList.add(a);
                }
                
                update aList;
            }
        }
        catch(Exception e)
        {
            System.debug('Exception '+e);
        }
        
    }
}