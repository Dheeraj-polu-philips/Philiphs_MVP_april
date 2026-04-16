@IsTest
class B2C_PTP_DeactivateCommunityUsersTest
{
    @TestSetup
    static void setup()
    {
        Id profileId =  [SELECT Id FROM Profile WHERE Name='Customer Community Login Profile'].Id;
        
        Account ac = new Account(name ='Rahul') ;
        insert ac; 
       
        Contact con = new Contact(LastName ='Sharma',AccountId = ac.Id);
        insert con; 
        
        B2C_PTP_UserDeactivation__c UsrCustomSetting = new B2C_PTP_UserDeactivation__c();
        UsrCustomSetting.All_Locale__c = TRUE;
        UsrCustomSetting.Days__c = '0' ;
        UsrCustomSetting.Email_IDs__c = 'rahulrijha+test20@gmail.com';
        UsrCustomSetting.Limit__c = '1';
        UsrCustomSetting.Locale__c  = 'ru_RU';
        UsrCustomSetting.Name = 'Test';
        insert UsrCustomSetting;
        
        List<User> UserList = new List<User>();
        User usr = New User();
        usr.LastName = 'User';
        usr.Username = 'rahul1+test20@gmail.com.community';
        usr.Email = 'rahulrijha+test20@gmail.com';
        usr.Alias = 'tu1'; 
        usr.CommunityNickname= 'tu11234561';
        usr.TimeZoneSidKey = 'America/Los_Angeles';
        usr.LocaleSidKey='en_US';
        usr.EmailEncodingKey= 'ISO-8859-1';
        usr.profileId = [SELECT Id,Name FROM Profile where Name = 'Customer Community Login Profile'].Id;
        usr.LanguageLocaleKey = 'en_US';
        usr.UserPermissionsKnowledgeUser = true;
        usr.isActive= TRUE;
        usr.ContactId = con.Id;
        UserList.add(usr);        
        Insert UserList; 

    }

    static testMethod void testMyBatch()
    {
        Test.startTest();
            B2C_PTP_DeactivateCommunityUsers UsrBatch= new B2C_PTP_DeactivateCommunityUsers();
            Database.executeBatch(UsrBatch); 
        Test.stopTest();
    }
}