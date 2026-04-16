/**
 * @description This method to unit test WCClaimStatusHistory class.
 */
@isTest
public class WC_WrapperForPO_Test {
     @isTest
    static void test_WC_WrapperForPO() {
        test.starttest();
        WC_WrapperForPO wrapobj=new WC_WrapperForPO(1.0,1.0,1.0,1.0);
        wrapobj.addValues(wrapobj);
        String retStr=wrapobj.toString();
        system.assertequals(retStr!=null,true,'Success');
        test.stoptest();
    }

}