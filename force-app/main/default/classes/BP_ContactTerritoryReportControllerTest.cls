/*******************************************************************************************************
*Name: BP_ContactTerritoryReportControllerTest	
@Test Class : BP_ContactTerritoryReportControllerTest																  		      *
*Copyright © Philips																			      *
*=====================================================================================================*
*Purpose: This is the test class related to BP_ContactTerritoryReportController class			      *
*=====================================================================================================*
*=====================================================================================================*
*History															    							  *
*															    									  *
*VERSION        AUTHOR                  DATE      		DESCRIPTION         						  *
*1.1            Hrishikesh Upadhye		09-JAN-2026	    Changes related US4141704 to display the Contact Territory report *
*******************************************************************************************************/
@isTest
private class BP_ContactTerritoryReportControllerTest {
    private static final String ROLE_ISR = 'Inside Sales Rep';
    private static final String ROLE_FSR = 'Field Sales Rep';
    private static final String ROLE_RM  = 'Regional Manager';
    private static final String ROLE_DM  = 'District Manager';
   // @testSetup static void setup() {
        @IsTest static void test_Method1() {
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcUser=BP_TestSetup.createUser('OHC', 'Integration User', pf.Id);
        insert ohcUser;
        User otherUser=BP_TestSetup.createUser('OHC', 'Integration User 1', pf.Id);
        otherUser.username = 'other.username@email.com';
        insert otherUser;
        
        
        System.runAs(ohcUser)
        {
            List<Territory2Type> terriType   = [SELECT id, DeveloperName from Territory2Type where  DeveloperName = 'Territory' LIMIT 1];
        	List<Territory2Model> terrModel   = [SELECT id, DeveloperName from Territory2Model where  DeveloperName = 'OHC' LIMIT 1];
            // Territories (DeveloperName must include NAM and Type must be Territory)
        Territory2 tParent = new Territory2(
            DeveloperName = 'NAM_PARENT',
            Name = 'NAM Parent',
            Territory2TypeId = terriType[0].Id,
            Territory2ModelId = terrModel[0].Id
        );
        insert tParent;

        Territory2 tChild = new Territory2(
            DeveloperName = 'NAM_CHILD',
            Name = 'NAM Child',
            Territory2TypeId = terriType[0].Id,
            ParentTerritory2Id = tParent.Id,
            Territory2ModelId = terrModel[0].Id
        );
        insert tChild;

        //Insert territory mapping record
        List<BP_Territory__c> ohcTerMapList = new List<BP_Territory__c>();
       	OHCTerMapList.add(new BP_Territory__c(BP_District__c='South RM District 3',
                                              BP_Region__c='South',BP_Territory__c='NAM Child',
                                              BP_Zip_Code__c='37010',BP_Market__c='NAM',BP_Country__c='US'));
        insert ohcTerMapList;

        // Territory Assignments
        // Running user as Regional Manager on Parent
        UserTerritory2Association utaRM = new UserTerritory2Association(
            Territory2Id = tParent.Id,
            UserId = ohcUser.Id,
            RoleInTerritory2 = ROLE_RM
        );
        // Running user as Inside Sales Rep on Child
        UserTerritory2Association utaISR = new UserTerritory2Association(
            Territory2Id = tChild.Id,
            UserId = ohcUser.Id,
            RoleInTerritory2 = ROLE_ISR
        );
        // Other user as Field Sales Rep on Child
        UserTerritory2Association utaFSR = new UserTerritory2Association(
            Territory2Id = tChild.Id,
            UserId = otherUser.Id,
            RoleInTerritory2 = ROLE_FSR
        );
        insert new List<UserTerritory2Association>{ utaRM, utaISR, utaFSR };
            
            Account acc = BP_TestSetup.businessAccRec('Test Acc', 'NAM','US');
            acc.BillingStreet = 'Street 1';
            acc.BillingCity = 'Chicago';
            acc.BP_PowerCerv_Account_Id__c = '100914734';
            insert acc;
            List<Account> accList = [Select id,Name,BP_is_OHC_Account__c,BP_Territory__c,BP_Market__c from Account];
            system.debug('accList---'+accList);
            List<Contact> conList = new List<Contact>();
            conList.add(new Contact(LastName='Test Contact1',AccountId=acc.Id,Email='test@gmail.com',
                                    BP_Language__c='eng',BP_SubscriptionRequested__c=true,BP_MarketingOptin__c=true));
            conList.add(new Contact(LastName='Test Contact2',AccountId=acc.Id,Email='test1@gmail.com',
                                    BP_Language__c='eng',BP_SubscriptionRequested__c=true,BP_MarketingOptin__c=true));
            conList.add(new Contact(LastName='Test Contact3',AccountId=acc.Id,Email='test2@gmail.com',
                                    BP_Language__c='eng',BP_SubscriptionRequested__c=true,BP_MarketingOptin__c=true));
        	insert conList;
            
            Test.startTest();
            List<BP_ContactTerritoryReportController.RowDTO> rows = BP_ContactTerritoryReportController.getRows(null, null);
            System.assert.areEqual(6, rows.size());
            Test.stopTest();
        }
    }    

}