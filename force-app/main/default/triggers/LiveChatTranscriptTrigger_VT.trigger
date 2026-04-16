trigger LiveChatTranscriptTrigger_VT on LiveChatTranscript (after insert, after update) {
/*    try{
    List<VT_LCTRecordChange__e> lstPE = new List<VT_LCTRecordChange__e>();
    List<B2C_Country_Buttons_Mapping__mdt> lstMetadataResult =  [SELECT MasterLabel,Care_Button__c,Online_Button__c,Proactive_Button__c,SLA_Threshold__c FROM B2C_Country_Buttons_Mapping__mdt];
    List<LiveChatTranscript> lstLCTextended = [SELECT Id, LiveChatButtonid, LiveChatButton.DeveloperName FROM LiveChatTranscript WHERE id IN :Trigger.new];
    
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
        //pe1.CountyCode__c='GB';
        lstPE.add(pe1);
        
    }
    List<Database.SaveResult> results = EventBus.publish(lstPE);
    }catch(Exception e){
    System.debug('Error : '+e.getMessage());
    }*/
}