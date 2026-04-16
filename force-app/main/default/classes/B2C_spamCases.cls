/**
@Classname :       B2C_spamCases
@Description :     US215348 & US252332- SPAM closure button for agents and global profiles to bypass validation during case closure
@Author:           Sujit Nirkhe
@Last Modified:    10/13/2016
@Last Modified:     6/19/2017
**/
global inherited sharing class B2C_spamCases{
    //method called from list view button to mark SPAM
    webservice static void updateCasesandActivities(List <Id> caseIdList)
    {
        List<case> casesList = new List<case>();
        List<Task> taskList = new List<Task>();
        List<CaseComment> caseCommentList = new List<CaseComment>();
        List<Task> tskList = new List<Task>();
        
        List<User> u = [select id from user where name = :System.Label.B2C_Admin_User Limit 1];
        List<String> productDetails = System.Label.B2C_Spam_Product_Code.Split(', ');
        List<Product2> p = [select id from Product2 where Name = :productDetails[0] and Product_Country__c = :productDetails[1] Limit 1];
        List<Case> caseList = [Select Id, Status, Product__c, Origin, (select id, Status, WhatId from tasks Where Status != :'Closed'), Case_Domain__c, Case_Type__c, Reason, owner.type, ownerid From Case Where Id In :caseIdList];
        
        for (Case c : caseList) {
            List<Task> relatedTask = c.tasks;           
            if (relatedTask.size() > 0) {
                for (Task t : relatedTask) {
                    if (t.status != 'Completed')
                        t.status = 'Completed';
                    taskList.add(t);
                }
            }
            c.Status = 'Closed';
            c.Origin = 'White Mail';
            c.Case_Domain__c = 'CARE';
            c.Case_Type__c = 'REFERAL';
            // Added new case reason for US252332 to bypass validation rule
            c.Case_Reason__c = 'Spam Case';
            if (p.size() > 0) {
                c.Product__c = p[0].id;}
            if (u.size() > 0) {
                c.OwnerID = u[0].Id;
            }
            casesList.add(c);
        }
        
        if (taskList.size() > 0)
            List<Database.SaveResult> caseTaskResults = Database.update(taskList, false);
        
        if (casesList.size() > 0) {
            List<Database.SaveResult> caseResults = new List<Database.SaveResult>();
            try {
                caseResults = Database.update(casesList, false);
               	for (Integer i=0; i<caseResults.size(); i++) {
               		if (caseResults.get(i).isSuccess()) {
                        System.debug('Successfully updated case. case ID: ' + caseResults.get(i).getId());
                        CaseComment caseCmt = new CaseComment();
                        caseCmt.CommentBody = System.Label.B2C_Spam_Case_Comment;
                        caseCmt.ParentId  =  caseResults.get(i).getId();
                        caseCommentList.add(caseCmt);
                        Task tsk = new Task();
                        tsk.Automated_Activity__c = True;
                        tsk.Status = 'Closed';
                        tsk.Type = 'Other';
                        tsk.Subject =  'Spam';
                        tsk.WhatId = caseResults.get(i).getId();
                        tskList.add(tsk);
                    }
                    else if (!caseResults.get(i).isSuccess()) {
                        Database.Error error = caseResults.get(i).getErrors().get(0);
                        String failedDML = error.getMessage();
                        system.debug('Update failed !!!'+failedDML);
                    }
                }
            } catch(Exception ex){
                system.debug('Error occured at the time of update'+ex);
            }
            
            if (caseCommentList.size() > 0)
                List<Database.SaveResult> caseCommentResults = new List<Database.SaveResult>();
            try {
                Database.insert(caseCommentList, false);
            } catch(Exception ex) {
                system.debug('Error occured at the time of Insert'+ex);
            }
            if (tskList.size() > 0)
                List<Database.SaveResult> tskResults = new List<Database.SaveResult>();
            try {
                Database.insert(tskList, false);
            } catch(Exception ex) {
                system.debug('Error occured at the time of Insert'+ex);
            }
        }
    }
    
    
    @AuraEnabled
    public static  String  getProfileName() {        
        List<Profile> PROFILE = [SELECT Id, Name FROM Profile WHERE Id=:userinfo.getProfileId() LIMIT 1];
        String MyProflieName = PROFILE[0].Name;
        return MyProflieName;
    }
    
    @AuraEnabled
    public static void updateCasesandActy(String[] caseIdList)
    {
        List<Id> caseIdList1 = new List<Id>();
        for(Integer i=0; i<caseIdList.size(); i++) {
            caseIdList1.add(caseIdList[i]);
        }
        final long startTime = System.currentTimeMillis();
        updateCasesandActivities(caseIdList1);
        System.debug('TIME_TAKEN='+(System.currentTimeMillis()-startTime)+'ms');
    }
}