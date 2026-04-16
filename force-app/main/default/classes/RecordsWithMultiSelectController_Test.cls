/**
@Classname :       RecordsWithMultiSelectController_Test 
@Author:           Rohit Saraogi
* Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
-     08/02/2022  Rohit Saraogi        Test Class for RecordsWithMultiSelectController 
**/
@isTest
public class RecordsWithMultiSelectController_Test {
    
    public static testmethod void dotest(){
        integer recLimit = 50;
        integer pageNumber = 1;
     	Scenario_mails__c sm = new Scenario_mails__c();
        sm.Name = 'TestScenario';
        sm.Email_Template_Name__c = 'Test';
        sm.Languages_Supported__c = 'Arabic';
        sm.Countries_Supported__c = 'Algeria';
        sm.Valid_Template__c = True;
        insert sm;
    List<Consumer__c> ConList = New List<Consumer__c>();
    List<Id> recordid = New List<Id>();
     	Consumer__c con = new Consumer__c();
        con.First_Name__c = 'Test';
        con.Email_ID__c = 'test@test.com';
        con.Scenario__c = sm.Id;
        ConList.add(con) ;
        recordid.add(con.Id) ;
        
        
        
    Test.startTest();
        insert con;
        RecordsWithMultiSelectController.emailObjectRecords(recordid,True);
        RecordsWithMultiSelectController.emailObjectRecords(recordid,False);
        RecordsWithMultiSelectController.deleteObjectRecords(recordid,True);
        RecordsWithMultiSelectController.deleteObjectRecords(recordid,False);
        RecordsWithMultiSelectController.getsObjectRecords('Consumer__c', 'Name,Scenario_Name1__c,Email_ID__c,CreatedDate' , recLimit, pageNumber);
        RecordsWithMultiSelectController.lightningTableColumnWrapper selectMultiple = new RecordsWithMultiSelectController.lightningTableColumnWrapper();
        selectMultiple.label = 'true';
        selectMultiple.fieldName = 'test';
        selectMultiple.type = 'test';
        selectMultiple.sortable = true;
        RecordsWithMultiSelectController.lightningTableWraper Table = new RecordsWithMultiSelectController.lightningTableWraper();
        Table.tableRecord = ConList;
        Table.tableRecord1 = recLimit; 
        Table.tableRecordsentcount = recLimit;
        Test.stopTest();
	    }
}