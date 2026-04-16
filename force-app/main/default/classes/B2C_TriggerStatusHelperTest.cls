/**
@Classname :      B2C_TriggerStatusHelperTest
@Description :    This class is written for Testing B2C_TriggerStatusHelper class.
@Author:          
@Created Date :   09/08/2017
@Modified by:      
@modified on:    
**/
@isTest(SeeAllData=false)

public class B2C_TriggerStatusHelperTest {

    static testMethod void TriggerStatusCheck(){
    
    String str='';
        Test.StartTest();
        {
            B2C_Set_Trigger_Status__c Setting1 = new B2C_Set_Trigger_Status__c();
            Setting1.Name='B2C_ServiceContractTrigger';
            Setting1.isTriggerActive__c=True;
            boolean var1,var2,var3;
            B2C_Set_Trigger_Status__c Setting2 = new B2C_Set_Trigger_Status__c();
            Setting2.Name='B2C_Service';
            Setting2.isTriggerActive__c=False;
            insert Setting2;
            
            var1=B2C_TriggerStatusHelper.IsTriggerEnabled(str);
            System.assertEquals(var1,True);
            
            var2=B2C_TriggerStatusHelper.IsTriggerEnabled(Setting2.Name);
            System.assertEquals(var2,False);
            
            var3=B2C_TriggerStatusHelper.IsTriggerEnabled('B2C_ServiceRoleTrigger');
            System.assertEquals(var3,True);
        }
    }
}