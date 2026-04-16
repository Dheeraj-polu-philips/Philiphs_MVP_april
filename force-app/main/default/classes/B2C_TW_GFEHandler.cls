/**
@Description :   This apex class prevents to submit mutiple GFE task on a same day.
@Author:         Saheli Pal
@Last Modified:  22/06/2021
@Last Modified: 12-Oct-2022::Rohit Saraogi::Optimized below code as per US2273318
**/

public class B2C_TW_GFEHandler {
    public static void requestDateCheck(List<Task> taskList){
        String sub = 'Good Faith Attempt Week';
        String status = 'Completed';
        List<Id> caseid = new List<Id>();
        List<Id>  completedId = new list<id>();  
        map<Id,Task> caseTaskMap = new map<Id,Task>();
        date todaysdate = System.now().date();
        Date Taskdate;
        for (Task ts : taskList){  
            if(ts.Subject!=NULL && ts.Subject.contains(sub) && ts.Status!=NULL && ts.Status.contains(status)){
                completedId.add(ts.id);
                caseid.add(ts.whatid);
                caseTaskMap.put(ts.whatid,ts);
                system.debug('caseTaskMap' + caseTaskMap);
            }
        }
        
        if(completedId.size()>0){
        		List<Task> li = [Select Id,Subject,WhatId from Task where what.Type='Case' AND WhatId IN:caseid AND request_date__c = Today];
                for (Task t : li){
                    //Id caseId = t.WhatId;
                   	//Integer taskCount = [Select count() From task where WhatId =:caseId AND request_date__c = Today];
                    //list<Task> idlist = [Select Id From task where WhatId =:caseId AND request_date__c = Today];
                    //if (taskCount > 0 && idlist[0].Id != ts.Id){
                    if(caseTaskMap.containskey(t.whatid))
                    {
                        Task ta = caseTaskMap.get(t.whatid);
                        if(ta.id != t.Id){
                        	ta.addError('Another Good Faith Effort Task cannot be submitted on a same day');
                        }
                
                 	}
             	}    
        }
    }
}