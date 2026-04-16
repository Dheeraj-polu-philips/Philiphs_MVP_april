trigger B2C_PTP_FAQ on FAQ__c (before insert, before update, Before Delete) {
  B2B2C_ByPassClass b= new B2B2C_ByPassClass();
   B2C_PTP_ByPassSetting__c bp=b.checkBypass();

    if(!bp.Trigger_Bypass__c){
    System.Debug('++++Inside Trigger Logic');

 if(Trigger.isBefore && ((Trigger.isUpdate) || (Trigger.isInsert))){
        B2C_PTP_FAQhandler.checkLocaleOfUser(Trigger.new);
    }
    
  if(Trigger.isBefore && (Trigger.isInsert)){
        B2C_PTP_FAQhandler.checkDuplicateFAQperlocale(Trigger.new);
    }
  if(Trigger.isBefore && (Trigger.isUpdate)){
        B2C_PTP_FAQhandler.checkFAQLocaleChanged(Trigger.new);
    }     
    
  if((trigger.isDelete) && trigger.isBefore)
    {       
        B2C_PTP_FAQhandler.checkDeleteFAQ(Trigger.old);
     } 
     } 
    else{
    
    System.debug('+++Inside Bypass Logic');
    } 

  
 }