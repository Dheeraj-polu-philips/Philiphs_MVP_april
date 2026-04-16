/*===================================================================================
* Class  :          WC_UserAutoOnboardingController
* Author :          Tarun Prasad (LTIMindtree)
* Version :         1.0
* Description :     To create community user for WCMS application.
* Created Date :    26-Mar-2024
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
/**
 * @description :   This class is used to create community user for WCMS application.
 * It contains two future method to create & update the user.
 * In case of failure/exception to create/update the user, this class will insert an error log record to
 * WC_Error_Log__c object.
 */
public without sharing class WC_UserAutoOnboardingController {
    public static final String COMMUNITY_EMAILCODE = 'ISO-8859-1';
    public static final String COMMUNITY_TIMEZONE = 'Europe/London';

/**
 * @description :   This future method is used to create a community user.
 * @param :         contactIdList - List of contact Ids.
 * @return :        void
 */
    @Future
    public static void createUser(List<Id> contactIdList) {
        Database.SaveResult[] results = new Database.SaveResult[]{};
        try{
            List<Contact> contactList = [SELECT Id, FirstName, LastName, Email, Contact_Status__c,Account.WC_Country__c, 
                                     WC_Language__c, WC_Locale__c, WC_Role__c, WC_WCMS_Contact__c, CurrencyIsoCode
                                     FROM Contact where Id IN :contactIdList];                                     
            if(contactList.isEmpty()) {
                return;
            } else {
                Map<String,Id> profileMap = getProfileId(contactList);
                List<User> userToInsert = new List<User>();
                for(Contact contact : contactList){
                    User newuser = new User();
                        newuser.FirstName = contact.FirstName;
                        newuser.LastName = contact.LastName;
                        newuser.Email = contact.Email;
                        newuser.Username = contact.Email + '.wcms';
                        newuser.ProfileId = profileMap.get(contact.WC_Role__c);
                        newuser.IsActive = contact.Contact_Status__c == 'Active' ? true : false;                                       
                        if(contact.Firstname != null && contact.FirstName.length() >= 3 && contact.LastName.length() >= 3 ){
                            newuser.Alias = contact.Firstname.substring(0,3) + contact.LastName.substring(0,3);
                        } else if(contact.Firstname != null && contact.Firstname.length() < 3 && contact.LastName.length() >= 3) {
                            newuser.Alias = contact.Firstname + contact.LastName.substring(0,3);
                        } 
                         else if(contact.Firstname == null && contact.LastName.length() >= 3 ){
                            newuser.Alias = contact.LastName.substring(0,3);
                        } else {
                            newuser.Alias = contact.LastName;
                        }
                        newuser.ContactId = contact.Id;
                        newuser.LanguageLocaleKey = contact.WC_Locale__c;
                        newuser.LocaleSidKey = contact.WC_Locale__c;
                        newuser.EmailEncodingKey = COMMUNITY_EMAILCODE;
                        newuser.CurrencyIsoCode = contact.CurrencyIsoCode;
                        newuser.TimeZoneSidKey = COMMUNITY_TIMEZONE;
                    userToInsert.add(newuser);
                }
                if(!userToInsert.isEmpty()){
                    results = Database.insert(userToInsert,false);
                }     
            }                                          
        } catch(Exception ex){
            System.debug('Exception occured while inserting user' + ex.getMessage());
            WC_ErrorLoggerClass.createErrorLog('WCMSCommunity','NA','WC_UserAutoOnboardingController',ex,'NA',null,'UserCreate');
        }
    }
/**
 * @description :   This future method is used to update the community user.
 * @param :         contactIdList - List of contact Ids.
 * @return :        void
 */
    @Future
    public static void updateUserDetails(List<Id> contactIdList) {
        Database.SaveResult[] results = new Database.SaveResult[]{};
        try{
            List<Contact> contactList = [SELECT Id, FirstName, LastName, Email, Contact_Status__c,Account.WC_Country__c, 
                                     WC_Language__c, WC_Locale__c, WC_Role__c, WC_WCMS_Contact__c, CurrencyIsoCode
                                     FROM Contact where Id IN :contactIdList];                                     
            List<User> userList = new List<User>();
            userList = [SELECT id, FirstName, LastName, Email, Username, ProfileId, Profile.Name,
                        IsActive, ContactId, LanguageLocaleKey, LocaleSidKey, CurrencyIsoCode
                        FROM User where contactId IN :contactIdList];
            Map<Id,User> userMap = new Map<Id,User>();
            if(!userList.isEmpty()) {
                for(User u :userList){
                    userMap.put(u.contactId,u);
                }
            }
            if(contactList.isEmpty()) {
                return;
            } else {
                Map<String,Id> profileMap = getProfileId(contactList);
                List<User> userToUpdate = new List<User>();
                for(Contact contact :contactList){
                    if(userMap.containsKey(contact.Id)){
                        User existingUser = userMap.get(contact.Id);    
                        if(contact.FirstName != existingUser.FirstName) {
                            existingUser.FirstName = contact.FirstName;
                        }                    
                        if(contact.LastName != existingUser.LastName) {
                            existingUser.LastName = contact.LastName;
                        }                
                        existingUser.IsActive = contact.Contact_Status__c == 'Active' ? true : false;    
                        if(contact.Email != existingUser.Email) {
                            existingUser.Email = contact.Email;
                        }
                        if(contact.WC_Role__c != existingUser.Profile.Name) {
                            existingUser.ProfileId = profileMap.get(contact.WC_Role__c);
                        }                
                        if(contact.CurrencyIsoCode != existingUser.CurrencyIsoCode) {
                            existingUser.CurrencyIsoCode = contact.CurrencyIsoCode;
                            existingUser.DefaultCurrencyIsoCode = contact.CurrencyIsoCode;
                        }
                        if(contact.WC_Language__c != existingUser.LanguageLocaleKey) {
                            existingUser.LanguageLocaleKey = contact.WC_Locale__c;
                        }    
                        if(contact.WC_Locale__c != existingUser.LocaleSidKey) {                            
                            existingUser.LocaleSidKey = contact.WC_Locale__c;
                        }            
                        userToUpdate.add(existingUser);
                    }
                }
                if(!userToUpdate.isEmpty()) {
                    results = Database.update(userToUpdate,false);
                }
            }
        } catch(Exception ex){
            System.debug('Exception occured while updating user' + ex.getMessage());
            WC_ErrorLoggerClass.createErrorLog('WCMSCommunity','NA','WC_UserAutoOnboardingController',ex,'NA',null,'UserUpdate');
        }
    }   
/**
 * @description :   This method is used to get the profule Id based on the contact role.
 * @param :         contactIdList - List of contact Ids.
 * @return :        Map of profile Ids.
 */            
    public static Map<String,Id> getProfileId(List<Contact> conList){
        Set<String> conRole = new Set<String>();
        Map<String,Id> profileMap = new Map<String,Id>();
        for(Contact con : conList){
            conRole.add(con.WC_Role__c);
        }
        for(Profile p : [SELECT Id, Name FROM Profile where Name IN :conRole]){
            profileMap.put(p.Name,p.Id);
        }
        return profileMap;
    }                                
}