/**
* @Author  : Sayali J
* @Date : 31/10/2023
* @Project: Oral Health care
* @Description  : Test class for BP_AssignPermissionSetCtrl class
* */
@isTest
public class BP_AssignPermissionSetCtrlTest {
    static testMethod void testName()
    {
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName', 'LastName', pf.Id);
        insert ohcDACHUser;        
        system.runAs(ohcDACHUser)
        {
            Test.startTest();
            Profile profle = [select id from profile where name = 'BP_Sales Agent'];
            List<User> userToInsert = new List<User>();
            for (integer l = 0; l < 5; l++)
            {
                user usr = new user();
                usr.LASTNAME = 'test User2' + l;
                usr.USERNAME = 'TestUser2@' + l + 'testing.com';
                usr.EMAIL = 'testuser2@' + l + 'testing.com';
                usr.ALIAS = 'test2' + l;
                usr.COMMUNITYNICKNAME = 'test.user2.l' + l;
                usr.PROFILEID = profle.ID;
                usr.ISACTIVE = true;
                usr.TIMEZONESIDKEY = 'America/Chicago';
                usr.LOCALESIDKEY = 'en_US';
                usr.EMAILENCODINGKEY = 'UTF-8';
                usr.LANGUAGELOCALEKEY = 'en_US';
                userToInsert.add(usr);
            }
            insert userToInsert;   
            
            List<PermissionSet> perSetToInsert = new List<PermissionSet>{
                new PermissionSet (Name = 'BP_Test1',Label = 'BP_Test1'),
                    new PermissionSet (Name = 'BP_king',Label = 'BP_king')    
                    }; 
                        insert perSetToInsert;   
            
            
            List<Id> usrIdList = new List<Id>();
            for(User u : userToInsert){
                usrIdList.add(u.id);
            }
            
            List<Id> perSetIdList = new List<Id>();
            for(PermissionSet ps : perSetToInsert){
                perSetIdList.add(ps.id);
            }
            BP_AssignPermissionSetCtrl.InputVariables wrapVar = new BP_AssignPermissionSetCtrl.InputVariables();
            wrapVar.userIdList = usrIdList;
            wrapVar.PerSetIdList =perSetIdList;
            
            List< BP_AssignPermissionSetCtrl.InputVariables > s = new List< BP_AssignPermissionSetCtrl.InputVariables>();
            s.add(wrapVar);
            BP_AssignPermissionSetCtrl.assignPermissionSet(s);
            Test.stopTest();
        }
    }
}