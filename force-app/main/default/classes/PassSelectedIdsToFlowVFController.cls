public class  PassSelectedIdsToFlowVFController {
    public string[] SelectedMSIDs{get;set;}
    public string[] UnprocessedMSIDs{get;set;}
    public Integer CountOfRecords{get;set;}
    
    
    public PassSelectedIdsToFlowVFController(ApexPages.StandardSetController listcontroller){
        SelectedMSIDs = new string[]{};
        UnprocessedMSIDs = new string[]{};
        integer loopCount = 0;
        Set<Id> messagingSessionIds = new Set<Id>();
        for(MessagingSession MS: (MessagingSession[])listcontroller.getSelected()){
            loopCount++;
            CountOfRecords=loopCount;
            messagingSessionIds.add(MS.Id);
        }

        for(MessagingSession MSrec : [select id,Name,Has_Session_Expired_or_Active__c,Has_Message_Sent__c,ChannelName from MessagingSession where Id In :messagingSessionIds]){
            if(((MSrec.Has_Session_Expired_or_Active__c=='Expired' || MSrec.Has_Session_Expired_or_Active__c=='Out Of Business Hours') && MSrec.Has_Message_Sent__c==false
            && System.Label.WhatsApp_Countries.contains(MSrec.ChannelName)) ||System.Label.B2C_Enhanced_Channels.contains(MSrec.ChannelName))
            {
                SelectedMSIDs.add(MSrec.Id);    
            }
            else
            {
                UnprocessedMSIDs.add(MSrec.ID);
            }
        }
    }
    
    public PageReference getlistView() {
        
        return new ApexPages.Action('{!List}').invoke();
    }
    
    
}