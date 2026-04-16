@isTest
public with sharing class BP_VisitingHoursService_Test { 
    static final String SALES_AGENT='BP_Sales Agent';
    static final String ADMIN_DACH_PERMISSION='BP_AdminDACH';
    static final String DACH_MARKET ='DACH';
    
    @isTest
    static void verifyVisitingHoursMethods() {
        Profile pf = BP_TestSetup.profileName(SALES_AGENT);
        User dachUser = BP_TestSetup.createUser('TestUser', 'Test', pf.Id);
        dachUser.BP_Market__c = DACH_MARKET;    
        insert dachUser;
        
        Profile pf_intergration=BP_TestSetup.profileName('BP_OHC Integration Agent');        
        
        User integrationUser = BP_TestSetup.createUser('Task', 'Test',pf_intergration.Id );
        integrationUser.BP_Market__c = DACH_MARKET;
        insert integrationUser;
        
        PermissionSet dachAdmin = [Select id,Name from PermissionSet where Name=: ADMIN_DACH_PERMISSION];
        PermissionSetAssignment psa1 = new PermissionSetAssignment(PermissionSetId = dachAdmin.Id,
                                                                  AssigneeId = integrationUser.Id);
        insert psa1;
        System.runAs(integrationUser){
            Account acc= new Account(
            name= 'TestFirstName1',
            Type='Program',
            Program_Code__c='p1',
            BP_Market__c = 'DACH',
            BP_Visiting_Hours_Slot__c ='MON10;MON11;TUE10',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business_Account').getRecordTypeId()
            );
            insert acc;
        }
        Test.startTest();
        List<Account> accList = [Select id from Account];
        string objectApiName = accList[0].Id.getSObjectType().getDescribe().getName();
        BP_VisitingHoursService.getVisitingValues(accList[0].id,objectApiName,dachUser.id);
        string slots = 'MON10;MON11;TUE10;WED11';
        string selectedDay = 'MON';
        boolean isDaySelected = true;
        BP_VisitingHoursService.getUpdatedVisitingHours(selectedDay, isDaySelected, slots, objectApiName);
        BP_VisitingHoursService.upsertVisitHours(accList[0].id, slots, objectApiName);
        Test.stopTest();
    }
}