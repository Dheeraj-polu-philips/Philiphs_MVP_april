/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   09-Jul-2018
* Description   :   Test Class for CustomChatWindowController
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Pavan ME          09-Jul-2018       Created  
*****************************************************************************************/
//Class to display agent details in Chat page
@isTest
public class B2C_CustomChatWindowController_Test {
	@isTest
    public static void CustomChatWindowController()
    {
        Group testGroup = new Group(Name='test group', Type='Queue');
		insert testGroup;
        
        User u = new User(
         ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
         LastName = 'last',
         Email = 'Pavan000@mail.com',
         Username = 'Pavan000@amamama.com' + System.currentTimeMillis(),
         CompanyName = 'TEST',
         Title = 'title',
         Alias = 'alias',
         TimeZoneSidKey = 'America/Los_Angeles',
         EmailEncodingKey = 'UTF-8',
         LanguageLocaleKey = 'en_US',
         LocaleSidKey = 'en_US'
    	);
        
        insert u;
        
        test.startTest();
        B2C_CustomChatWindowController.getwaittime(u.Id);
        B2C_CustomChatWindowController.getImage(u.Id);
        B2C_CustomChatWindowController.getName(u.Id);
        
        test.stopTest();
        
        system.assertEquals(u.CompanyName, 'TEST', 'Success');
    }
}