/**
* @TriggerName : B2C_ErrorLogTrigger
* @Description : US183068: Logging of errors for Remote Call In type  interfaces  and specifically Event Publisher errors
                 
* @Author      : Kunal Mannan
* Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
6.5     06/16/2016  Sujit Nirkhe        Modified for error assessment(US183069)
**/
trigger B2C_ErrorLogTrigger on Error_Log__c(before insert) {
    if (Trigger.isInsert && Trigger.isBefore) {
        B2C_ErrorLogUtility.AssignInterfaceFields(Trigger.New);
        B2C_ErrorLogUtility.assessErrors(Trigger.New);
		B2C_ErrorLogUtility.TWCaseResponseErrorCheck(Trigger.New);
    }

}