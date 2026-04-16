/**
@Classname :       B2C_UserDAO
@Description :     This class is written to perform query/DML operation on user Object.
@Author:           Subhrajyoti
@Last Modified:    03/25/2015
**/

public with sharing class B2C_UserDAO 
{
    /**
    @Description: Queries the  current user on User Object
    @Return:      User Object
    **/
    
    // Modified for US222898 by Anjali Shukla
    public static User currentuser = new User();
    public static Id oldUserId;
    public static list<profile> integrationAgentProfileList = new List<profile>();
    
    public static User getcurrentuser() {
           
           Id userId = userinfo.getuserid();
            try{
            if(userId != oldUserId){
                
            currentuser = [Select id,name,profile.name from User where id =:userinfo.getuserid() ];
              oldUserId = userinfo.getuserid();
            }
           
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return currentuser;
    }
    //Modified for US254996 by Namrata Bhatt
    public static id getCurrentUserId() {
           //SOQL Optimization
           Id userId = Label.B2C_Admin_User_Id;
           //[select id from user where name =: 'Admin User'].id;
            
        return userId;
    }
    
    public static id getintegrationagentprofileid() {
        //SOQL Optimization
        return  System.Label.B2C_IntegrationAgentProfileId;
    }
    
      // Modified for US222898 by Anjali Shukla
     public static list<profile> getIntegrationAgentProfileInfo() {
  
      try {
          if(integrationAgentProfileList.size() < 1){
            integrationAgentProfileList = [SELECT Id,Name FROM Profile WHERE Name =:Label.B2C_Integration_Agent Limit 1];
          }
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
         return integrationAgentProfileList ;
     }
     
      public static list<user> getCurrentUserInfo(id userId) {
     list<user> userList = new List<user>();
      try {
            userList = [select Id,ProfileID from user where id=:UserId limit 1];
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
         return userList;
     }
     public static list<profile> getSystemAdminInfo() {
     list<profile> SystemAdminList = new List<profile>();
      try {
            SystemAdminList= [SELECT Id,Name FROM Profile WHERE Name =:Label.B2C_SystemAdmin Limit 1];
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
         return SystemAdminList;
     }
      
}