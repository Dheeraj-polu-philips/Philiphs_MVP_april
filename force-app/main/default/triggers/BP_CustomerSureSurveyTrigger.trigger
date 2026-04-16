trigger BP_CustomerSureSurveyTrigger on BP_Customer_Sure_Survey__e (after insert) {
    if(trigger.isAfter){
        BP_CustomerSureSurveyTriggerHandler.getSurveyDetails(trigger.new);
    }    
}