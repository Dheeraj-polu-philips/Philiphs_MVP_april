/**
@Classname :       B2C_ActivityDAO
@Description :     This class is written to perform query/DML operation on Activities.
@Author:           Vishal Kashyap
@Last Modified:    05/28/2014
@Modified       08/07/2025 -  Shanvi Kayal  - SOQL in negative expressions fix.(US-3775402) 
**/

public with sharing class B2C_ActivityDAO {
    
    /**
    @Description: Queries list of Tasks based on WhatID.
    @Param :      List of ID's of Cases, Account, Opportunity.
    @Return:      List of Tasks.
    **/
    public static List<Task> getTaskRelatedToWhatID(Set<ID> setWhatID) {
        List<Task> tasksRelatedToWhatIDList = new List<Task>();
        try {
            tasksRelatedToWhatIDList = [SELECT ID, WhatId, Type FROM Task WHERE WhatID IN :setWhatID limit 200];
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return tasksRelatedToWhatIDList;
    }
    
    /**
    @Description: Queries list of Tasks based on WhatID and Type.
    @Param :      List of ID's of Cases, Account, Opportunity.
    @Return:      List of Tasks.
    **/
    public static List<Task> getTaskRelatedToWhatIDType(Set<ID> setCaseID, String outbound) {
        List<Task> listRelatedTask = new List<Task>();
        try {
            listRelatedTask = [Select ID, WhatID, CreatedDate,LastModifiedDate from Task where WhatID in : setCaseID and Type like :outbound  order by CreatedDate asc
                               limit 500];
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return listRelatedTask;
    }
    
     /**
    @Description: Inserts a list of tasks
    @Param :      List Of tasks
    @Return:      Void
    **/
    public static Void  insertTaskList(List<Task> taskList) {
    
         try {
            if(taskList.size()>0) {
                insert taskList;
            }
        } catch(DmlException ex) {
            system.debug('Insert of Tasks Failed ' + ex);
        }
       
    }
    
    /**
    @description : Queries activities which are not closed.
    @Param : List of Case Id's.
    @Return : List of Activities.
    **/
		/* missing SR : Snehal Raut : Added null checks in following query where condition */																				 
    public static List<Task> queryOpenActivitiesList(Set<Id> casesToProcessIdList) {
        List<Task> openActivitiesList = new List<Task>();
		if(casesToProcessIdList!=null && (!casesToProcessIdList.isEmpty()))
        {
        openActivitiesList=[SELECT WhatId,WhoId FROM Task WHERE IsClosed != True AND  Status != 'Deferred' AND WhatId =:casesToProcessIdList];
        }
        return openActivitiesList; 
    }
      /**
    @Description: Inserts a list of tasks
    @Param :      List Of tasks
    @Return:      Void
    **/
    public static Void  insertFraudConsumerTasks(List<Task> taskstoInsertList) {
    
         try {
            if(taskstoInsertList!=null && !taskstoInsertList.isEmpty()) {
                Database.SaveResult[] srList = Database.insert(taskstoInsertList, false);
            }
        } catch(DmlException ex) {
            system.debug('Insert of Tasks Failed ' + ex);
        }
    }
      /**
    @Description: Insert task object
    @Param :      Task object
    @Return:      Void
    **/
    public static Void  insertTaskforSMSOpenMarket(Task taskObj) {
    
         try {
            if(taskObj!=null) {
                insert taskObj;
            }
        } catch(DmlException ex) {
           system.debug('Insert of Tasks Failed ' + ex);
       }
    }
    /**
    @description : Queries activities which are not closed.
    @Param : List of Case Id's.
    @Return : List of Activities.
    **/
    public static List<Task> OpenActivities(Set<Id> casesToProcessIdList) {
        List<Task> openActivitiesList = new List<Task>();
		 /* 1. Missing SR : Snehal Raut : 05-12-19 : Added query limit 50k 
           2. Missing SR : Snehal Raut : Added Null Check in query where condition*/
        if(casesToProcessIdList!=null && (!casesToProcessIdList.isEmpty()))
        {
        // Replaced negative filter 'IsClosed != true' with positive filter 'IsClosed = false' to avoid SOQL performance issues- (Shanvi)-US3775402
        openActivitiesList=[SELECT WhatId,WhoId FROM Task WHERE IsClosed = False AND WhatId =:casesToProcessIdList limit 50000];
        }
        return openActivitiesList; 
    }
}