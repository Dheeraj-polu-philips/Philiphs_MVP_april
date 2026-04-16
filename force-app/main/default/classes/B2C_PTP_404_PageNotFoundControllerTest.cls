/*
 * This class contains unit tests for validating the behavior of Apex class B2C_PTP_404_PageNotFoundController
 * @Author: Prasun Dixit
 */

@isTest(seeAllData=false)
private class B2C_PTP_404_PageNotFoundControllerTest 
{
    public @isTest static void test_pagenotfound() 
    {
    B2C_PTP_404_PageNotFoundController inst = new B2C_PTP_404_PageNotFoundController();
    Test.startTest();
    inst.redirect_error();
    Test.stopTest();
    }
}