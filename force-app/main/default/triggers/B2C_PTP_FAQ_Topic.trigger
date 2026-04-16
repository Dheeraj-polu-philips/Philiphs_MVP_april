trigger B2C_PTP_FAQ_Topic on FAQ_Topic__c (before insert, before update, Before Delete) {
  B2B2C_ByPassClass b= new B2B2C_ByPassClass();
   B2C_PTP_ByPassSetting__c bp=b.checkBypass();

    if(!bp.Trigger_Bypass__c){
    System.Debug('++++Inside Trigger Logic');
  if(Trigger.isBefore && ((Trigger.isUpdate) || (Trigger.isInsert))){
    B2C_PTP_FAQTopichandler.checkLocaleOfFAQTopic(Trigger.new);
    }
    
    if((trigger.isDelete) && trigger.isBefore)
    {       
        B2C_PTP_FAQTopichandler.checkDeleteFAQTopic(Trigger.old);
     } 
     } 
    else{
    
    System.debug('+++Inside Bypass Logic');
    } 

}