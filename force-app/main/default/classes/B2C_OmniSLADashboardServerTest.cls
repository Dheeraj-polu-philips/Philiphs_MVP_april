/****************************************************************************************
* Create By     :   Wipro
* Create Date   :   28-May-2018
* Description   :   Test Class to call B2C_OmniSLADashboardServer class 

*****************************************************************************************/
@isTest
public class B2C_OmniSLADashboardServerTest {
    
    /**
@MethodName :       testServerMethods
@Description :   Method to test and cover all  the methods of B2C_OmniSLADashboardServer and LaunchDashboard Class.
@ReturnType:        void
**/ 
    @isTest
    public static  void testServerMethods()
    {
         PageReference pageRef = Page.B2C_OmniDashboardPage; // Add your VF page Name here
        pageRef.getParameters().put('countryCode', 'GB');
        B2C_Country_Buttons_Mapping__mdt metaDataRes = B2C_OmniSLADashboardServer.getCountryWiseDashboardSettings('GB');
        B2C_Country_Buttons_Mapping__mdt metaDataRes2 = B2C_OmniSLADashboardServer.getCountryWiseDashboardSettings(NULL);
        Test.setCurrentPage(pageRef);
        B2C_OmniSLADashboardServer slaObj = new B2C_OmniSLADashboardServer();
        if(metaDataRes != null)
        {
            B2C_OmniSLADashboardServer.OmniDashboardWrapper returnwrapperCare = B2C_OmniSLADashboardServer.getCalculationsButton(metaDataRes.Care_Button__c,Integer.valueOf(metaDataRes.SLA_Threshold__c));
            test.startTest();
            B2C_OmniSLADashboardServer.OmniDashboardWrapper returnwrapperOnline = B2C_OmniSLADashboardServer.getCalculationsButton(metaDataRes.Online_Button__c,Integer.valueOf(metaDataRes.SLA_Threshold__c));
            
            String but1 =    slaObj.onlineButtonValues('GB');
            String but2 =  slaObj.careButtonValues('GB');
            String but3 =  slaObj.proActiveButtonValues('GB');
			test.stopTest();
            //slaObj.refresh();
            String retString = '{"WaitingCount":0,"SLAPercent":0.0,"CountOfReceivedChats":0,"AbandonedPercent":0.0}';
            B2C_OmniSLADashboardServer.OmniDashboardWrapperOnline returnwrapperCare2 =B2C_OmniSLADashboardServer.getinWrapperForm(retString);
            system.assert(returnwrapperCare !=  null);
            system.assert(returnwrapperOnline !=  null);
        }
    }
    
}