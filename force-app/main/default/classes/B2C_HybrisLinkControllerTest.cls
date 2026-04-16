@isTest
public class B2C_HybrisLinkControllerTest {
    
    @isTest
    static void testMethod1() {
        Test.StartTest(); 
        List<Case> casList = new List<Case>();
        Case cas = new Case();
        cas.subject = 'test';
        casList.add(cas);
        PageReference pageRef = Page.B2C_HybrisLaunchPage;
        Test.setCurrentPage(pageRef);
        ApexPages.StandardSetController sc = new ApexPages.StandardSetController(casList);
        B2C_HybrisLinkController ac = new B2C_HybrisLinkController(sc);
        ac.appNameMethod();
        Test.StopTest(); 
    }
}