@isTest
private class ProductTestRegistrationsDelete_Tracker {
    @isTest
    static void testDeleteProductTestRegis() {
        
		Test.startTest();
        	ProductTestRegistrationsDelete_Batch batch = new ProductTestRegistrationsDelete_Batch();
        	Database.executeBatch(batch) ;
        Test.StopTest();
    } 
}