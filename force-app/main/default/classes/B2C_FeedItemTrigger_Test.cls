@isTest
public class B2C_FeedItemTrigger_Test {

    @testsetup
    public static void test_setupmethod()
    {
        Contact c = B2C_TestDatafactoryClass.createcontact(true);
        FeedItem fitem =B2C_TestDatafactoryClass.createfeed(true,c.id) ;
        
    }
    @isTest
    Static void test_FeedItem()
    {
    Contact c = B2C_TestDatafactoryClass.createcontact(true);
        FeedItem fitem =B2C_TestDatafactoryClass.createfeed(true,c.id) ;
        List<FeedItem>  fdlst = new List<FeedItem>();
        fdlst.add(fitem);
    Test.starttest();
    //String s = 'Test';
    //System.debug('Test String ***' +s +'*** '+ trigger.new[0]);
    B2C_TriggerToStopMaliciousFilesService.stopMaliciousChatterFileUpload(fdlst);    
    Test.stoptest();
    }
 
    
}