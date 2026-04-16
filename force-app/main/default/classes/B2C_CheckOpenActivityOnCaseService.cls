/**
@Classname :       B2C_CheckOpenActivityOnCaseService
@Description :     This class is written to check if there is an open activity on case and give an error if some one is trying to close a case with an open activity
@Author:           Anurag Singh
@Last Modified:    07/17/2014
@ Modification Log =======================================
Ver      Date         Author             Modification description --- ---- ------ -------------
1     05/10/2016  Yogesh Randive        Added condition ListCase1.Status != 'Escalated in "checkOpenActivity" method.
So that case will not get close if status is Escalated.     
2     30/04/2024  Naresh C            US 3094872 : Added the Logic to caluculate NPS score.
3     17/05/2024  Sweta Prajapati     US 3129601 : Added the Logic to calculate NPS score based on case account. 
**/
public with sharing class B2C_CheckOpenActivityOnCaseService {
    
    /**
@Description: Checks if an open activity is present on a case being closed and gives an error
@Param :      List of Cases being updated(Trigger.new,Trigger.Old,Trigger.newMap).
@Return:      Void.
**/
    public static void checkOpenActivity(List<Case>newTriggerList ,List<Case> oldTriggerList,MAP<Id,Case>triggerNewMap) {
        Set<Id> casesToProcessIdList = new Set<Id>();
        Set<Id> CaseId = new Set<Id>();
        List<Task> openActivitiesList = new List<Task>();
        List<Task> LstopenActivities = new List<Task>();
        integer triggerListIndex;
        for(triggerListIndex = 0;triggerListIndex < oldTriggerList.size(); triggerListIndex++) {
            CaseId.add(newTriggerList[triggerListIndex].Id);
            if(triggerNewMap.get(oldTriggerList[triggerListIndex].Id).status ==Label.B2C_Case_Status_Closed && oldTriggerList[triggerListIndex].status !=Label.B2C_Case_Status_Closed && triggerNewMap.get(oldTriggerList[triggerListIndex].Id).RecordTypeId == Label.B2C_Consumer_Lifestyle_RecordTypeID) {
                casesToProcessIdList.add(newTriggerList[triggerListIndex].Id);
            }
        }
        
        if(casesToProcessIdList.size()>0 && casesToProcessIdList!= null) {
            openActivitiesList=B2C_ActivityDAO.queryOpenActivitiesList(casesToProcessIdList);
        }
        
        LstopenActivities  = B2C_ActivityDAO.OpenActivities(CaseId);
        
        for(Case ListCase1 : newTriggerList)
        {
            if(Listcase1.Work_Order_Status_Consumer__c == 'Order closed' &&  Listcase1.Work_Order_No__c != Null && ListCase1.RecordTypeId==Label.B2C_Consumer_Lifestyle_RecordTypeID && (ListCase1.Case_Reason__c==Null || ListCase1.Case_Reason__c==''))
            {
                ListCase1.Case_Domain__c='CARE';
                ListCase1.Case_Type__c='Product related';
                ListCase1.Case_Reason__c='Repair/WorkOrder';
            }
            //Start  -  Yogesh Randive  -  Rally Id: US188881
            if(LstopenActivities.IsEmpty() && ListCase1.Status != 'Escalated'  && Listcase1.Work_Order_Status_Consumer__c == 'Order closed' &&  Listcase1.Work_Order_No__c != Null && ListCase1.RecordTypeId==Label.B2C_Consumer_Lifestyle_RecordTypeID)
                //End -  Yogesh Randive  -  Rally Id: US188881
            {
                ListCase1.Status='Closed';
                
            }
            
        }
        
        
        if(openActivitiesList.size()>0 && openActivitiesList!= null) {
            for(Task activities:openActivitiesList) {
                triggerNewMap.get(activities.WhatId).addError(Label.B2C_Open_Activity_Validation_Message);          
            }
        }    
    }
    
    public static void updateNPSSCore(set<id> uSet, set<id> accountSet) {
        List<sObject> sObjList = new  List<sObject>();
        List<String> plist = new List<String>();        
        List<String> dlist = new List<String>(); 
        String promotStr = B2C_NPS_Metadata__mdt.getInstance('NPS').B2C_Promotors__c;
        String detractStr = B2C_NPS_Metadata__mdt.getInstance('NPS').B2C_Detractors__c;
        
        if(promotStr != NULL){
            plist.addall(promotStr.split(','));
        }
        if(detractStr != NULL){
            dlist.addall(detractStr.split(','));
        }
        map<id, map<string, integer>> npsUsrMap = new map<id, map<string, integer>>();     
        map<id, map<string, integer>> npsAccMap = new map<id, map<string, integer>>();        
        
        if(uSet != NULL && uSet.size()>0){
            for(case c :[select id , B2C_NPS_Score__c , B2C_Survey_Agent_Owner__c from case where B2C_Survey_Agent_Owner__c in :uSet and B2C_NPS_Score__c  != null ]){
                map<string, integer> npsUsrData = new map<string, integer>();    
                if(npsUsrMap.containsKey(c.B2C_Survey_Agent_Owner__c)){
                    if(plist.contains(string.valueof(c.B2C_NPS_Score__c))){                                                            
                        npsUsrData.put('pdata' ,npsUsrMap.get(c.B2C_Survey_Agent_Owner__c).get('pdata')+1);
                        npsUsrData.put('ddata' ,npsUsrMap.get(c.B2C_Survey_Agent_Owner__c).get('ddata'));
                    }else if(dlist.contains(string.valueof(c.B2C_NPS_Score__c))){                   
                        npsUsrData.put('ddata' ,npsUsrMap.get(c.B2C_Survey_Agent_Owner__c).get('ddata')+1);                                        
                        npsUsrData.put('pdata' ,npsUsrMap.get(c.B2C_Survey_Agent_Owner__c).get('pdata'));                                                            
                    }else{
                        npsUsrData.put('pdata' ,npsUsrMap.get(c.B2C_Survey_Agent_Owner__c).get('pdata'));                                        
                        npsUsrData.put('ddata' ,npsUsrMap.get(c.B2C_Survey_Agent_Owner__c).get('ddata'));                                        
                    }
                    npsUsrData.put('sdata' ,npsUsrMap.get(c.B2C_Survey_Agent_Owner__c).get('sdata')+1); 
                    npsUsrMap.put(c.B2C_Survey_Agent_Owner__c , npsUsrData);                
                }else{
                    if(plist.contains(string.valueof(c.B2C_NPS_Score__c))){                  
                        npsUsrData.put('pdata', 1);
                        npsUsrData.put('ddata', 0);
                    }else if(dlist.contains(string.valueof(c.B2C_NPS_Score__c))){                    
                        npsUsrData.put('pdata', 0);
                        npsUsrData.put('ddata', 1);                    
                    }else{                    
                        npsUsrData.put('ddata', 0);
                        npsUsrData.put('pdata', 0);
                    }
                    npsUsrData.put('sdata', 1);
                    npsUsrMap.put(c.B2C_Survey_Agent_Owner__c , npsUsrData);                                
                }            
            }
            for(id uId : npsUsrMap.keyset()){
                user u = new user(id = uid);
                Decimal pValue = (npsUsrMap.get(uId).get('pdata') !=null) ? npsUsrMap.get(uId).get('pdata') : 0;
                Decimal sValue = (npsUsrMap.get(uId).get('sdata') != null ) ? npsUsrMap.get(uId).get('sdata') : 0;
                Decimal dValue = (npsUsrMap.get(uId).get('ddata') != null)?npsUsrMap.get(uId).get('ddata'):0;
                system.debug('testing user is ' +uid);
                               	system.debug('testing user is pvalue ' +pvalue);
                                system.debug('testing user is svalue ' +svalue);
                                system.debug('testing user is d value' +dvalue);
                if(pValue > dvalue){
                    u.B2C_NPS_Score__c = ((pValue / sValue) * 100 ) - ((dValue / sValue) * 100 );  
                    system.debug('testing user is s postive value');
                }else{
                    u.B2C_NPS_Score__c = 0;
                    system.debug('testing user is s -ve value');
                }
                sObjList.add(u);
            }
        }
        if(accountSet != NULL && accountSet.size()>0){
            for(case cs :[select id , B2C_NPS_Score__c , AccountId from case where AccountId in :accountSet and B2C_NPS_Score__c  != null ]){
                map<string, integer> npsAccData = new map<string, integer>();    
                if(npsAccMap.containsKey(cs.AccountId)){
                    if(plist.contains(string.valueof(cs.B2C_NPS_Score__c))){                                                            
                        npsAccData.put('pdata' ,npsAccMap.get(cs.AccountId).get('pdata')+1);
                        npsAccData.put('ddata' ,npsAccMap.get(cs.AccountId).get('ddata'));
                    }else if(dlist.contains(string.valueof(cs.B2C_NPS_Score__c))){                   
                        npsAccData.put('ddata' ,npsAccMap.get(cs.AccountId).get('ddata')+1);                                        
                        npsAccData.put('pdata' ,npsAccMap.get(cs.AccountId).get('pdata'));                                                            
                    }else{
                        npsAccData.put('pdata' ,npsAccMap.get(cs.AccountId).get('pdata'));                                        
                        npsAccData.put('ddata' ,npsAccMap.get(cs.AccountId).get('ddata'));                                        
                    }
                    npsAccData.put('sdata' ,npsAccMap.get(cs.AccountId).get('sdata')+1); 
                    npsAccMap.put(cs.AccountId , npsAccData);                
                }else{                
                    if(plist.contains(string.valueof(cs.B2C_NPS_Score__c))){                  
                        npsAccData.put('pdata', 1);
                        npsAccData.put('ddata', 0);                    
                    }else if(dlist.contains(string.valueof(cs.B2C_NPS_Score__c))){                    
                        npsAccData.put('pdata', 0);
                        npsAccData.put('ddata', 1);                    
                    }else{                    
                        npsAccData.put('ddata', 0);
                        npsAccData.put('pdata', 0);
                    }
                    npsAccData.put('sdata', 1);
                    npsAccMap.put(cs.AccountId , npsAccData);                                
                }            
            }        
            for(id aId : npsAccMap.keyset()){
                Account a = new Account(id = aId);
                Decimal pValue = (npsAccMap.get(aId).get('pdata') !=null) ? npsAccMap.get(aId).get('pdata') : 0;
                Decimal sValue = (npsAccMap.get(aId).get('sdata') != null ) ? npsAccMap.get(aId).get('sdata') : 0;
                Decimal dValue = (npsAccMap.get(aId).get('ddata') != null)?npsAccMap.get(aId).get('ddata'):0;
                
                system.debug('ACC. testing user is ' +aid);
                               	system.debug('testing user is pvalue ' +pvalue);
                                system.debug('testing user is svalue ' +svalue);
                                system.debug('testing user is d value' +dvalue);
                
                if(pValue > dvalue){
                    a.B2C_NPS_Score__c = ((pValue / sValue) * 100 ) - ((dValue / sValue) * 100 );    
                }else{
                    a.B2C_NPS_Score__c = 0;
                }
                sObjList.add(a);
            }
        }
        
        system.debug('sobject list is ' +sObjList );
        if(sObjList.size() > 0){
            List<Database.SaveResult> updateResults = Database.UPDATE(sObjList, false);
        }
    }
    
}