/*****************************************************************************************************************************
  @Author  : Hrishikesh Upadhye
* @Date : 03-Sep-2025
* @Project: Oral Health care
* @Description  : This class is used as test class for BP_SignUpFormController. 
* @Test Class : BP_SignUpFormControllerTest
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0		    Hrishikesh Upadhye		03-Sep-2025		 Initial
*****************************************************************************************************************************/
@isTest
public class BP_SignUpFormControllerTest {
    static string integrationProfile = 'BP_OHC Integration Agent';
        static string NAM_Market = 'NAM';

    @isTest static void testValidEvent() {
        Profile pf=BP_TestSetup.profileName(integrationProfile);        
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        insert ohcUser;
        system.runAs(ohcUser)
        {
            Account acc = BP_TestSetup.businessAccRec('Test Acc', 'NAM','US');
            acc.BillingStreet = 'Street 1';
            acc.BillingCity = 'Chicago';
            acc.BP_PowerCerv_Account_Id__c = '100914734';
            insert acc;
        }
        
        Test.startTest();
        BP_SignUpFormController.checkAccountExists('100914734');
        BP_SignUpFormController.checkAccountExists('100914735');
            
        Test.stopTest();
               
        // Verify that a survey was created by a trigger.
        List<Account> accList = [SELECT Id FROM Account];
        // Validate that this survey was found
        System.assertEquals(1, accList.size());
    }

}