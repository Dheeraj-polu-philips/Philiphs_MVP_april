trigger B2C_PTP_VoucherTrigger on PTP_Voucher__c (After insert) {
  B2B2C_ByPassClass b= new B2B2C_ByPassClass();
   B2C_PTP_ByPassSetting__c bp=b.checkBypass();

    if(!bp.Trigger_Bypass__c){
    System.Debug('++++Inside Trigger Logic');
 
    if(Trigger.isAfter && Trigger.isInsert)
    {
      B2C_PTP_VoucherTriggerHandler.UpdateVoucherOnPTR(Trigger.new);
    }
     } 
    else{
    
    System.debug('+++Inside Bypass Logic');
    } 

}