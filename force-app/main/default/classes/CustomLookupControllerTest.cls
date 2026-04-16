@isTest(seeAlldata=false)
public class CustomLookupControllerTest {
    
    @isTest
    private static void TestfetchRecords()
    {
         Account ac = new Account(name ='test');
        insert ac; 
        
        Test.startTest();
        CustomLookupController.fetchRecords('Account', 'name', 'te','');
        Test.stopTest();
    }
}