/*****************************************************************************************************************************
  @Author  : Hrishikesh Upadhye
* @Date : 27-May-2025
* @Project: Oral Health care
* @Description  : Test class for BP_DedicatedFunctionalOfficeTrigger and BP_DedicatedFunctionalOfficeHandler 
* @Test Class : BP_DedicatedFunctionalOfficeTriggerTest
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0		    Hrishikesh Upadhye		27-May-2025		 Initial
*****************************************************************************************************************************/
@isTest
public class BP_DedicatedFunctionalOfficeTriggerTest {
    public static final String emailStr = 'testcheck@test.com';
    public static final String NAM_MARKET = 'NAM';
    public static final String timeSlot1 = '09:00 - 12:00 Hrs';
    public static final String timeSlot2 = '13:00 - 17:00 Hrs';
    public static final String MONDAY_STR = 'Monday';
    public static final String TUESDAY_STR ='Tuesday';
    
    
    
	@isTest
    public static void testMethod1(){
        Profile pfIntergration=BP_TestSetup.profileName('BP_OHC Integration Agent');        
        
        User integrationUser = BP_TestSetup.createUser('Task', 'Test',pfIntergration.Id );
        integrationUser.BP_Market__c = NAM_MARKET;
        insert integrationUser;
        System.runAs(integrationUser){
            List<Account> accountList= BP_TestSetup.ohcAccount();
            
            // Add a new Account to the list with specified attributes.
                accountList.add(new Account(
                Name='OHC Account Test', BillingPostalCode='37010-4332',
                BP_is_OHC_Account__c=true, BillingCountry='United States',
                BillingCity='New York', BillingCountryCode='US',
                BP_Market__c=NAM_MARKET
            )); 
            
            // Add another Account to the list with different attributes.
            accountList.add(new Account(
                Name='OHC Account Test1', BillingPostalCode='37010-4334',
                BP_is_OHC_Account__c=true, BillingCountry='United States',
                BillingCity='New York', BillingCountryCode='US',
                BP_Market__c=NAM_MARKET
            ));
            insert accountList ;
            
            contact con = new contact(lastName='test', accountID=accountList[0].id, email=emailStr);
            
            // Insert the Contact object into the database
            insert con;
            Test.startTest();
            BP_Dedicated_Functional_Office__c dfo = new BP_Dedicated_Functional_Office__c(BP_Office_Name__c=accountList[0].id,
                                                                                         BP_Associated_DP__c=con.Id,
                                                                                         BP_Working_Days__c=MONDAY_STR,
                                                                                         BP_Working_Hours__c = timeSlot1);
            insert dfo;
            BP_Dedicated_Functional_Office__c dfo8 = new BP_Dedicated_Functional_Office__c(BP_Office_Name__c=accountList[0].id,
                                                                                         BP_Associated_DP__c=con.Id,
                                                                                         BP_Working_Days__c=MONDAY_STR,
                                                                                         BP_Working_Hours__c = timeSlot2);
            Database.SaveResult result4 = Database.insert(dfo8, false);
        	System.assertEquals(System.Label.BP_DedicatedFunctionalOffices_Error_Msg4,result4.getErrors()[0].getMessage());
            BP_Dedicated_Functional_Office__c dfo1 = new BP_Dedicated_Functional_Office__c(BP_Office_Name__c=accountList[0].id,
                                                                                         BP_Associated_DP__c=con.Id,
                                                                                         BP_Working_Days__c=TUESDAY_STR,
                                                                                         BP_Working_Hours__c = timeSlot1);
            Database.SaveResult result = Database.insert(dfo1, false);
        	System.assertEquals(System.Label.BP_DedicatedFunctionalOffices_Error_Msg1,result.getErrors()[0].getMessage());
            BP_Dedicated_Functional_Office__c dfo2 = new BP_Dedicated_Functional_Office__c(BP_Office_Name__c=accountList[1].id,
                                                                                         BP_Associated_DP__c=con.Id,
                                                                                         BP_Working_Days__c=MONDAY_STR,
                                                                                         BP_Working_Hours__c = timeSlot2);
            insert dfo2;
            BP_Dedicated_Functional_Office__c dfo3 = new BP_Dedicated_Functional_Office__c(BP_Office_Name__c=accountList[2].id,
                                                                                         BP_Associated_DP__c=con.Id,
                                                                                         BP_Working_Days__c=MONDAY_STR,
                                                                                         BP_Working_Hours__c = timeSlot1);
            Database.SaveResult result2 = Database.insert(dfo3, false);
            System.assertEquals(System.Label.BP_DedicatedFunctionalOffices_Error_Msg2,result2.getErrors()[0].getMessage());

            BP_Dedicated_Functional_Office__c dfo4 = new BP_Dedicated_Functional_Office__c(BP_Office_Name__c=accountList[2].id,
                                                                                         BP_Associated_DP__c=con.Id,
                                                                                         BP_Working_Days__c=TUESDAY_STR,
                                                                                         BP_Working_Hours__c = timeSlot1);
            insert dfo4;
            BP_Dedicated_Functional_Office__c dfo5 = new BP_Dedicated_Functional_Office__c(BP_Office_Name__c=accountList[3].id,
                                                                                         BP_Associated_DP__c=con.Id,
                                                                                         BP_Working_Days__c=TUESDAY_STR,
                                                                                         BP_Working_Hours__c = timeSlot2);
            insert dfo5;
            BP_Dedicated_Functional_Office__c dfo6 = new BP_Dedicated_Functional_Office__c(BP_Office_Name__c=accountList[4].id,
                                                                                         BP_Associated_DP__c=con.Id,
                                                                                         BP_Working_Days__c='Friday',
                                                                                         BP_Working_Hours__c = timeSlot1);
            insert dfo6;
            BP_Dedicated_Functional_Office__c dfo7 = new BP_Dedicated_Functional_Office__c(BP_Office_Name__c=accountList[5].id,
                                                                                         BP_Associated_DP__c=con.Id,
                                                                                         BP_Working_Days__c='Friday',
                                                                                         BP_Working_Hours__c = timeSlot2);
            Database.SaveResult result6 = Database.insert(dfo7, false);
            System.assertEquals(System.Label.BP_DedicatedFunctionalOffices_Error_Msg3,result6.getErrors()[0].getMessage());
            Test.stopTest();
        }
    }
}