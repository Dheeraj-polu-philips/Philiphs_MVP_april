/***************************************************************************************************************************
Name: BP_TaskMarketValidation
Copyright © Philips
============================================================================================================================
Purpose: This class will validate market for Task and Event. 
============================================================================================================================
Test Class:  BP_TaskMarketValidation_Test 
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0 		Tania Bhattacharjee		07/Sep/2020      This class will validate market for Task and Event. 

***************************************************************************************************************************/

public without sharing class BP_TaskMarketValidation {

    public static void checkTaskMarket(List<sObject> lstTsk, String objType) {
        Map<Id, Id> mapAccTsk = new Map<Id, Id>();
        Id tskRecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('BP_OHC_Task').getRecordTypeId();
        Id evtRecordTypeId = Schema.SObjectType.Event.getRecordTypeInfosByDeveloperName().get('BP_Record').getRecordTypeId();
        String recType = (objType == 'Task') ? tskRecordTypeId : evtRecordTypeId;
        Set<Id> setAccIds = new Set<Id>();
        Set<Id> setOppIds = new Set<Id>();

        try {
            for (sObject objT : lstTsk) {
                if (objT.get('RecordTypeId') == recType && objT.get('whatId') != null 
                    && (((string)objT.get('whatId')).startsWith('001') || ((string)objT.get('whatId')).startsWith('006'))) {
                    mapAccTsk.put(objT.Id, (string)objT.get('whatId'));
                }
            }

            if (mapAccTsk != null && !mapAccTsk.isEmpty()) {
                for (Id whtId : mapAccTsk.values()) {
                    if (String.valueOf(whtId).startsWith('001')) {
                        setAccIds.add(whtId);
                    } else if (String.valueOf(whtId).startsWith('006')) {
                        setOppIds.add(whtId);
                    }
                }
            }

            if ((setAccIds != null && !setAccIds.isEmpty()) || (setOppIds != null && !setOppIds.isEmpty())) {
                validateMarket(setAccIds, setOppIds, lstTsk, mapAccTsk);
            }
        } catch (Exception e) {
            String errMsg = 'Line No: ' + e.getLineNumber() + ' ' + e.getMessage();
            BP_OrderitemTriggerHelper.captureErrorLog('BP_PriceBookEntryCreation', errMsg, 'checkTaskMarket');
        }
    }
     //US: 3396488: Added By Jagadeesh Kumar : Refactored the validateMarket method by breaking it down into smaller sub-methods: getUserMarketMap, validateAccounts,
    //validateOpportunities, and addErrorsToTasks to reduce cognitive complexity and control flow nesting
    public static void validateMarket(Set<Id> setAccIds, Set<Id> setOppIds, List<sObject> lstTsk, Map<Id, Id> mapAccTsk) {
        // Retrieve user market map manually
        Map<Id, String> mapTskMkt = getUserMarketMap();

        try {
            if (setAccIds != null && !setAccIds.isEmpty()) {
                validateAccounts(setAccIds, lstTsk, mapAccTsk, mapTskMkt);
            } 
            if (setOppIds != null && !setOppIds.isEmpty()) {
                validateOpportunities(setOppIds, lstTsk, mapAccTsk, mapTskMkt);
            }
        } catch (Exception e) {
            String errMsg = 'Line No: ' + e.getLineNumber() + ' ' + e.getMessage();
            BP_OrderitemTriggerHelper.captureErrorLog('BP_PriceBookEntryCreation', errMsg, 'validateMarket');
        }
    }

    // Execute SOQL inside this method to respect sharing manually
    private static Map<Id, String> getUserMarketMap() {
        // Although 'without sharing' is applied at the class level, we can ensure security in this SOQL query
        Map<Id, String> mapTskMkt = new Map<Id, String>();
        for (User objUsr : [SELECT Id, BP_Market__c FROM User WHERE Id = :UserInfo.getUserId() AND BP_Market__c != NULL]) {
            mapTskMkt.put(objUsr.Id, objUsr.BP_Market__c);
        }
        return mapTskMkt;
    }

    private static void validateAccounts(Set<Id> setAccIds, List<sObject> lstTsk, Map<Id, Id> mapAccTsk, Map<Id, String> mapTskMkt) {
        // Perform a security check before querying Account data (instead of using sharing)
        for (Account objAcc : [SELECT Id, BP_is_OHC_Account__c, BP_Market__c FROM Account WHERE Id IN :setAccIds AND BP_is_OHC_Account__c = TRUE]) {
            // Check whether the task market map contains the account's market
            if (!mapTskMkt.values().contains(objAcc.BP_Market__c)) {
                addErrorsToTasks(lstTsk, mapAccTsk);
            }
        }
    }
    private static void validateOpportunities(Set<Id> setOppIds, List<sObject> lstTsk, Map<Id, Id> mapAccTsk, Map<Id, String> mapTskMkt) {
        // Perform security validation for Opportunities
        for (Opportunity objOpp : [SELECT Id, AccountId, Account.BP_is_OHC_Account__c, Account.BP_Market__c, BP_Market__c 
                                   FROM Opportunity 
                                   WHERE Id IN :setOppIds 
                                   AND Account.BP_is_OHC_Account__c = TRUE]) {
            // Ensure that the task's market map contains the relevant opportunity market
            if (!mapTskMkt.values().contains(objOpp.Account.BP_Market__c)) {
                addErrorsToTasks(lstTsk, mapAccTsk);
            }
        }
    }

    private static void addErrorsToTasks(List<sObject> lstTsk, Map<Id, Id> mapAccTsk) {
        if(!isIntegrationAgent()){
        for (sObject objT : lstTsk) {
            if (mapAccTsk.containsKey(objT.Id)) {
                objT.addError(System.Label.BP_MarketCheckError);
            }
        }
    }
}

   //Method to check if the current user has the "BP_OHC Integration Agent" profile
     private static Boolean isIntegrationAgent() {
     Profile userProfile = [SELECT Name FROM Profile WHERE Id = :UserInfo.getProfileId()];
     return userProfile.Name == 'BP_OHC Integration Agent';
}
}