/**
@Classname :       B2C_KM_UpdateLocaleOnUserTest 
@Description :     This class is written to update selflookups on the product2 object after they are inserted or updated by informatica
@Author:           Ashish Gajbhiye
@Last Modified:    04/22/2016
**/
@isTest(seeAlldata=false)
private class B2C_KM_UpdateLocaleOnUserTest {
    @isTest static void getUserRecordTest() {
    
    test.startTest();
    
    Profile profileRec = [Select id, Name from Profile where Name='System Administrator'];
    
   List<User> UserList = new List<User>();
   /* User usr = New User();
    usr.LastName = 'User';
    usr.Username = 'test.user1.philips@philips.com';
    usr.Email = 'test.user@philips.com';
    usr.Alias = 'tu1'; 
    usr.CommunityNickname= 'tu11234561';
    usr.TimeZoneSidKey = 'America/Los_Angeles';
    usr.LocaleSidKey='en_US';
    usr.EmailEncodingKey= 'ISO-8859-1';
    usr.ProfileId = profileRec.id;
    usr.LanguageLocaleKey = 'en_US';
    usr.UserPermissionsKnowledgeUser = true;
    UserList.add(usr);
    */
        User usr = B2C_testdataUtility.getUserDataForSymptomCode();
         UserList.add(usr);
    B2C_KM_UpdateLocaleOnUser loc = new B2C_KM_UpdateLocaleOnUser();
    
    loc.UpdateLocale(UserList);
    system.assertEquals(usr.LastName , 'Testing');
        test.stopTest();
    
    }   
}