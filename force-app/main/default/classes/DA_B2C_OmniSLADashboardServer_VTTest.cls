/*===================================================================================
* Class :           DA_B2C_OmniSLADashboardServer_VTTest 
* Author :          Anustup Biswal
* Version :         1.0
* Description :     Test class to call DA_B2C_OmniSLADashboardServer_VT class
* Created Date :    30-September-2020
* Iteration :       1
* Date Modified             Modified By             Description of the update

 

==================================================================================*/
@isTest
public class DA_B2C_OmniSLADashboardServer_VTTest {
    
    /**
@MethodName :       testServerMethods
@Description :   Method to test and cover all  the methods of DA_B2C_OmniSLADashboardServer_VT and LaunchDashboard Class.
@ReturnType:        void
**/ 
    @isTest
    public static void testServerMethods()
    {
        DA_B2C_OmniSLADashboardServer_VT.OmniDashboardWrapperOnline wrap=new  DA_B2C_OmniSLADashboardServer_VT.OmniDashboardWrapperOnline();
        wrap.SLAPercent = 0;
        wrap.WaitingCount = 0;
        wrap.CountOfReceivedChats = 0;
        wrap.AbandonedPercent = 0;
        String wrapStr = System.JSON.serialize(wrap);
        DA_B2C_OmniSLADashboardServer_VT.OmniDashboardWrapperOnline wrap2 = DA_B2C_OmniSLADashboardServer_VT.getinWrapperForm(wrapStr);
        List<String> countrylist = DA_B2C_OmniSLADashboardServer_VT.getCountries();
        String careVals = DA_B2C_OmniSLADashboardServer_VT.getWrapCare('GB');
        String onlineVals = DA_B2C_OmniSLADashboardServer_VT.getWrapOnline('GB');
        String proacVals = DA_B2C_OmniSLADashboardServer_VT.getwrapProactive('GB','GB');
        List<String> wraplist = DA_B2C_OmniSLADashboardServer_VT.getWrapCareOnlineProactive('GB');
        B2C_Country_Buttons_Mapping__mdt metaDataRes = DA_B2C_OmniSLADashboardServer_VT.getCountryWiseDashboardSettings('GB');
        Test.startTest();
        DA_B2C_OmniSLADashboardServer_VT.OmniDashboardWrapper returnwrapperCare = DA_B2C_OmniSLADashboardServer_VT.getCalculationsButton(metaDataRes.DA_Care_Button__c,Integer.valueOf(metaDataRes.SLA_Threshold__c),wrapStr);
        DA_B2C_OmniSLADashboardServer_VT.OmniDashboardWrapper returnwrapperProactive = DA_B2C_OmniSLADashboardServer_VT.getCalculationsButton(metaDataRes.DA_Proactive_Button__c,Integer.valueOf(metaDataRes.SLA_Threshold__c),wrapStr);
        DA_B2C_OmniSLADashboardServer_VT.OmniDashboardWrapper returnwrapperOnline = DA_B2C_OmniSLADashboardServer_VT.getCalculationsButton(metaDataRes.DA_Online_Button__c,Integer.valueOf(metaDataRes.SLA_Threshold__c),wrapStr);
        system.assert(returnwrapperCare !=  null);
        system.assert(returnwrapperProactive !=  null);
        system.assert(returnwrapperOnline !=  null);
        Test.stopTest();
    }
    
}