/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   26-June-2018
* Description   :  Trigger to update case owner name when chat is transferred from onw agent to another.
* Modification Log:
*    
*   Developer           Date          Description
*    
*    Vishal Kumar         26-June-2018       Created  
*****************************************************************************************/


trigger LiveChatTranscriptEvent_trigger_XC on LiveChatTranscriptEvent (after insert) {
        if(trigger.isAfter && trigger.isInsert)
        {
            List<LiveChatTranscriptEvent> newData = new List<LiveChatTranscriptEvent>();
            for(LiveChatTranscriptEvent lCTE: trigger.new)
            {
                if(lCTE.Type  == 'Transfer')
                {
                    newData.add(lCTE);
                }
            }
            if(newData.size()>0)
            {
                LiveChatTranscriptEvent_Controller_XC.updateCaseOwner(newData);
            }
        }
}