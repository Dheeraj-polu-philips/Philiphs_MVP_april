@isTest
public class BVA_DatasetGeneratorTest {
    
    static testmethod void test1() {
        // startTest/stopTest block to force async processes 
        //   to run in the test.
        Test.startTest();        
        System.enqueueJob(new BVA_DatasetGenerator());
        Test.stopTest();
    }
    
}