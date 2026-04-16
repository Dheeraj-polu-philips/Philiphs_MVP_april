/**
@Classname :       B2C_CalculateFirstTimeResolutionService
@Description :     This class is written to calculate if the case fall in the category of First Time Resolved.
@Author:           Vishal Kashyap
@Last Modified:    05/27/2014
**/
public with sharing class B2C_CalculateFirstTimeResolutionService {

    /**
    @Description: Creates a map of Case to Tasks on Cases being updated to close.
    @Param :      List of Cases being updated(Trigger.new).
    @Return:      Void.
    **/
    public static void calculateFTR(List<Case> newTriggerList) {
        Map<ID,List<Task>> mapCaseToTask = new Map<ID,List<Task>>();
        List<Task> listOfTask;
        Map<ID,Case> setCaseID = new Map<ID,Case>();
        Integer inboundCount;
        Integer outboundCount;
        Integer childTaskCount;
        Integer callOutboundCount;
        Set<ID> caseIDforFTRTrueSet = new Set<ID>();
        List<Task> taskForCasesList = new List<Task>();
        Set<ID> casesWithTasksSet = new Set<ID>();
        Set<ID> allCasesSet = new Set<ID>();
        
        for(Case caseLoopVar : newTriggerList) {
                setCaseID.put(caseLoopVar.ID,caseLoopVar);
        }
        
        taskForCasesList = B2C_ActivityDAO.getTaskRelatedToWhatID(setCaseID.keySet());
        for(Task selectTask : taskForCasesList) {
            if(mapCaseToTask.get(selectTask.WhatID) == null) {
                mapCaseToTask.put(selectTask.WhatID , new List<Task>());
                listOfTask = new List<Task>();
                listOfTask.add(selectTask);
                mapCaseToTask.put(selectTask.WhatID , listOfTask );
            } else if(mapCaseToTask.get(selectTask.WhatID).size() > 0) {
                listOfTask = new List<Task>();
                listOfTask.addall(mapCaseToTask.get(selectTask.WhatID));
                listOfTask.add(selectTask);
                mapCaseToTask.put(selectTask.WhatID , listOfTask );
            }
        }
        
        for(ID caseID : mapCaseToTask.keySet()) {
            childTaskCount = 0;
            outboundCount = 0;
            inboundCount = 0;
            callOutboundCount = 0;
            casesWithTasksSet.add(caseID);
            for(Task childTask : mapCaseToTask.get(caseID)) {
                if(childTask.type != null && childTask.type.contains(Label.B2C_Inbound)) {
                    inboundCount++;
                } else if(childTask.type != null && childTask.type.contains(Label.B2C_Outbound)) {
                    outboundCount++;
                    if(childTask.type != null && childTask.type.contains('Call Outbound')) {
                        callOutboundCount++;
                    }
                }
                childTaskCount++;
            }
            if((setCaseID.get(caseID).Origin == Label.B2C_Case_Origin_Email) && (inboundCount <= 1 && outboundCount <=2)) {
                caseIDforFTRTrueSet.add(caseID);
            } else if((setCaseID.get(caseID).Origin == Label.B2C_Case_Origin_Web) && (inboundCount < 1 && outboundCount <=2)) {
                caseIDforFTRTrueSet.add(caseID);
            } else if((setCaseID.get(caseID).Origin == Label.B2C_Case_Origin_Chat) && (inboundCount <= 1 && outboundCount <= 0)) {
                caseIDforFTRTrueSet.add(caseID);
            } else if((setCaseID.get(caseID).Origin == Label.B2C_Case_Origin_Social) && (inboundCount <= 1 && outboundCount <=1)) {
                caseIDforFTRTrueSet.add(caseID);
            } else if((setCaseID.get(caseID).Origin == Label.B2C_Case_Origin_Phone) && (inboundCount <= 0 && outboundCount <=1) && callOutboundCount <= 0) {
                caseIDforFTRTrueSet.add(caseID);
            }
        }

        allCasesSet = setCaseID.keySet();
        allCasesSet.removeAll(casesWithTasksSet);
        
        for(case caseToUpdate : newTriggerList) {
            caseIDforFTRTrueSet.addall(allCasesSet);
            if(!caseIDforFTRTrueSet.isEmpty() && caseIDforFTRTrueSet!= null) {
                if(caseIDforFTRTrueSet.contains(caseToUpdate.ID) && caseToUpdate.Status == Label.B2C_Case_Status_Closed) {
                    caseToUpdate.First_Time_Resolution__c = true;
                } else {
                    caseToUpdate.First_Time_Resolution__c = false; 
                }
            }
        }
    }
}