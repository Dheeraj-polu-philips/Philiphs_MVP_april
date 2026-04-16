/**
* @ClassName : B2B2C_PortalUserContactUpdate
* @Description : US261092 Helper class for User object trigger B2C_UserLocaleTrigger
* @Author : Preeti Khond  
* @CreateDate: 06/09/2017    
* #############Change Log#############
*  Modified by     Version     Change Date   Change Description
*  
**/
public class B2B2C_PortalUserContactUpdate {
    @future
    /***** US261092 : Mechanism to Update Contacts when User Information is Changed***/
    Public Static void updateContact(Map<Id,Id> UserIdToContactIdMap){
        Map<Id,Contact> contactIdToContactObjMap = new Map<Id,Contact>();
        Map<Id,User> userIdToUserObjMap = new Map<Id,User>();
        List<Contact> contactsToUpdate = new List<Contact>();
        
        List<User> portalUsers = [Select Id,FirstName,LastName,Email,Phone,MobilePhone,Title,Fax from User where Id IN :UserIdToContactIdMap.keySet()];
        for(User u : portalUsers){
            userIdToUserObjMap.put(u.Id,u);
        }
        List<Contact> portalUsersContact = [Select Id from Contact where Id IN :UserIdToContactIdMap.values()];
        for(Contact con : portalUsersContact){
            contactIdToContactObjMap.put(con.Id,con);
        }
        for(Id userId:UserIdToContactIdMap.keySet()){
            if(contactIdToContactObjMap.containsKey(UserIdToContactIdMap.get(userId))){
                Contact conToUpdate = contactIdToContactObjMap .get(UserIdToContactIdMap.get(userId));
                User userObj = userIdToUserObjMap.get(userId);
                conToUpdate.FirstName = userObj.FirstName;
                conToUpdate.LastName = userObj.LastName;
                conToUpdate.Email = userObj.Email;
                conToUpdate.Phone = userObj.Phone;
                conToUpdate.MobilePhone = userObj.MobilePhone;
                conToUpdate.Title = userObj.Title;
                conToUpdate.Fax = userObj.Fax;
                
                contactsToUpdate.add(conToUpdate);
            }
        }
        try{
            if(contactsToUpdate !=null && contactsToUpdate.size()>0){
                update contactsToUpdate;
            }
        }catch(System.DmlException ex){
            System.debug('Exception occured in B2B2C_PortalUserContactUpdate :'+ex);  
        }
    }
  //Author: Shwetha
    //US289480- method to update permissionset on user
    @future
    Public static void updatePermissionSet(set<id> userIdSet){
        List<PermissionSetAssignment> permissionSetList = new List<PermissionSetAssignment>();
        Map<Id,Id> permMap = new Map<Id,Id> ();
        for(PermissionSetAssignment prmsnSet : [Select id, AssigneeId, PermissionSetId from PermissionSetAssignment where AssigneeId IN : userIdSet AND PermissionSetId IN (select id from PermissionSet where Name IN:Label.B2B2C_ReportPermissionset.Split(','))]){
        system.debug('#### Assign '+prmsnSet);
            permMap.put(prmsnSet.AssigneeId,prmsnSet.PermissionSetId);
        }

        list<permissionSet> PermList = [select id,LicenseId from permissionSet where Name IN: Label.B2B2C_ReportPermissionset.Split(',') and LicenseId != ''];
        map<id,id> permissionMap = new map<id,id>();
        for(permissionSet ps: permList){
            permissionMap.put(ps.LicenseId,ps.id);
        }
        for (User u : [Select Id, Profile.UserLicense.id FROM User Where Id IN : userIdSet]){ 
            if(!permMap.containsKey(u.id)){
                PermissionSetAssignment psa = new PermissionSetAssignment (PermissionSetId = permissionMap.get(u.Profile.UserLicense.id), AssigneeId = u.Id);
                permissionSetList.add(psa);
            }            
        }
        system.debug('@@@ test'+permissionSetList);
        if(permissionSetList.size()>0){
            upsert permissionSetList;
        }
    }
    
}