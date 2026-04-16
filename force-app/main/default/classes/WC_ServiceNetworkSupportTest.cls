/*
* Description   -  Test Class for WC_ServiceNetworkSupport    Date
* ---------------------------------------------------------------------------
* @author           Sanjay Jangid				            21-12-2024
* @version          1.0						
* @Created By       Sanjay Jangid
* Modified By       			            
* ---------------------------------------------------------------------------
* 
*/
@isTest
public class WC_ServiceNetworkSupportTest {
	 @isTest static void getBRResultTest1(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
        Test.StartTest();
	    String result = WC_ServiceNetworkSupport.getMD5Hash();
        boolean isTechProfile = WC_ServiceNetworkSupport.getProfileName();    
        System.assertEquals(result!=null, true);
        System.assertEquals(isTechProfile,true);    
        Test.StopTest();
        }
    }
}