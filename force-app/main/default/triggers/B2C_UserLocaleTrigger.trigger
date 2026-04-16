trigger B2C_UserLocaleTrigger on User (before insert,before update, after insert, after update) {
    List<User> portalUserList = new List<User>(); 
    List<User> nonPortalUserList = new List<User>();  
    set<id> PermisnSetUpdate = new Set<id>(); 
    Map<Id,Id> userIdToContactIdMap = new Map<Id,Id>();     //added for future method     
    for(User u: Trigger.new){
        if(u.UserType == B2B2C_Utility.portalUSerType){ //'PowerCustomerSuccess' this is a type for B2B2C Portal users
            portalUserList.add(u);
            userIdToContactIdMap.put(u.Id,u.ContactId);
            PermisnSetUpdate.add(u.id);  
        }else{
            nonPortalUserList.add(u);
        }        
    }
    if(nonPortalUserList != null && nonPortalUserList.size()>0){
     if(trigger.isBefore && trigger.isInsert){ 
        B2C_KM_UpdateLocaleOnUser u = new B2C_KM_UpdateLocaleOnUser();
        u.UpdateLocale(nonPortalUserList);    
     }
    }
    if(portalUserList != null && portalUserList.size()>0){
        //logic to handle contacts updates for Portal users
        if(trigger.isAfter && trigger.isUpdate){   
            //call method for B2B2C portal user's Contacts updates
            B2B2C_PortalUserContactUpdate.updateContact(userIdToContactIdMap);
             //US289480- method call to update permissionset on user
            B2B2C_PortalUserContactUpdate.updatePermissionSet(PermisnSetUpdate);
        } 
        //logic for record sharing with Portal users
        //: User story : US261515
        if(trigger.isAfter && trigger.isInsert){
            //call method to perform sharing logic        
            B2B2C_UserSharingController.processRecordSharing(portalUserList);
            //call method to add the created user into the B2B2C Portal Users public group
            //US277307
            B2B2C_UserSharingController.addPortalUserToPublicGroup(portalUserList);
             //US289480- method call to update permissionset on user
            B2B2C_PortalUserContactUpdate.updatePermissionSet(PermisnSetUpdate);
        } 
    }  
}