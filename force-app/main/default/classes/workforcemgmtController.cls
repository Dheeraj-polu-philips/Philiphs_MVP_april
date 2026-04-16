/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   09-Jul-2018
* Description   :  Server side controller to query from group member and populate data in UI.
* Modification Log:
*    
*   Developer           Date          Description
*    
*    Vishal Kumar         19-Jul-2018       Created 
*	Mehaboob Arshiya	  27-Dec-2024		Added logic to retrieve queues based on custom metadata with specific naming. 
*****************************************************************************************/
public without sharing class workforcemgmtController {
    
    public class wraLiveTranscript{
        @AuraEnabled
        public  Integer slNum{get;set;}
        @AuraEnabled
        public  datetime createddate{get;set;}
        @AuraEnabled
        public  String LivechatName{get;set;}
        @AuraEnabled
        public String LivechatStatus{get;set;}
        @AuraEnabled
        public Long timediff{get;set;}
    }
    @AuraEnabled
    public static List<wraLiveTranscript> getQueueswrap(String queueid) {
        List<wraLiveTranscript> wrapList = new List<wraLiveTranscript>();
        Integer sln = 1;
        for(LiveChatTranscript lct: [SELECT CreatedDate,Id,Name,Status 
                                     FROM LiveChatTranscript WHERE OwnerId =:queueid AND Status = 'Waiting' ORDER BY CreatedDate ASC]) {
                                         wraLiveTranscript wrap = new wraLiveTranscript();
                                         wrap.slNum = sln;
                                         wrap.createddate = lct.CreatedDate;
                                         wrap.LivechatName = lct.Name;
                                         wrap.LivechatStatus= lct.Status;
                                         Long systime = system.now().getTime();
                                         long createdTime = lct.CreatedDate.getTime();
                                         Long milliseconds = systime - createdTime;
                                         Long seconds = milliseconds / 1000;
                                         wrap.timediff = seconds;
                                         wrapList.add(wrap);
                                         sln = sln+1;
                                     }
        return wrapList;
    }    
    @AuraEnabled
    public static List<SelectOption> getAllQueues(Id userid) {
        List<SelectOption> allQueues = new List<SelectOption>();
        Map<String, B2C_Workforce_Management_Queues__mdt> wfmQueueMap = B2C_Workforce_Management_Queues__mdt.getAll();
        Set<String> wfmQueueSet = new Set<String>();    
        for (B2C_Workforce_Management_Queues__mdt wmMetadata : wfmQueueMap.values()) {
            if (!String.isEmpty(wmMetadata.GroupQueue_Name__c)) {
                wfmQueueSet.add(wmMetadata.GroupQueue_Name__c);
            }
        }
        List<Group> grp = new List<Group>();
        if(wfmQueueSet.isEmpty() ){
			grp = [SELECT Id,Name 
                   FROM Group WHERE (
                        DeveloperName LIKE 'OCPG%' 
                        OR DeveloperName LIKE '%Whatsapp_Messaging%' 
                        OR DeveloperName LIKE 'DA_Care%' 
                        OR DeveloperName LIKE 'DA_Online%' 
                        OR DeveloperName LIKE '%Whatsapp%'
                        OR DeveloperName LIKE '%Social_Care%'
                       ) 
                		AND Type = 'Regular'
                		AND Id NOT IN (
                            SELECT GroupId 
                            FROM GroupMember 
                            WHERE UserOrGroupId =: userid
                        )   
                		ORDER BY Name ASC];
            
        } else{
			grp = [SELECT Id,Name 
                   FROM Group WHERE (
                        DeveloperName LIKE 'OCPG%' 
                    	OR DeveloperName LIKE '%Whatsapp_Messaging%' 
                    	OR DeveloperName LIKE 'DA_Care%' 
                    	OR DeveloperName LIKE 'DA_Online%' 
                    	OR DeveloperName LIKE '%Whatsapp%'  
                        OR DeveloperName LIKE '%Social_Care%'
                    	OR DeveloperName IN :wfmQueueSet 
                   	) 
                    AND Type = 'Regular'
                    AND Id NOT IN (
                        SELECT GroupId 
                        FROM GroupMember 
                        WHERE UserOrGroupId =: userid
                    )   
                    ORDER BY Name ASC];
            
        }            
        for(Group c: grp) {
            allQueues.add(new SelectOption(c.Id,c.Name));
        }
        return allQueues;
    }
    @AuraEnabled
    public static List<SelectOption> getAssignedQueues(String userid) {
        List<SelectOption> assignedQueues = new List<SelectOption>();
        Map<String, B2C_Workforce_Management_Queues__mdt> wfmQueueMap1 = B2C_Workforce_Management_Queues__mdt.getAll();
        Set<String> wfmQueueSet1 = new Set<String>();    
        for (B2C_Workforce_Management_Queues__mdt wmMetadata : wfmQueueMap1.values()) {
            if (!String.isEmpty(wmMetadata.GroupQueue_Name__c)) {
                wfmQueueSet1.add(wmMetadata.GroupQueue_Name__c);
            }
        }
		List<Group> grp1 = new List<Group>();
        if(wfmQueueSet1.isEmpty() ){
			grp1 = [SELECT Id,Name 
                    FROM Group WHERE (
                         DeveloperName LIKE 'OCPG%' 
                         OR DeveloperName LIKE '%Whatsapp_Messaging%' 
                         OR DeveloperName LIKE 'DA_Care%' 
                         OR DeveloperName LIKE 'DA_Online%' 
                         OR DeveloperName LIKE '%Whatsapp%'
                         OR DeveloperName LIKE '%Social_Care%'
                    	) 
                         AND Type = 'Regular'
                         AND Id IN (
                             SELECT GroupId 
                             FROM GroupMember 
                             WHERE UserOrGroupId =: userid
                         ) 
                       	 ORDER BY Name ASC];
        }else{
			grp1 = [SELECT Id,Name 
                    FROM Group WHERE (
                          DeveloperName LIKE 'OCPG%' 
                          OR DeveloperName LIKE '%Whatsapp_Messaging%' 
                          OR DeveloperName LIKE 'DA_Care%' 
                          OR DeveloperName LIKE 'DA_Online%' 
                          OR DeveloperName LIKE '%Whatsapp%' 
                          OR DeveloperName LIKE '%Social_Care%'
                          OR DeveloperName IN :wfmQueueSet1 
                    	) 
                          AND Type = 'Regular'
                          AND Id IN (
                              SELECT GroupId 
                              FROM GroupMember 
                              WHERE UserOrGroupId =: userid
                          	) 
                        	ORDER BY Name ASC];
        }
        for(Group c: grp1) {
            assignedQueues.add(new SelectOption(c.Id,c.Name));
        }
        return assignedQueues;
    }
    @AuraEnabled
    public static List<LiveChatTranscript> getQueues(String queueid) {
        return [SELECT CreatedDate,Id,LiveChatButton.DeveloperName,LiveChatVisitor.Name,Name,Status FROM LiveChatTranscript WHERE OwnerId =:queueid ];
    }
    @AuraEnabled
    public static void saveme(Id userid,String[] groupid,Boolean insertop,Boolean delop) {
        List<GroupMember>listGroupMember =new List<GroupMember>();  
        Set<ID> setGroupId = new Set<Id>();
        List<String> groupids = new List<String>();
        for(String gid : groupid) {
            for(String ids : gid.split(';')) {
                groupids.add(ids);
            }
        }
        // loop the users that have been created
        for (Id gid : groupids) {
            GroupMember gm= new GroupMember(); 
            gm.GroupId= gid;
            gm.UserOrGroupId = userid;
            listGroupMember.add(gm);   
        } 
        if (listGroupMember.size() > 0 && insertop == true) {
            try {
                insert listGroupMember;
            } catch(Exception e) {
                throw new AuraHandledException('Darn it! Something went wrong: '
                                               + e.getMessage());}}  
        else if (listGroupMember.size() > 0 && delop == true) {
            for (Id gid : groupids) {
                setGroupId.add(gid);
            }
            List<GroupMember> ListGM = [ Select Id from GroupMember where UserOrGroupID =: userid and GroupId  in :setGroupId ];
            if(ListGM.size() > 0)
                try {
                    delete ListGM;
                } catch(Exception e) {
                    
                }
        } 
    }    
    public class SelectOption{
        public SelectOption (Id value, String label)
        {
            this.value = value;
            this.label = label;
            this.disabled = false;
            this.escapeItem = false;
            this.selected = false;
        }
        public SelectOption(String value, String label, boolean isDisabled){
            this.value = value;
            this.label = label;
            this.disabled = isDisabled;
            this.escapeItem = false;
            this.selected = false;
        }
        @AuraEnabled
        public String label { get;set; }
        @AuraEnabled
        public String value { get;set; }
        @AuraEnabled
        public Boolean disabled { get;set; }
        @AuraEnabled
        public Boolean escapeItem { get;set; }
        @AuraEnabled
        public Boolean selected{get;set;}
        
    }
    
}