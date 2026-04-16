/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   26-June-2018
* Description   :  Client side controller to populate data in available queue and   Selected Queue etc.
* Modification Log:
*    
*   Developer           Date          Description
*    
*   Pavan ME         26-Jun-2018       Created  
*****************************************************************************************/



public inherited sharing class LiveChatTranscriptEvent_Controller_XC {
    public static void updateCaseOwner(List<LiveChatTranscriptEvent> newData)
    {
        system.debug('newData'+newData);
        map<id,id> liveChatMap = new map<id,id>();
        map<id,id> livsChatCaseMap = new map<id,id>();
        List<String> liveChatID = new List<String>();
        for(LiveChatTranscriptEvent lCTE: newData)
        {
            liveChatMap.put(lCTE.LiveChatTranscriptId,lCTE.AgentId);
            liveChatID.add(lCTE.LiveChatTranscriptId);
        }
        
        for(LiveChatTranscript lCT: [select id,CaseId from LiveChatTranscript where id in: liveChatID])
        {
            livsChatCaseMap.put(lCT.Id,lCT.CaseId);
        }
        List<Case> caseList = new List<Case>();
        for(Id lCCC : liveChatMap.keySet())
        {
            Case cas = new Case();
            cas.id = livsChatCaseMap.get(lCCC);
            cas.OwnerId = liveChatMap.get(lCCC);
            caseList.add(cas);
        }
        if(caseList.size() > 0){
        try{
        database.update(caseList);
        }catch(Exception e){
            System.debug('***Exception occurs while updating case***'+e.getMessage());
        }
        }
    }
}