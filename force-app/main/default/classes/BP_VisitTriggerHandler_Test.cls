/*
Name: BP_VisitTriggerHandler_Test
Copyright © Philips
==========================================================================================================================================
Purpose: Test class for BP_VisitTriggerHandler 
==========================================================================================================================================
Class:  BP_VisitTriggerHandler,BP_EventTriggerHandler 
History

************************************************************************************************************/
@isTest
public class BP_VisitTriggerHandler_Test {
	static final String SALES_AGENT='BP_Sales Agent';
    static final String ADMIN_DACH_PERMISSION='BP_AdminDACH';
    static final String DACH_PERMISSION ='BP_DACH_Market';
    static final String DACH_MARKET ='DACH';
    
    @isTest
    public static void testDeleteRelatedEvent(){
    	Profile pf=BP_TestSetup.profileName(SALES_AGENT);
        PermissionSet dachAdmin = [Select id,Name from PermissionSet where Name=: ADMIN_DACH_PERMISSION];
        PermissionSet dachPermission = [Select id,Name from PermissionSet where Name=:DACH_PERMISSION];
        //create sales agent user
        User dachUser = BP_TestSetup.createUser('TestUser', 'Test',pf.Id );
        dachUser.BP_Market__c = DACH_MARKET;    
        insert dachUser;
        
        //Assign permissionSet
        PermissionSetAssignment psa = new PermissionSetAssignment(PermissionSetId = dachPermission.Id,
                                                                  AssigneeId = dachUser.Id);
        insert psa;
        
        Profile pfIntergration=BP_TestSetup.profileName('BP_OHC Integration Agent');        
        
        User integrationUser = BP_TestSetup.createUser('Task', 'Test',pfIntergration.Id );
        integrationUser.BP_Market__c = DACH_MARKET;
        insert integrationUser;
        
        PermissionSetAssignment psa1 = new PermissionSetAssignment(PermissionSetId = dachAdmin.Id,
                                                                  AssigneeId = integrationUser.Id);
        insert psa1;
        System.runAs(integrationUser){
            List<Account> accountList= BP_TestSetup.ohcAccount();
            accountList[0].BP_market__C = DACH_MARKET;
            insert accountList ;
        }
        
        List<Account> accRecList = [Select id from Account limit 1]; 
        //create visit record
        BP_Visit__c visitRec = new BP_Visit__c(BP_Account__c= accRecList[0].Id,BP_TypeOfActivity__c='Presentation',
                                               BP_Type_Of_Contact__c='Visit',BP_Start__c=DateTime.NOW() ,BP_End__c=DateTime.NOW().addMinutes(1));
        System.runAs(integrationUser){
            Test.startTest();
            insert visitRec;
            List<BP_Visit__c> visitList = [Select id from BP_Visit__c]; 
            Assert.areEqual(visitList.size(),1);
            Delete visitRec;
            List<BP_Visit__c> visitList1 = [Select id from BP_Visit__c]; 
            Assert.areEqual(visitList1.size(),0);
            Test.stopTest();
        }
    }
    
    @isTest
    public static void testVisitRelatedEvent(){
    	Profile pf=BP_TestSetup.profileName(SALES_AGENT);
        PermissionSet dachAdmin = [Select id,Name from PermissionSet where Name=: ADMIN_DACH_PERMISSION];
        PermissionSet dachPermission = [Select id,Name from PermissionSet where Name=:DACH_PERMISSION];
        //create sales agent user
        User dachUser = BP_TestSetup.createUser('TestUser', 'Test',pf.Id );
        dachUser.BP_Market__c = DACH_MARKET;    
        insert dachUser;
        //create permissionSet
        PermissionSetAssignment psa = new PermissionSetAssignment(PermissionSetId = dachPermission.Id,
                                                                  AssigneeId = dachUser.Id);
        insert psa;
        
        Profile pfIntergration=BP_TestSetup.profileName('BP_OHC Integration Agent');        
        
        User integrationUser = BP_TestSetup.createUser('Task', 'Test',pfIntergration.Id );
        integrationUser.BP_Market__c = DACH_MARKET;
        insert integrationUser;
        
        PermissionSetAssignment psa1 = new PermissionSetAssignment(PermissionSetId = dachAdmin.Id,
                                                                  AssigneeId = integrationUser.Id);
        insert psa1;
        
        System.runAs(integrationUser){
            List<Account> accountList= BP_TestSetup.ohcAccount();
            accountList[0].BP_market__C = DACH_MARKET;
            insert accountList ;
        }
        
        List<Account> accRecList = [Select id from Account limit 1]; 
        //create visit record
        BP_Visit__c visitRec = new BP_Visit__c(BP_Account__c= accRecList[0].Id,BP_TypeOfActivity__c='Presentation',
                                               BP_Type_Of_Contact__c='Visit',BP_Start__c=DateTime.NOW() ,BP_End__c=DateTime.NOW().addMinutes(1));
        System.runAs(integrationUser){
            Test.startTest();
            insert visitRec;
            List<Event> eventList = [Select id from Event]; 
            Assert.areEqual(eventList.size(),1);
            eventList[0].StartDateTime = DateTime.NOW().addMinutes(30);
            eventList[0].EndDateTime = DateTime.NOW().addMinutes(45);
            update eventList[0];
            //delete event record
            Delete eventList[0];
            List<Event> eventList1 = [Select id from Event]; 
            Assert.areEqual(eventList1.size(),0);
            Test.stopTest();
        }
    }
}