/**
* @ClassName : B2B2C_ContactTriggerHelper
* @Description : Helper class for ContactTrigger
* @Author : Preeti Khond  
* @CreateDate: 29/06/2017    
* #############Change Log#############
*  Modified by     Version     Change Date   Change Description
*  Preeti      2.0      10/08/2017   US255897: Prevent Duplication of XCellentCare Portal Users
**/
public class B2B2C_ContactTriggerHelper {
    Public Static List<User> newUsers = new List<User>();  //list of new users to insert
    Public Static Map<String,Id> profileNameIdMap = new Map<String,Id>(); //community licenses profiles Name and Id map
    Public Static Id loggedInUserId = UserInfo.getUserId();
    /***** US254780: This method will create a Community User for the validated Contacts***/
    Public Static void createCommunityUser(List<Contact> newContacts){
        if( B2B2C_Utility.isExecuting ){
            /** if was executed during the same context avoid recursion **/ 
            return;
        }
        B2B2C_Utility.isExecuting = true; 
        
        List<Contact> contactsToUpdate = new List<Contact>(); //list of contacts to Update the value for field User_Certified__c
        Map<String,List<User>> contactEmailToUsersMap = new Map<String,List<User>>(); //holds Email and list of users
        Set<String> portalProfileIdSet = new Set<String>();
        Set<String> newContactsEmailSet = new Set<String>();
        /**get the Profiles Name,Id with Community Plus License**/      
        List<Profile> portalProfiles = [select Id,Name from Profile where UserLicense.Name IN :B2B2C_Utility.communityLicenseNames];
        //US279806 : Added the profile labels and used to map the profile with role selected intpo Picklist
        for(Profile p:portalProfiles){
            if(p.Name.contains(label.B2B2C_PartnerAdminProfileName)){
                profileNameIdMap.put(label.B2B2C_PartnerAdminProfileName,p.Id);
            }
            else if(p.Name.contains(label.B2B2C_PartnerAgentProfileName)){
                profileNameIdMap.put(label.B2B2C_PartnerAgentProfileName,p.Id);
            }
            //US279806 : changes ends
            portalProfileIdSet.add(p.Id);
        }
        System.debug('>>>>profileNameIdMap :: ' + profileNameIdMap);
        System.debug('>>>>portalProfileIdSet :: ' + portalProfileIdSet);
        
        /***set for new Contacts Emails***/
        for(Contact contact:newContacts){
            newContactsEmailSet.add(contact.Email);
        }
        System.debug('>>>>newContactsEmailSet :: ' + newContactsEmailSet);
        
        /***get all Portal users with Contact Emails ***/
        List<User> userList = [Select Email,IsActive,UserName from User where ProfileId IN :portalProfileIdSet and Email IN :newContactsEmailSet];
        if(!userList.isEmpty()){
            for(User u:userList){
                if(contactEmailToUsersMap.containsKey(u.Email))
                    contactEmailToUsersMap.get(u.Email).add(u);
                else
                    contactEmailToUsersMap.put(u.Email,new List<User>{u});
            }
        }
        System.debug('>>>>contactEmailToUsersMap :: ' + contactEmailToUsersMap);
        
        for(Contact contact:newContacts){
            String newUserName;
            Boolean activeUserExist=false;
            /**UserName-> Email ID or in case of duplicate user suffix with “_2” and so on in increasing order before the “@” symbol***/
            if(contactEmailToUsersMap.containsKey(contact.Email)){
                for(User u : contactEmailToUsersMap.get(contact.Email)){
                    if(u.IsActive == true){
                        activeUserExist=true;
                        System.debug('>>>>Active user exist with same email--'+u.UserName);
                        contact.addError(Label.B2B2C_Contact_Trigger_User_creation_error_message+u.UserName);
                    }
                }
                if(!activeUserExist){
                    System.debug('>>>>Contact email exist in inactive users and count is :: ' + contactEmailToUsersMap.get(contact.Email).size());
                    newUserName = contact.Email+Label.B2B2C_Community_UserName_Suffix +'.'+(contactEmailToUsersMap.get(contact.Email).size());
                    System.debug('>>>>newUserName:: '+newUserName);
                    createPortalUser(contact,newUserName);
                }  
            }
            else{  
                newUserName = contact.Email+Label.B2B2C_Community_UserName_Suffix;
                System.debug('>>>>newUserName:: '+newUserName);
                createPortalUser(contact,newUserName);
            }
            
        }
        
    }
    /********This method will return the Alias for User **********/
    Public Static String getUserAlias(String fName,String lName){
        String alias, 
            firstNameSubstring,
            lastNameSubstring = lName;      
        if(fName != Null){
            firstNameSubstring = fName.substring(0, 1); //First letter of FirstName         
        }               
        if(lName != Null && lName.length()>5 ){
            lastNameSubstring = lName.substring(0, 4);  //Four letters of LastName      
        }
        
        if(firstNameSubstring != null)
            alias = firstNameSubstring + lastNameSubstring ;
        else
            alias = lastNameSubstring ;                    
        System.debug('***alias :: ' + alias);
        
        return alias;
    }
    /********This method will return the Nickname for User**********/
    Public Static String getNickname(String lastName){
        String userNickName =  lastName+system.now();
        System.debug('userNickName with timestamp :: ' + userNickName);
        if(userNickName.length() >40)
            return userNickName.substring(0, 39);
        else
            return userNickName;
    }
    /********This method sets data for new users**************/
    Public Static void createPortalUser(Contact contact, String newUserName){
        /**call methods to get Alias & Nickname for user****/
        String alias = getUserAlias(contact.FirstName,contact.LastName);
        String nickName = getNickname(contact.LastName);
        String contactPhone='';
        String contactMobilePhone='';
        String contactMailingStreet='';
        String contactMailingCity='';
        String contactMailingState='';
        String contactMailingCountry='';
        String contactMailingPostalCode='';
        String contactFirstName ='';
        if(contact.Phone !='' && contact.Phone != null)
            contactPhone = contact.Phone; 
        if(contact.MobilePhone !='' && contact.MobilePhone != null)
            contactMobilePhone = contact.MobilePhone; 
        if(contact.MailingStreet !='' && contact.MailingStreet != null)
            contactMailingStreet = contact.MailingStreet; 
        if(contact.MailingCity !='' && contact.MailingCity != null)
            contactMailingCity = contact.MailingCity; 
        if(contact.MailingState !='' && contact.MailingState != null)
            contactMailingState = contact.MailingState; 
        if(contact.MailingCountry !='' && contact.MailingCountry != null)
            contactMailingCountry = contact.MailingCountry; 
        if(contact.MailingPostalCode !='' && contact.MailingPostalCode != null)
            contactMailingPostalCode = contact.MailingPostalCode; 
        if(contact.FirstName!='' && contact.FirstName!= null)
            contactFirstName = contact.FirstName; 
        
        JSONGenerator genUser = JSON.createGenerator(true);
        genUser.writeStartObject();
        genUser.writeStringField('UserName',newUserName);
        genUser.writeStringField('LastName',contact.LastName);
        genUser.writeStringField('FirstName',contactFirstName );
        genUser.writeStringField('Email',contact.Email);
        genUser.writeStringField('phone',contactPhone);
        genUser.writeStringField('MobilePhone',contactMobilePhone);
        genUser.writeStringField('Street',contactMailingCountry);
        genUser.writeStringField('City',contactMailingCity);
        genUser.writeStringField('State',contactMailingState);
        genUser.writeStringField('Country',contactMailingCountry);
        genUser.writeStringField('PostalCode',contactMailingPostalCode);
        genUser.writeStringField('CommunityNickName',nickName);
        genUser.writeStringField('Alias',alias);
        genUser.writeBooleanField('isactive',True);
        genUser.writeStringField('ContactId',contact.Id);
        genUser.writeStringField('ProfileId',profileNameIdMap.get(contact.Role__c));
        genUser.writeStringField('emailencodingkey','UTF-8');
        genUser.writeStringField('languagelocalekey','en_US');
        genUser.writeStringField('localesidkey','en_US');
        genUser.writeStringField('timezonesidkey',contact.Time_Zone__c);
        
        genUser.writeEndObject();
        String strSFUserBody = genUser.getAsString();  
        System.debug('******strSFUserBody'+strSFUserBody);
        B2B2C_ContactTriggerHelper.createPortalUser(strSFUserBody,loggedInUserId,contact.Id); 
        
    }
    /************insert portal user with integration user***************/
    @future(callout=true)
    public static void createPortalUser(String strBody,Id loggedInUserId, Id contactId)
    {
        System.debug('******loggedInUserId'+loggedInUserId);
        B2C_JanRainSetting__c janrainSetting = B2C_PTP_UserProfileController.fetchJanrainSetting();
        System.debug('******janrainSetting'+janrainSetting);
        String strPatchUserName, strPatchPwd, strPatchEndPoint;
        HttpResponse res1;
        if(janrainSetting != null){
            strPatchUserName = janrainSetting.B2C_PTP_PatchIntegrationUserName__c; //  
            strPatchPwd = janrainSetting.B2C_PTP_PatchIntegrationUserPwd__c; // 
            strPatchEndPoint= janrainSetting.B2C_PTP_PatchEndpoint__c;
        }
        strPatchEndPoint = strPatchEndPoint+'User/';
        System.debug('******strPatchEndPoint'+strPatchEndPoint);
        
        res1 = httpCalloutMethod(strPatchUserName,strPatchPwd,strPatchEndPoint,strBody);
        System.debug('******res1 '+res1 );   
        
        if(res1.getStatusCode() != 201 && res1.getStatus()!='Created') {
            Error_Log__c errorLog = new Error_Log__c ();
            errorLog.Direction__c = 'Inbound';
            errorLog.Error_Description__c = res1.getBody();
            errorLog.Message_Body__c = res1.getBody();
            errorLog.Internal_ID__c = contactId;
            String linkURL = System.URL.getSalesforceBaseURL().toExternalForm()+ '/' + contactId; 
            errorLog.Link__c = '<a href="'+linkURL+'">Click here</a>';
            errorLog.External_System__c = 'B2B2C_Portal';
            insert errorLog;
            System.debug('*****errorLog ::'+errorLog);
            System.debug('*****errorLog Id::'+errorLog.Id);
            
        }
        else{
            Contact contactToUpdate = [Select Id,User_Certified__c from Contact where Id= :contactId ];
            System.debug('*****contactToUpdate::'+contactToUpdate);
            contactToUpdate.User_Certified__c = false;
            update contactToUpdate;         
        }
    }
    /********method will make the Webservice callout for user creation***********/
    public static HttpResponse httpCalloutMethod(String strPatchUserName,String strPatchPwd,String strPatchEndPoint,String strBody){
        Http h1 = new Http();
        HttpRequest req1 = new HttpRequest();
        
        req1.setHeader('Content-Type', 'application/json');
        req1.setEndpoint(strPatchEndPoint);
        req1.setBody(strBody);
        req1.setMethod('POST');
        if ( !Test.isRunningTest() ){
            req1.setHeader('Authorization', 'OAuth ' + LightningLoginFormController.loginIntegrationUser(strPatchUserName,strPatchPwd));
            HttpResponse res1 = h1.send(req1); 
            return res1;
        }
        else{
            return new B2B2C_HttpCallout().getResponse('http://api.salesforce.com/foo/bar');  
        }
    }
     
}