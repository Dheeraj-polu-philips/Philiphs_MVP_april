/******************************************************************************************************************************************
Name: BP_ProspectHandler
Copyright © Philips
===========================================================================================================
Purpose: Test class used for BP_ProspectHandler class 
===========================================================================================================
Test Class:  BP_ProspectHandlerTest 
 
************************************************************************************************************/
@isTest
public class BP_ProspectHandlerTest {
    static final String SALES_AGENT='BP_Sales Agent';
    static final String ADMIN_PROFILE='BP_Administrator';
    static final String ADMIN_DACH_PERMISSION='BP_AdminDACH';
    static final String DACH_PERMISSION ='BP_DACH_Market';
    static final String DACH_MARKET ='DACH';

	@isTest
    public static void testcreateProspectAccount(){
        Profile pf=BP_TestSetup.profileName(SALES_AGENT);
        Profile pf_admin=BP_TestSetup.profileName(ADMIN_PROFILE);
        PermissionSet dachAdmin = [Select id,Name from PermissionSet where Name=: ADMIN_DACH_PERMISSION];
        PermissionSet dachPermission = [Select id,Name from PermissionSet where Name=:DACH_PERMISSION];
        User dachUser = BP_TestSetup.createUser('TestUser', 'Test',pf.Id );
        dachUser.BP_Market__c = DACH_MARKET;    
        insert dachUser;
        
        User dachAdminUser = BP_TestSetup.createUser('TestUser1', 'Test1',pf_admin.Id );
        dachAdminUser.BP_Market__c = DACH_MARKET;    
        insert dachAdminUser;
        
        PermissionSetAssignment psa = new PermissionSetAssignment(PermissionSetId = dachPermission.Id,
                                                                  AssigneeId = dachUser.Id);
        insert psa;
        
        PermissionSetAssignment psa_Admin = new PermissionSetAssignment(PermissionSetId = dachAdmin.Id,
                                                                  AssigneeId = dachAdminUser.Id);
        insert psa_Admin;
        
		BP_Prospect__c pros = new BP_Prospect__c(BP_CompanyName__c='TestProspect',BP_Market__c=DACH_MARKET,
                                                     BP_ContactNumber__c='7827342324',BP_Address__City__s ='Berlin',
                                                     BP_Email__c='test@gmail.com');
        
        System.runAs(dachUser){
           insert pros;
        }
        
        System.runAs(dachAdminUser){
            List<BP_Prospect__c> prosList = [Select BP_CompanyName__c,BP_Market__c,BP_ContactNumber__c,BP_Email__c,
                                            BP_Address__c,BP_Status__c from BP_Prospect__c];
            Test.startTest();
            BP_Prospect__c prosp = prosList[0];
            prosp.BP_Status__c = 'Verified';
            update prosp;
            Test.stopTest();
        }       
    }
}