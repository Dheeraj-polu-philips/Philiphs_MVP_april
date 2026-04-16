trigger B2C_Case_EscalationTrigger on Case_Escalation__c (before insert,before update,after insert,after update) {
    
    if(Trigger.IsInsert && Trigger.IsBefore){
        B2C_Case_EscalationHandler.updateCaseEsc(Trigger.new);
        B2C_Case_EscalationHandler.checkCaseDetails(Trigger.new);
        
    }
    if(Trigger.IsUpdate && Trigger.IsAfter)
    {
       // B2C_CaseEscalation_Emails.sendEmail(Trigger.New);
    }
	
}