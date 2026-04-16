/*
Created By :Abhik Lall ( 25/06/2014)
The Extension is used for Assign to me funtionality on Case.
*/
public with sharing class B2C_AssignToMeExtension {
    public Case caseRecord { get; set; }
    public Id caseId { get; set; }
    
    //constructor to fetch the case details 
    public B2C_AssignToMeExtension(ApexPages.StandardController controller) {
        caseRecord =(Case) controller.getRecord();
        caseId = caseRecord.id;
    }
    
    //Method called from Visual force Page to update case owner and activity owner and redirect to Case Detail Page 
    public PageReference caseOwner() {
        caseRecord.OwnerId = UserInfo.getUserId();
        //Added by Saheli Pal US2250061
        Map<id,user> userMap = new Map<id,user>([SELECT id,Name FROM User WHERE Name=:Label.B2C_Integration_Agent_Profile_Name OR Name=:Label.B2C_SystemAdministrator]);
        List<Task> updateOpenActivity = new List<Task>();
        List<Task> listOfOpenActivity = new List<Task>();
        Set<id> usersIdSet = userMap.keySet();
        If(usersIdSet != null){
        //List<Task> listOfOpenActivity = [SELECT WhatId,OwnerId FROM Task WHERE WhatId=:caseId AND ownerId IN :usersIdSet];
        listOfOpenActivity = [SELECT WhatId,OwnerId FROM Task WHERE WhatId=:caseId AND ownerId IN :usersIdSet]; //Rohit
        }//END
        if (listOfOpenActivity !=null) {
            for (Task taskObj: listOfOpenActivity) {
                taskObj.OwnerId = UserInfo.getUserId();
                updateOpenActivity.add(taskObj);
            }
            try { 
                if(updateOpenActivity.size() > 0 && !updateOpenActivity.IsEmpty()){
                update updateOpenActivity;
                }
            }
            catch(DmlException dmle){
              //  system.debug('Update Failed ' + dmle);
            } 
        }
        
        try {
            UserRecordAccess access = [SELECT RecordId, HasEditAccess FROM UserRecordAccess WHERE UserId=:userinfo.getUserId() AND RecordId=:caseId];
            if(access != null){
                if (access.HasEditAccess == true) {
                update caseRecord;
            }
            	else {
                ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.INFO,'You are not authorized to take the ownership for this case');
                ApexPages.addMessage(myMsg); 
                return null;
            
            	}
            }
        }
        catch(DmlException dmle){
            ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.INFO,'You are not authorized to take the ownership for this case');
            ApexPages.addMessage(myMsg); 
            return null;
        }
        PageReference pageRef = new PageReference('/'+caseId);
        pageRef.setRedirect(true);
        return pageRef; //Returns to the case page
        }
}