/**
@Classname :       B2C_SendSMSControllerTest
@Description :     This test class is written to cover B2C_SendSMSController.
@Author:           Vishal
@Last Modified:    06/27/2014
**/

@isTest(SeeAllData=false)
public class B2C_SendSMSControllerTest{
    
    /**
    @Description: Test Method for method invoke.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void invokeTest() {
        Process.PluginRequest testRequest;
        testRequest = B2C_TestDataUtility.getSendSMSControllerData();
        B2C_SendSMSController testController = new B2C_SendSMSController();
        test.startTest();
            try{
                testController.invoke(testRequest);
            } catch (System.TypeException ex) {
                system.debug('Invokation Failed'+ ex);
            }
        test.stopTest();
    }
    
    /**
    @Description: Test Method for method describe.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void describeTest() {
        B2C_SendSMSController testController = new B2C_SendSMSController();
        test.startTest();
            testController.describe();
        test.stopTest();
    }
}