public without sharing class B2C_AccountCaseController {
    public class taskWrapperList{
        @AuraEnabled
        public Id taskId{get; set;}
        @AuraEnabled
        public Id caseId{get; set;}
        @AuraEnabled
        public string caseNumber{get; set;}
        @AuraEnabled
        public string taskType{get; set;}
        @AuraEnabled
        public String subject{get; set;}
        @AuraEnabled
        public String ownerName{get; set;}
        @AuraEnabled
        public Id ownerId{get; set;}
        @AuraEnabled
        public String activityDate{get; set;}     
        
        public taskWrapperList(Id taskId, Id caseId, string caseNumber,string TaskType,string Subject,string ownerName,Id ownerId, DateTime activityDate){
            this.taskId = taskId;
            this.caseId = caseId;
            this.caseNumber = caseNumber;
            this.taskType = taskType;
            this.subject = subject;
            this.ownerName = ownerName;
            this.ownerId = ownerId;
            if(activityDate!= NULL){
                this.activityDate = activityDate.format();
            }else{
                this.activityDate = NULL;
            } 
        }
    }
    
    @AuraEnabled(cacheable= true)
    public static List<taskWrapperList> getAccountCaseDetails(Id accountId) {
        List<taskWrapperList> wrapList = new List<taskWrapperList>();
        List<Map<String, Object>> caseDetailsList = new List<Map<String, Object>>();
        
        // Get total number of cases related to the account
        Integer totalCases = [SELECT COUNT() FROM Case WHERE AccountId = :accountId];
        
        // To get Case Number
        Map<Id,Case> csMap = new Map<Id,Case>([Select Id, CaseNumber from Case WHERE AccountId =: accountId]);

        //List<Case> csList = [Select Id, CaseNumber from Case WHERE AccountId =: accountId];
        
        // Retrieve all the tasks from the cases which is related to Account
        List<Task> acctasks = [SELECT Id, WhatId, Owner.Name, Type, Subject, OwnerId, ActivityDate
                            FROM Task WHERE WhatId IN (SELECT Id FROM Case WHERE AccountId = :accountId)];
        
        // Iterate through the tasks and create custom objects
        for (Task task : acctasks) {
            wrapList.add(new taskWrapperList(task.Id,task.WhatId,csMap.get(task.WhatId).CaseNumber,task.Type,task.Subject,task.Owner.Name,task.OwnerId,task.ActivityDate));
        }
                
        return wrapList;
    }
}