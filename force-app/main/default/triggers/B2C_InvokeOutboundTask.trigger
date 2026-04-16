/**
* @TriggerName : B2C_InvokeOutboundTask
* @Description : This is the apex trigger on Email Message to create an Outbound Task when email from customer is replied from Salesforce for the first time on a case.
* @Author      : Chiranjeeb Dhar
* @Last Modified : 14/09/2015
* @Discussionpoints : No Information

@ Modification Log =======================================
* @Modification Description : Changed the case Origin to 'Email' if email is received after 30 days from case closure
* @Author      : Anjali Shukla
* @Last Modified : 03/24/2017
@ Modification Log =======================================
* @Modification Description : US260344 - outbound activity creation and closure
* @Author      : Sujit Nirkhe
* @Last Modified : 08/15/2017
@ Modification Log =======================================
* @Modification Description : US1385151 - Marketplace Email to Case 
* @Author      : Saheli Pal
* @Last Modified : 06/25/2021
@ Modification Log =======================================
* @Modification Description : US1385151 - Bypass B2C_CAPA_AbandonedChats_Batch Class 
* @Author      : Rohit Saraogi
* @Last Modified : 04/12/2022
@ Modification Log =======================================
* @Modification Description : US-2352477 Governor Limits related issues in PROD 
* @Author      : Shivam
* @Last Modified : 28/11/2022
@ Modification Log =======================================
* @Modification Description : US 2523399 : START :PIL : Technical Debt : Too Many SOQL Queries
* @Author      : Sayali
* @Last Modified :23/02/2023

*/
Trigger B2C_InvokeOutboundTask on EmailMessage(before Insert, after Insert) {
    
    //Bypass B2C_CAPA_AbandonedChats_Batch Class  
    If ((Trigger.isBefore || Trigger.isAfter) && B2C_CAPA_AbandonedChats_Batch.BypassAbandonedChatEmail ){
        return;
    }
    
    if (Trigger.isBefore == true){
        EmailToCaseMarketplaceHandler.emailToCaseAssignment(Trigger.new);
    }
    
    if (Trigger.isAfter == true) {
        Set < Id > CaseId = new Set < Id > ();
        List < Task > LstTask = new List < Task > ();
        Map < Id, Id > activityMap = new Map < Id, Id > ();
        Set < Id > alreadyReplied = new Set < Id > ();
        List < Task > tasksToInsert = new List < Task > ();
        List < Task > tasksToUpdate = new List < Task > ();
		
		//Variable Initialisation
        List < Case > lst_CaseUpdate = new List < Case > ();
        
        //Fetching the assignment rules on case
        AssignmentRule AR = new AssignmentRule();
        AR = [select id from AssignmentRule where SobjectType = 'Case'
              and Active = true limit 1
             ];
        
        //Creating the DMLOptions for "Assign using active assignment rules" checkbox
        Database.DMLOptions dmlOpts = new Database.DMLOptions();
        dmlOpts.assignmentRuleHeader.assignmentRuleId = AR.id;
		
        for (EmailMessage em: Trigger.New) {
            if (em.Incoming == False) {
                CaseId.add(em.ParentId);
                if (em.ReplyToEmailMessageId != null) {
                    activityMap.put(em.Id, em.ActivityId);
                }   
            }
            CaseId.add(em.parentId);
        }
        Map <Id,Case> caseMap = new Map<Id,Case>([Select Id, ContactId from Case Where Id IN :CaseId ]);
        Map < Id, Task > taskMap = new Map < Id, Task > ([Select Id, Status, Type From Task Where Id IN: activityMap.Values()]);
		
		Map < ID, Case > map_caseDetails = new Map < ID, Case > ([select id, OwnerId, ContactId, AccountId, ClosedDate, Origin, status, LastModifiedDate from
                                                                  case where id IN:
                                                                  CaseId
                                                                 ]);
        List < Case > caseToInsert = new List < Case > ();
        List < Task > ListTask = new List < Task > ();
      
        // bulkify the code START: US 2523399
        map<id,List<Task>> mapOfCseIdAndListOfTsk = new map<id,List<Task>>();
        for(Case cse:[select id,(select id,type,status,subject,whatid from tasks where Type = : 'Email Inbound') from Case where id IN: CaseId])
        {
            mapOfCseIdAndListOfTsk.put(cse.id,cse.tasks);
        }
        
         // bulkify the code END: US 2523399
		 
        for (EmailMessage em: Trigger.new) {
            if (activityMap.containsKey(em.Id)) {
                if (taskMap != null) {
                    if (taskMap.containsKey(activityMap.get(em.Id))) {
                        if (taskMap.get(activityMap.get(em.Id)).Type == 'Email Inbound') {
                            Task taskalias = new Task();
                            taskalias.Type = 'Email Outbound';
                            taskalias.Subject = em.subject;
                            String body = em.TextBody;
                            taskalias.Description = em.TextBody;
                            taskalias.Status = 'Completed';
                            taskalias.Priority = 'Low';
                            taskalias.WhatId = em.ParentId;
                            if(caseMap.containsKey(em.parentId)){
                                taskalias.WhoId = caseMap.get(em.parentId).contactId;
                            }
                            taskalias.ActivityDate = system.today();
                            tasksToInsert.add(taskalias);
                        }
                    }
                }
            }
			
			Case emailCase = new Case();
            emailCase = map_caseDetails.get(em.Parentid);
            //Reply within 30 days will re-open with status In progress  
            if (em.Incoming == True &&( (emailCase.Status == 'Closed' && emailCase.ClosedDate.addDays(30) > system.today()) || emailCase.Status == 'Waiting for consumer' )) {
                emailCase.Status = 'In Progress';
                lst_CaseUpdate.add(emailCase);
                
            }
            //Reply after 30 days will open new case 
            else If(em.Incoming == True && emailCase.Status == 'Closed' && emailCase.ClosedDate.addDays(30) < system.today()) {
                Case cobj = new Case();
                cobj.AccountID = emailCase.AccountID;
                cobj.ContactId = emailCase.ContactId;
                //US241325 - case origin as Email for 30 days case closure scenario 
                cobj.Origin = Label.B2C_CaseOrigin_Email;
                cobj.Subject = em.Subject;
                cobj.Description = 'Email Body :' + em.TextBody;
                cobj.setOptions(dmlOpts);
                caseToInsert.add(cobj);
              
                //Bulkify code start:: US 2523399
                  if(mapOfCseIdAndListOfTsk.keySet().contains(em.parentId)){
                    for (Task updateTask: mapOfCseIdAndListOfTsk.get(em.parentId)) {
                        updateTask.status = 'Completed';
                        ListTask.add(updateTask);
                    }
                }
                //Bulkify code end : US 2523399
            }
        }
         // US 2523399 : START :PIL : Technical Debt : Too Many SOQL Queries: Removed below dml statement from for loop and added here
        if(!ListTask.isEmpty()){
               update ListTask;
        }// US 2523399 : END :PIL : Technical Debt : Too Many SOQL Queries: Removed below dml statement from for loop and added here
        if (!caseToInsert.isEmpty())
            insert caseToInsert;              
        if (!lst_CaseUpdate.isEmpty())
            update lst_CaseUpdate;
        
        if (tasksToInsert.size() > 0) {
            try {
                insert tasksToInsert;
            } catch (Exception e) {
                System.debug('Error in Insert : ' + e);
            }
        }
    }
}