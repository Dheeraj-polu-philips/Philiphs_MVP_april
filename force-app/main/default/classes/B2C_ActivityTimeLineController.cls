public class B2C_ActivityTimeLineController {
      @AuraEnabled
    public static List<ActivityWrapper> getActivities(Id recordId, String objectType) {
        List<ActivityWrapper> activities = new List<ActivityWrapper>();

        if (objectType == 'Case') {
            // Fetch activities for a single Case
            List<Case> relatedCases = [SELECT Id, CaseNumber FROM Case WHERE id = :recordId];
            Set<Id> caseIds = new Set<Id>();
            Map<Id, String> caseMap = new Map<Id, String>();
            for (Case c : relatedCases) {
                caseIds.add(c.Id);
                caseMap.put(c.Id , c.CaseNumber);
            }            
            activities = getActivitiesForCases(caseIds ,caseMap );
        } else if (objectType == 'Account') {
            // Fetch activities for all Cases related to an Account
            List<Case> relatedCases = [SELECT Id, CaseNumber FROM Case WHERE AccountId = :recordId];
            Set<Id> caseIds = new Set<Id>();
            Map<Id, String> caseMap = new Map<Id, String>();
            for (Case c : relatedCases) {
                caseIds.add(c.Id);
                caseMap.put(c.Id , c.CaseNumber);
            }            
            activities = getActivitiesForCases(caseIds ,caseMap );
        }
        return activities;
    }

    public static List<ActivityWrapper> getActivitiesForCases(Set<Id> caseIds , Map<Id, String> caseMap) {
        List<ActivityWrapper> activities = new List<ActivityWrapper>();        

        // Fetch the icons
        Map<String, String> activityIcons = new Map<String, String>();
        List<B2C_ActivityTimeLine_Icon__mdt> customset = B2C_ActivityTimeLine_Icon__mdt.getAll().Values();
        for (B2C_ActivityTimeLine_Icon__mdt act : customset) {    
            if (!activityIcons.containsKey(act.Type__c)) {        
                activityIcons.put(act.Type__c, act.Icon_Name__c);   
            }         
        }

        // Fetch tasks related to the given case IDs
        List<Task> tasks = [
            SELECT Id, Subject, Type, ActivityDate, Activity_Created_Date_Time__c, Description, CreatedBy.Name, Owner.Name, Automated_Activity__c ,WhatId FROM Task 
            WHERE WhatId IN :caseIds  
            ORDER BY CreatedDate DESC
        ];

        for (Task task : tasks) {
            ActivityWrapper taskData = new ActivityWrapper();
            taskData.id = task.Id;
            taskData.Activitytype = 'Task';
            taskData.SubjectOfTask = task.Subject;
            taskData.ActivityCreatedDateTime = task.Activity_Created_Date_Time__c != null ? task.Activity_Created_Date_Time__c.format() : null;
            taskData.TaskType = task.Type;
            taskData.ActivityDate = task.ActivityDate != null ? task.ActivityDate.format() : null;
            taskData.Comments = task.Description;
            taskData.createdBy = task.CreatedBy != null ? task.CreatedBy.Name : null;
            taskData.AmbassadorAgent = task.Owner != null ? task.Owner.Name : null;
            taskData.AutomatedActivity = task.Automated_Activity__c;
            taskData.iconName = activityIcons.get(task.Type); // Add the icon name
            if(activityIcons.get(task.Type).startsWith('utility:')){
                taskData.isUtilityIcon = TRUE;
            }else{
                taskData.isUtilityIcon = FALSE;
            }
            
            if(activityIcons.get(task.Type).startsWith('/resource')){
                taskData.isSR = TRUE;
            }else{
                taskData.isSR = FALSE;
            }
            taskData.caseId = task.WhatId;
            taskData.caseNo = caseMap.get(task.WhatId);

            activities.add(taskData);
        }
        return activities;
    }

    
    
    // Wrapper class to encapsulate activity details
    public class ActivityWrapper {
        @AuraEnabled
        public String id { get; set; }
        @AuraEnabled
        public String Activitytype { get; set; }
        @AuraEnabled
        public String SubjectOfTask { get; set; }
        @AuraEnabled
        public String ActivityCreatedDateTime { get; set; }
        @AuraEnabled
        public String TaskType { get; set; }
        @AuraEnabled
        public String ActivityDate { get; set; }
        @AuraEnabled
        public String Comments { get; set; }
        @AuraEnabled
        public String createdBy { get; set; }
        @AuraEnabled
        public String AmbassadorAgent { get; set; }
        @AuraEnabled
        public Boolean AutomatedActivity { get; set; }
        @AuraEnabled
        public String iconName { get; set; } // New field for icon name        
        @AuraEnabled
        public Boolean isUtilityIcon { get; set; }
        @AuraEnabled
        public Boolean isSR { get; set; }
        @AuraEnabled
        public String caseId { get; set; }
        @AuraEnabled
        public String caseNo { get; set; }        
    }


}