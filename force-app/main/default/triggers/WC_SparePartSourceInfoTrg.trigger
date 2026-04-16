trigger WC_SparePartSourceInfoTrg on WC_Spare_Part_SourceInfo__c (After Insert, After Update) {
    try{
        if(!BP_OHC_ByPassSetting__c.getInstance().WC_Spare_Part_SourceInfo_Trigger_By_Pass__c){
            if(Trigger.isAfter && Trigger.isInsert){     
                WC_SparePartSourceInfoHandler.afterInsertHandler(Trigger.new);            
            }
        }
    }catch(Exception ex){
        WC_ErrorLoggerClass.createErrorLog('WCMS','','WC_SparePartSourceInfoTrg',ex,'',null,'WC_SparePartSourceInfoTrg');
    }
    
}