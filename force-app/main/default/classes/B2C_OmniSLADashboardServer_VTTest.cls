/****************************************************************************************
* Create By     :   Sujit    
* Create Date   :   06-June-2020
* Description   :   Test Class to call B2C_OmniSLADashboardServer_VT class 

*****************************************************************************************/
@isTest
public class B2C_OmniSLADashboardServer_VTTest {
    
    /**
@MethodName :       testServerMethods
@Description :   Method to test and cover all  the methods of B2C_OmniSLADashboardServer_VT and LaunchDashboard Class.
@ReturnType:        void
**/ 
    @isTest
    public static void testServerMethods()
    {
        B2C_OmniSLADashboardServer_VT.OmniDashboardWrapperOnline wrap=new  B2C_OmniSLADashboardServer_VT.OmniDashboardWrapperOnline();
        wrap.SLAPercent = 0;
        wrap.WaitingCount = 0;
        wrap.CountOfReceivedChats = 0;
        wrap.AbandonedPercent = 0;
        String wrapStr = System.JSON.serialize(wrap);
        B2C_OmniSLADashboardServer_VT.OmniDashboardWrapperOnline wrap2 = B2C_OmniSLADashboardServer_VT.getinWrapperForm(wrapStr);
        List<String> countrylist = B2C_OmniSLADashboardServer_VT.getCountries();
        String careVals = B2C_OmniSLADashboardServer_VT.getWrapCare('GB');
        String onlineVals = B2C_OmniSLADashboardServer_VT.getWrapOnline('GB');
        String proacVals = B2C_OmniSLADashboardServer_VT.getwrapProactive('GB','GB');
        List<String> wraplist = B2C_OmniSLADashboardServer_VT.getWrapCareOnlineProactive('GB');
        B2C_Country_Buttons_Mapping__mdt metaDataRes = B2C_OmniSLADashboardServer_VT.getCountryWiseDashboardSettings('GB');
        B2C_OmniSLADashboardServer_VT.OmniDashboardWrapper returnwrapperCare = B2C_OmniSLADashboardServer_VT.getCalculationsButton(metaDataRes.Care_Button__c,Integer.valueOf(metaDataRes.SLA_Threshold__c),wrapStr);
        Test.startTest();
        B2C_OmniSLADashboardServer_VT.OmniDashboardWrapper returnwrapperOnline = B2C_OmniSLADashboardServer_VT.getCalculationsButton(metaDataRes.Online_Button__c,Integer.valueOf(metaDataRes.SLA_Threshold__c),wrapStr);
        system.assert(returnwrapperCare !=  null);
        system.assert(returnwrapperOnline !=  null);
        Test.stopTest();
    }
    
}