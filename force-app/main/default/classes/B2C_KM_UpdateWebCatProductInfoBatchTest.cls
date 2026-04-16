/**
@Classname :       B2C_KM_UpdateWebCatProductInfoBatchTest
@Description :     This class is written to cover the code for B2C_KM_UpdateWebCatProductInfoBatch.
@Author:           Meeta Pramanik
@Last Modified:    05/25/2016
**/
@isTest(seeAlldata=false)
public class B2C_KM_UpdateWebCatProductInfoBatchTest{
        @testSetup static void setupTestData() {
            List<Product2> Product2List=Test.loadData(Product2.sObjectType,'ProductData');  

    }
        @isTest
        public static void testwebcat(){
        test.StartTest();
            B2C_KM_UpdateWebCatProductInfoBatch batch = new B2C_KM_UpdateWebCatProductInfoBatch ();
            ID batchprocessid = Database.executeBatch(new B2C_KM_UpdateWebCatProductInfoBatch(),1000);
            B2C_KM_UpdateWebCatProductInfo_Schedule sh1 = new B2C_KM_UpdateWebCatProductInfo_Schedule();
            String sch = '0 0 23 * * ?'; system.schedule('Test WebCat Product Check', sch, sh1); 
        test.StopTest();
    }
}