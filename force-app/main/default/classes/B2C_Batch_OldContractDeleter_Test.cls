@isTest
public class B2C_Batch_OldContractDeleter_Test {
   
    static testMethod void testMethod1() 
	{
		createtestData();
		Test.startTest();
			B2C_Batch_OldContractDeleter DelBatch = new B2C_Batch_OldContractDeleter();
			DataBase.executeBatch(DelBatch);

		Test.stopTest();
		//system.assertEquals(database.countquery('SELECT COUNT() FROM ServiceContract '),0);
	}
    static testMethod void testMethod2() 
    {
        createtestData();
        Test.startTest();
      
        B2C_Schedulable_OldContractDeleterBatch sche = new B2C_Schedulable_OldContractDeleterBatch();
        String sch = '0 0 23 * * ?'; system.schedule('Test Territory Check', sch, sche);
        Test.stopTest();
        //System.assertEquals('0 0 23 * * ?', sch);
    }
    static void createTestData(){
                date startDate = Date.newInstance(2025,11,05);
        date endDate = Date.newInstance(2025,11,05);    
        
		ServiceContract newServiceContract = new ServiceContract(Name = 'Sample Contract' ,StartDate = startDate, EndDate = endDate) ;
		insert 	newServiceContract;       
    }
}