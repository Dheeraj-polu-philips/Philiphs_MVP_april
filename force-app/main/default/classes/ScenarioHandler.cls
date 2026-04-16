/**
@Classname :       ScenarioHandler 
@Author:           Rohit Saraogi
* Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
-     08/02/2022  Rohit Saraogi        Handler for ScenarioTrigger
======================================================================================================================================
* Date Modified             Modified By             Description of the update
28-Nov-2025            Mehaboob Arshiya     US4067578: XCARE Simplification: [SonarQube] SonarQube fixes P1 Classes
05-Jan-2026		       Mehaboob Arshiya     US4045103: PIL : ATHR Apex P1 US -17 - Avoid using Approval class methods, Email sending, 
																					async scheduling or queueing within loops.

**/
public class ScenarioHandler {
    
    public static Boolean firstcall=false;//Recursion Variable    
    public static void IdentifyTemplateId(List<Scenario_Mails__c> ScenarioList){
        if(firstcall){return;}//Recursion Check
        firstcall = true;
        system.debug('ScenarioList' +ScenarioList);
        list<Id>  scenarioidList = new List<Id>();
        Set<String> emailTemplateNameSet = new Set<String>();
        for(Scenario_Mails__c sc:ScenarioList)
        {
            scenarioidList.add(sc.id);
            if(sc.Email_Template_Name__c != Null){
                emailTemplateNameSet.add(sc.Email_Template_Name__c);
            }
        }
        List<Scenario_Mails__c> scenariofetchedList = [select id,Email_Template_ID__c,Valid_Template__c,Email_Template_Name__c  from Scenario_Mails__c where ID IN :scenarioidList];
        List<Scenario_Mails__c> updatelistSM = new List<Scenario_Mails__c>();
        List<EmailTemplate> emailTemplate = [Select Id, name from EmailTemplate WHERE isactive = true AND name IN :emailTemplateNameSet];
        map<String, Id> mapTemplatenameId = new map<String, Id>();
        If(!emailTemplate.isEmpty()){
            for(EmailTemplate eT: emailTemplate){
                mapTemplatenameId.put(eT.Name , eT.Id);
            }
        }
        If(!scenariofetchedList.isEmpty()){
        for(Scenario_Mails__c sc:scenariofetchedList)
        {            
            String emailTemplateName = sc.Email_Template_Name__c;
            system.debug('emailTemplateName' +emailTemplateName);
            If(emailTemplateName != Null){
                system.debug('emailTemplate' +emailTemplate);
                If(!mapTemplatenameId.isEmpty() && mapTemplatenameId.containskey(emailTemplateName)){
                    sc.Email_Template_ID__c = mapTemplatenameId.get(emailTemplateName);
                   	sc.Valid_Template__c = true; 
                }else{
                    sc.Valid_Template__c = false;
                    sc.Email_Template_ID__c = Null;
                } 
                updatelistSM.add(sc);
            }          
        }
    }
        If(!updatelistSM.isEmpty()){
            update updatelistSM;
        }
    }
}