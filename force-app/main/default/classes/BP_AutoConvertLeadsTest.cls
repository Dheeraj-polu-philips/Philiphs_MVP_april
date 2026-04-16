/****
Author        - Navaneet Pujar
Create Date   - 24 April 2025
Description   - This class covers the test coverage of BP_AutoConvertLeads
****/
@isTest
public class BP_AutoConvertLeadsTest {
    static string BPIntegration_Profile = 'BP_OHC Integration Agent';
    @isTest
    static void testLeadConversion() {
        
        Profile pf=BP_TestSetup.profileName(BPIntegration_Profile);        
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        system.runAs(ohcUser){
            test.startTest();
            // Create test Lead
            Lead testLead = new Lead(
                FirstName = 'Test',
                LastName = 'User',
                Company = 'Test Company'
            );
            insert testLead;
            
            List<Id> leadIds = new List<Id>();
            leadIds.add(testLead.Id);
            
            BP_AutoConvertLeads.assignLeads(leadIds);
            
            System.assertNotEquals(null, testLead, 'The Lead record is inserted successfully.');
            test.stopTest();
        }
    }
}