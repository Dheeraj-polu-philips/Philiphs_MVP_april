public class B2C_ToastController_CaseEsc {
	
    @AuraEnabled
    public static boolean getRecDetails(id recId)
    {
        Case_Escalation__c cs = [Select id,Status__c from Case_Escalation__c where id=:recId];
        if(cs.Status__c=='Closed')
        {
            return true;
        }
        else
        {
            return false;
        }
        
    }
}