/**
@Classname :       B2C_ErrorLogTriggerDAO
@Description :     DAO class for error log 
@Author:           Sujit Nirkhe
* Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
6.5     05/11/2016  Sujit Nirkhe        Added error logging queue fetch menthod(US183069)
**/
public inherited sharing class B2C_ErrorLogTriggerDAO {
    // Start-Sujit Nirkhe-Added error assessment(US183069)
    public static list<Group> getErrorLogQueues()
    {
        return [SELECT DeveloperName,Id,Name,Type FROM Group WHERE Type = 'Queue' ];
    }
    public static Map<String , User> getUsersByEmail(Set<String> emailIds)
    {
        List<User> users = [SELECT Email,Id FROM User WHERE Email IN :emailIds];
        Map<String , User> userMap = new Map<String , User>();
        for(User u : users)
        {
            userMap.put(u.Email, u);
        }
        return userMap;
    }
    
    // End-Sujit Nirkhe-Added error assessment(US183069)
}