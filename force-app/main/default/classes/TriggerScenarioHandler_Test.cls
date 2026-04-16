/**
@Classname :       TriggerScenarioHandler_Test 
@Author:           Rohit Saraogi
* Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
-     08/02/2022  Rohit Saraogi        Test Class for ScenarioTrigger
**/
@isTest
public class TriggerScenarioHandler_Test {
    
    public static testmethod void dotest(){
        List<Scenario_Mails__c> ScList = New List<Scenario_Mails__c>();
        Scenario_mails__c sm = new Scenario_mails__c();
        sm.Name = 'TestScenario';
        sm.Email_Template_Name__c = 'Test';
        sm.Languages_Supported__c = 'Arabic';
        sm.Countries_Supported__c = 'Algeria';
        ScList.add(sm) ;
        
        Test.startTest();
        insert sm;
        ScenarioHandler.IdentifyTemplateId(ScList);
        Test.stopTest();
    }
}