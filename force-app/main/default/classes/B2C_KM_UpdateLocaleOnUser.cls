/*
  @Classname :       B2C_KM_UpdateLocaleOnUser
  @Description :     This class is written to copying LocaleSidKey to Locale Text Field.
  @Author:           Ashish Gajbhiye
  @Last Modified:    21/04/2016
*/
public with sharing class B2C_KM_UpdateLocaleOnUser{
    public void UpdateLocale(List<User> UserList){
   
        Map<User,string> usrMap = new Map<User,string>();
        List<user> usrLst = new List<User>();
        for(User u:UserList){
            if(!usrMap.containskey(u) ){                 
                usrMap.put(u,u.LocaleSidKey);
            }
                usrMap.put(u,u.LocaleSidKey);
        }
            
        for(user u:usrMap.keyset() ){
            if(usrMap.get(u) == 'ar_SA')
            {
             u.Locale__c='ar_RW';
            }
          else
            {system.debug('u.Locale__c'+ u.Locale__c);
                if( u.Locale__c != 'en_AE' && u.Locale__c !='en_SA')
           			 u.Locale__c=usrMap.get(u);        
            }
        }

    }    
}