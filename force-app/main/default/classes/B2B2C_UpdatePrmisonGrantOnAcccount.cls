public class B2B2C_UpdatePrmisonGrantOnAcccount
{
     @InvocableMethod(label='B2B2C_UpdatePrmisonGrantOnAcccount' description='Update field on account:Permission Granted')

  public static void sendPdfProcessBuilder(List<Id> livechatId) {
	system.debug('livechatId'+livechatId);
    list<id> accid = new list<id>();
     for(LiveChatTranscript lct : [Select id,case.accountid,case.account.PersonContactId, case.Id,perm_Grant__c from LiveChatTranscript where perm_Grant__c = true AND 
                                                                                      id IN: livechatId ])
     {
         accid.add(lct.case.accountid);
         system.debug('***AccId***'+accid);
     }   
      
      
      
       List<account> acclist = new List<account>();
     if(accid.size()>0)
     {
     for(Account acc: [select id,Permission_Granted__c from account where id IN: accid])
     {
       
        Account accupdate = new account();
        accupdate.Permission_Granted__c  = 'Opt In';
        accupdate.id = acc.id;
        acclist.add(accupdate);
        
     }
        if(acclist.size() > 0)
            try{
                update acclist;
            }catch(Exception e){
                    
              System.debug('***Some Exception occurs while updating account***'+e.getMessage());      
              }
        system.debug('***Updated***'+acclist);
  }
  }  
}