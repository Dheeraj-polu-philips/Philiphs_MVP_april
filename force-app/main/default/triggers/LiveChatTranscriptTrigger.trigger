trigger LiveChatTranscriptTrigger on LiveChatTranscript (after insert, after update) {
    try{
    List<VT_LCTRecordChange__e> lstPE = new List<VT_LCTRecordChange__e>();
    List<B2C_Country_Buttons_Mapping__mdt> lstMetadataResult =  [SELECT MasterLabel,Care_Button__c,Online_Button__c,Proactive_Button__c,SLA_Threshold__c FROM B2C_Country_Buttons_Mapping__mdt];
    List<LiveChatTranscript> lstLCTextended = [SELECT Id, LiveChatButtonid, LiveChatButton.DeveloperName FROM LiveChatTranscript WHERE id IN :Trigger.new];
    List<Id> livechatId = new List<Id>();
    Set<id> caseIds = new Set<id>();
    Map<id,id> caselctMap = new Map<id,id>();
        
    for(LiveChatTranscript lct: lstLCTextended){
        VT_LCTRecordChange__e pe1 = new VT_LCTRecordChange__e();
        for(B2C_Country_Buttons_Mapping__mdt buttons : lstMetadataResult){            
            if(buttons.Care_Button__c.contains(lct.LiveChatButton.DeveloperName)){
                pe1.CountyCode__c=buttons.MasterLabel;
                break;
            }else if(buttons.Online_Button__c.contains(lct.LiveChatButton.DeveloperName)){
                pe1.CountyCode__c=buttons.MasterLabel;
                break;
            }else if(buttons.Proactive_Button__c != NULL && buttons.Proactive_Button__c.contains(lct.LiveChatButton.DeveloperName)){
                pe1.CountyCode__c=buttons.MasterLabel;
                break;
            } else {
                System.debug('LiveChatButton.DeveloperName does not exist in Custom metadata');
            }
        }
        lstPE.add(pe1);   
    }
    List<Database.SaveResult> results = EventBus.publish(lstPE);
   
    
    if(trigger.isUpdate && trigger.isAfter){
       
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
                    if(lct.Need_Transcript__c && System.isBatch()==false && System.isFuture()==false && lctDef.get(lct.Id)==false && lct.EmailSent__c == false){
                        List<Id> sendPdfIds = new List<Id>();
                        sendPdfIds.add(lct.Id);
                        B2C_LiveChatPdfConverter_XC.sendPdfProcessBuilder(sendPdfIds);
                    }
                    // SP_2205, US 1796827
                    /*  else if(System.isBatch()==false && System.isFuture()==false && lc.LiveChatButton.DeveloperName !='D2B_US_General')
                            B2C_LiveChatPdfConverter_XC.sendPdfProcessBuilder(livechatId);	*/
                }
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
  }
   	catch(Exception e){
    System.debug('Error : '+e.getMessage());
  }   
}