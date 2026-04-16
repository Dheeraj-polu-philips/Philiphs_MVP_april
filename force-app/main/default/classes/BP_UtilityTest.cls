/*****************************************************************************************************************************
* @Author  : Hrishikesh Upadhye
* @Date : 06-Aug-2025
* @Project: Oral Health care
* @Description  : This class is an test class for BP_Utility in OHC. 
* @Test Class : BP_UtilityTest
History
VERSION     AUTHOR                  DATE             DETAIL 
1.0		    Hrishikesh Upadhye		06-Aug-2025		 Initial
*****************************************************************************************************************************/
@isTest
public class BP_UtilityTest {
    static string BPIntegration_Profile = 'BP_OHC Integration Agent';
    static string NAM_MARKET = 'NAM';
    static testmethod void test_exception(){
        Profile pf=BP_TestSetup.profileName(BPIntegration_Profile);        
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        insert ohcUser;
        system.runAs(ohcUser)
        {
            Test.StartTest();
            string errMsg = 'Error occurred' ;
            BP_Utility.captureErrorLog('Class Name',errMsg,'update method','','');
            Test.StopTest();
        }
        
    }

}