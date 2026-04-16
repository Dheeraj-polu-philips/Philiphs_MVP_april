/*ClassName: ScenarioTrigger
Author: Rohit Saraogi
@Last Modified: 08/02/2022

* Modification Log ===================================================================================================
Date                       Author                           Modification description 
08 Feb 2022               Rohit Saraogi      For Fetching and updating the Template ID and checking if the Template ID is valid to update the Valid Template Checkbox field
**/
trigger ScenarioTrigger on Scenario_Mails__c (after delete, after insert, after update, before delete, before insert, before update) {
    
    List<Scenario_Mails__c> ScList = New List<Scenario_Mails__c>();
    
    if((trigger.isUpdate && trigger.isafter) || (trigger.isInsert && trigger.isafter))
    {
        ScList = Trigger.New;
        If (ScList.size() > 0){
            ScenarioHandler.IdentifyTemplateId(ScList);//List
        }
    }
}