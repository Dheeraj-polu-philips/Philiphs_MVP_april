/**
@Classname :       B2C_MaskInactiveUsersTwoYears
@Description :     This class is Test Class.
@Author:           Sujit Nirkhe
@Last Modified:    23/10/2019
**/
@isTest 
public class B2C_MaskInactiveUsersTwoYearsTest {

    
    static testMethod void testMethod1() 
    {
        createtestData();
        Test.startTest();
      
        B2C_MaskInactiveUsersTwoYears obj = new B2C_MaskInactiveUsersTwoYears();
        DataBase.executeBatch(obj); 
            
        Test.stopTest();
    }
    static testMethod void testMethod2() 
    {
        createtestData();
        Test.startTest();
      
        B2C_MaskInactiveUsersTwoYearsSched sh1 = new B2C_MaskInactiveUsersTwoYearsSched();
        String sch = '0 0 23 * * ?'; system.schedule('Test Territory Check', sch, sh1);
        Test.stopTest();
    }
    static void createTestData(){
         User u = new User(
         ProfileId = [SELECT Id FROM Profile WHERE Name = 'Support Agent'].Id,
         LastName = 'last',
         Email = 'testser000@philips.com',
         Username = 'testser000@philips.com' + System.currentTimeMillis(),
         CompanyName = 'TEST',
         Title = 'title',
         Alias = 'alias',
         TimeZoneSidKey = 'America/Los_Angeles',
         EmailEncodingKey = 'UTF-8',
         LanguageLocaleKey = 'en_US',
         LocaleSidKey = 'en_US'
         
        );
        insert u;
    }
    
}