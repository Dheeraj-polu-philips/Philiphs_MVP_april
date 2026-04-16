/**
@Classname :       B2C_UserDAOTest
@Description :     This test class is written to cover UserDAO class. 
@Author:           Subhrajyoti
@Last Modified:    03/25/2015
**/
@isTest(SeeAllData=false)
public class B2C_UserDAOTest
{
    static TestMethod void getUserRecordTest() 
    {
        B2C_UserDAO.getcurrentuser();
        B2C_UserDAO.getCurrentUserId();
        B2C_UserDAO.getintegrationagentprofileid();
        B2C_UserDAO.getIntegrationAgentProfileInfo();
        B2C_UserDAO.getCurrentUserInfo(Label.B2C_Admin_User_Id);
        B2C_UserDAO.getSystemAdminInfo();
    }  
    static TestMethod void getCurrentUserId()
    {
        Id userId = Label.B2C_Admin_User_Id;
        User usrObj = [Select id, Name from User where Id = :userId];
       system.assertequals(usrObj.Name, 'Admin User' , 'user matched');
    }
}