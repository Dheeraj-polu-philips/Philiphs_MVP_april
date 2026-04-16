@isTest
global class Test_DFG_SettingsController {
    public static testmethod void Test_DFG_SettingsController() 
    {


        DFG_SettingsController con = new DFG_SettingsController();
        con.applyTokenizationSettings();
        con.applyTriggerSettings();
        con.changeObject();
        con.applyObjectSettings();
        con.applyIntegrationSettings();
        con.empty();
        con.showOnlySelectedObj();
        con.showOnlySelectedTrigg();

        con.applyPermissionsSettings();
        con.selectedUserField = 'user';
        con.delPermissionsSettings();
        con.applyTokenizationSettingsLocalization();
        con.applyTokenizationSettings();
        con.runAssigningBatch();
		Test.startTest();
        insert new ObjectSettings__c (Name = 'Contact', FieldName__c = 'FirstName',OpenfieldName__c='FirstName', Active__c=true);
        
        List <ObjectSettings__c> os = [Select Name, FieldName__c, OpenfieldName__c from ObjectSettings__c where Name = 'Contact'];
        system.assertequals(os[0].Name,'Contact');
    
        /*insert new TriggerSettingsD__c (Name = 'Contact', Active__c = TRUE);*/
        DFG_SettingsController con2 = new DFG_SettingsController();
        con2.selectedObject = 'Contact';
        con2.selectedObjectTrigger = 'Contact';
        con2.changeObject();
        con2.selFieldNames =  new List<SelectOption> {new SelectOption( 'SecondName', 'SecondName')};
        con2.selOpenedFieldNames = new List<SelectOption> {new SelectOption( 'SecondName', 'SecondName')};
        con2.applyObjectSettings();
        con2.delObjectSettings();
        con2.delTriggerSettings();



        Test.stopTest();

    }
 
}