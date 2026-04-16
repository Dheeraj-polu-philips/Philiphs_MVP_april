/**
@Classname :       B2C_SendSMSServiceTest
@Description :     This test class is written to cover B2C_SendSMSService.
@Author:           Vishal
@Last Modified:    06/27/2014
**/

@isTest(SeeAllData=false)
public class B2C_SendSMSServiceTest{
    
    /**
    @Description: Test Method for method smsSMS.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void sendSMSTest() {
        List<B2C_Send_SMS__c> smsCustomSettings = new List<B2C_Send_SMS__c>();
        String recipient = '123456789';
        String Message = '987654321';
        smsCustomSettings = B2C_TestDataUtility.getSMSCustomSetting();
        test.startTest();
            insert smsCustomSettings;
            try {
                B2C_SendSMSService.sendSMS(recipient , Message );
            } catch (System.TypeException ex) {
                system.debug('SendSMS Failed'+ ex);
            }
        test.stopTest();
    }
}