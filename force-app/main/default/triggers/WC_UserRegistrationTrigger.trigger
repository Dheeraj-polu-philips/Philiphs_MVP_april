/*===================================================================================
* Class :           WC_UserRegistrationTrigger
* Author :          Vaibhav Khodankar
* Version :         1.0
* Description :     3485169: New user registration
* Created Date :    07-Jan-2025
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
trigger WC_UserRegistrationTrigger on WC_User_Registration__c (before insert, before update) {
    try{
        List<WC_User_Registration__c> newURList = Trigger.new;   

        system.debug('WC_UserRegistrationTrigger called :');
        
        if(Trigger.isBefore && Trigger.isInsert){
            WC_UserRegistrationTriggerHandler.beforeInsertHandler(newURList);
        }
        
    }Catch(Exception ex){
        system.debug('WC_User_Registration__c Trigger Exception :' + ex.getMessage()+' stack:'+ex.getStackTraceString());
        B2C_ErrorLoggerClass.ErrorLog log = new B2C_ErrorLoggerClass.ErrorLog();
        log.errorDescription =  'Error in User_Registration__c' + ex.getMessage() ;
        log.messageBody  = ex.getCause()+' - Line Number : '+ex.getLineNumber()+' - Stack Trace '+ex.getStackTraceString();
        B2C_ErrorLoggerClass.addErrorLog(Log);
    }
}