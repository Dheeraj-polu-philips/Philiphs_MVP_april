/******
* @ClassName         : B2C_XC4SFDCRepOrderToSAPRepOrdTest
* @Description       : This class is the test class which is covering the code of B2C_XC4SFDCRepOrderToSAPRepOrd.
* @Author            : Jairaj Jadhav
Last Modified        : 26th June 2015
******/
@isTest
public with sharing Class B2C_XC4SFDCRepOrderToSAPRepOrdTest
{
    @isTest
    static void B2C_XC4SFDCRepOrderToSAPRepOrdTest()
    {
        B2C_XC4SFDCRepOrderToSAPRepOrd SAP = new B2C_XC4SFDCRepOrderToSAPRepOrd();
        B2C_XC4SFDCRepOrderToSAPRepOrd.updateRepOrdersInfoResponse_element updateRepOrdRes = new B2C_XC4SFDCRepOrderToSAPRepOrd.updateRepOrdersInfoResponse_element();
        B2C_XC4SFDCRepOrderToSAPRepOrd.WorkOrderWrapperObject woWrapperObj = new B2C_XC4SFDCRepOrderToSAPRepOrd.WorkOrderWrapperObject();
        B2C_XC4SFDCRepOrderToSAPRepOrd.createRepOrdersInfo_element createRepOrdinfo = new B2C_XC4SFDCRepOrderToSAPRepOrd.createRepOrdersInfo_element();
        B2C_XC4SFDCRepOrderToSAPRepOrd.createRepOrdersInfoResponse_element createRepOrdinfoRes = new B2C_XC4SFDCRepOrderToSAPRepOrd.createRepOrdersInfoResponse_element();
        B2C_XC4SFDCRepOrderToSAPRepOrd.updateRepOrdersInfo_element updateRepOrdinfo = new B2C_XC4SFDCRepOrderToSAPRepOrd.updateRepOrdersInfo_element();
        B2C_XC4SFDCRepOrderToSAPRepOrd.XC4_SFDC_SAPFIL_RepOrder_EXP_XC4_SFDC_SAPFIL_RepOrderHttpPort xc4sfdcSAP = new B2C_XC4SFDCRepOrderToSAPRepOrd.XC4_SFDC_SAPFIL_RepOrder_EXP_XC4_SFDC_SAPFIL_RepOrderHttpPort();
    }
}