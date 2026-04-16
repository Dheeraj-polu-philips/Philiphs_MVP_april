/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   20-Jul-2018
* Description   :   Trigger to update case Person Account after Live chat is completed
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Pavan ME          20-Jul-2018       Created  
*   * Anustup Biswal    22-03-2021       Updated/Removed Process builder use for sending the chat transcript to user
*   * Saheli Pal 		26-08-2021		 added logic not to send chat transcript if case is "Deflected Chat" (only for D2B US)
*	* Mrigank Sharma	14-02-2021		 updated logic to not send chat transcript for "Deflected Chat" , for all live chats
										 SP_2205, US 1796827: PIL : LiveChat : Transcript from Bot is empty (Dev and QA) #2
*	* Nandan S			10-09-2023		 US- 2738257 Removed unnecessary debug statements and added EmailSent Check to to improve the performance

*****************************************************************************************/
trigger LiveChatTranscriptTrigger_XC on LiveChatTranscript (after update,after insert) 
{
/*    if(trigger.isUpdate && trigger.isAfter){
        List<Id> livechatId = new List<Id>();
        
        Set<id> caseIds = new Set<id>();
        
        Map<id,id> caselctMap = new Map<id,id>();
       
        for(LiveChatTranscript lct: Trigger.new)
        {
            caseIds.add(lct.CaseId);
            
        }
        caseIds.remove(null);
        if(!caseIds.isEmpty() && caseIds != null) {
            List<case> caseLst = [Select id,Deflected__c from case where id in:caseIds];
                        
            Map<id,Boolean> defCase = new map<id,Boolean>();
            for(case c : caseLst)
            {
                defCase.put(c.id,c.Deflected__c);
            }
            Map<id,Boolean> lctDef = new map<id,boolean>();
            for(LiveChatTranscript lct: Trigger.new)
            {
                lctDef.put(lct.id,defCase.get(lct.CaseId));                
            }
            //US- 2738257 commented unused query
            //LiveChatTranscript lc = [select id,Need_Transcript__c,LiveChatButton.DeveloperName from LiveChatTranscript where caseId in:caseIds Limit 1];
            
            for(LiveChatTranscript lct: Trigger.new)
            {
                if(lct.status == 'Completed')
                {
                    livechatId.add(lct.Id);
                    /*Removed Process builder use for sending chat transcript to customer when checked in Prechat form */
                    /* Anustup : US1211753*/
                    /* Saheli : US1515602 */
                    // SP_2205, US 1796827, under if condition: && lc.LiveChatButton.DeveloperName =='D2B_US_General' */
                   /* if(lct.Need_Transcript__c && System.isBatch()==false && System.isFuture()==false && lctDef.get(lct.Id)==false && lct.EmailSent__c == false){
                        List<Id> sendPdfIds = new List<Id>();
                        sendPdfIds.add(lct.Id);
                        B2C_LiveChatPdfConverter_XC.sendPdfProcessBuilder(sendPdfIds);
                    }
                    // SP_2205, US 1796827
                    /*  else if(System.isBatch()==false && System.isFuture()==false && lc.LiveChatButton.DeveloperName !='D2B_US_General')
                            B2C_LiveChatPdfConverter_XC.sendPdfProcessBuilder(livechatId);	*/
               /* }
            }
            if(livechatId.size() > 0)
            {
                B2C_OmniChan_UpdateCaseContact.OmniChan_UpdateCaseContact(livechatId);
            }
            //Assign Case Owner as Transcript Owner - >Anustup
            map<id,id> caseowner = new map<id,id>();
            
            for(LiveChatTranscript lct: Trigger.new)
            {
                caseowner.put(lct.CaseId,lct.OwnerId);
            }
            if(System.isBatch()==false && System.isFuture()==false){
                B2C_OmniChan_UpdateCaseContact.updateD2Bowner(caseowner);
            }
            
        }
        else {
            for(LiveChatTranscript lct: Trigger.new)
            {                
                if(lct.status == 'Completed')
                {
                    livechatId.add(lct.Id);
                }
            }
            if(livechatId.size() > 0)
            {
                B2C_OmniChan_UpdateCaseContact.OmniChan_UpdateCaseContact(livechatId);
            }
            
        }
    }
    
    ///////////check for D2B buttons if owner could be assigned while creating the case
    /*  if(trigger.isAfter)
{
map<id,id> caseowner = new map<id,id>();
for(LiveChatTranscript lct: Trigger.new)
{
System.debug('button names'+lct.LiveChatButton.DeveloperName);
if(lct.LiveChatButton.DeveloperName.contains('D2B'))
{
//System.debug('transcript case'+lct.CaseId);
//System.debug('transcript owner'+lct.Ownerid);
caseowner.put(lct.CaseId,lct.OwnerId);
} 
}
// B2C_OmniChan_UpdateCaseContact.updateD2Bowner(caseowner);
}*/
    
}