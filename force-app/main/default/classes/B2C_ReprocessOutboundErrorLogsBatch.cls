/*****
ClassName:     B2C_ReprocessOutboundErrorLogsBatch 
Description:   This class is written to re process the OUTBOUND errorlogs which has status as I12. 
Author:        Ajay Chandraferi
Last Modified: 28th Jan 2016
*****/

global inherited sharing class B2C_ReprocessOutboundErrorLogsBatch implements Schedulable, Database.Batchable<sObject>,Database.AllowsCallouts, Database.Stateful{
    
    set<Id> caseIdAlreadyProcessed = new set<Id>(); 
    set<Id> caseRecordIds_WorkShopCallOut = new set<Id>();    
    set<Id> caseRecordIds_GCSCAllOut = new  set<Id>();
    Map<Id, String> caseIdPrevStatusMap = new  map<Id, String>();
    Map<String,Id> internalIdCaseIdMap = new Map<String,Id>();
    Map <string,Case> caseIdCaseMap = new  Map <string,Case>();
    Map<String, set<Id>> WO_RO_CaseMap = new map<String, set<Id>>();
    
    public static String I12_STATUS = 'I12 – General System Error';
    public static String WOS = 'WOS';   
    public static String ROS = 'ROS';
    public static String NOACTION = 'NoAction'; 
    public static String WORK_ORDER_STATUS_FIELD = 'Work_Order_Status__c'; 
    public static String REPLACEMENT_ORDER_STATUS_FIELD = 'Replacement_Order_status__c'; 
    public static String SAME = 'SAME'; 
    public static String BLANK = 'BLANK'; 
    public static String CLOSED = 'Closed';
    
    // Order statuses
    public static String WOS_111_STATUS = 'WOS_111';
    public static String WOS_EC1_STATUS = 'WOS_EC1';
    public static String WOS_EC2_STATUS = 'WOS_EC2';
    public static String WOS_EC4_STATUS = 'WOS_EC4';
    public static String WOS_EC5_STATUS = 'WOS_EC5';
    public static String WOS_C35_STATUS = 'WOS_C35';
    public static String WOS_R57_STATUS = 'WOS_R57';
    public static String WOS_315_STATUS = 'WOS_315';
    public static String WOS_XX3_STATUS = 'WOS_XX3';

    public static String ROS_000_STATUS = '000 - Order Created';
    public static String ROS_R55_STATUS = 'R55 - Product Shipped';

    // Order status change map
    
    public static Map<String,String> prevStatus_StatusChangeMap =  new Map<String,String>{
       WOS_111_STATUS => WORK_ORDER_STATUS_FIELD +'##' + BLANK,
       WOS_EC1_STATUS => WORK_ORDER_STATUS_FIELD +'##' + SAME,
       WOS_EC2_STATUS => WORK_ORDER_STATUS_FIELD +'##' + SAME,
       WOS_EC4_STATUS => WORK_ORDER_STATUS_FIELD +'##' + SAME,
       WOS_EC5_STATUS => WORK_ORDER_STATUS_FIELD +'##' + SAME,
       WOS_C35_STATUS => WORK_ORDER_STATUS_FIELD +'##' + SAME,
       WOS_R57_STATUS => WORK_ORDER_STATUS_FIELD +'##' + SAME,       
       WOS_315_STATUS => REPLACEMENT_ORDER_STATUS_FIELD +'##' + ROS_000_STATUS,
       WOS_XX3_STATUS => REPLACEMENT_ORDER_STATUS_FIELD +'##' + ROS_000_STATUS              
   };
   
   
    /* This method processes query result in batches */
    global void execute(SchedulableContext SC)
    {
      B2C_ReprocessOutboundErrorLogsBatch batchInstance = new B2C_ReprocessOutboundErrorLogsBatch  ();
      database.executebatch(batchInstance, 1);
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query ='SELECT Id, Internal_ID__c, External_Status__c, Error_Status__c FROM Error_Log__c where Direction__c = \'Outbound\' AND Error_Status__c = \'New\' AND External_Status__c = \''+ I12_STATUS + '\' limit 2000' ;               
        return Database.getQueryLocator(query);
    }
   
    global void execute(Database.BatchableContext BC, list<sObject> scope){
        
        B2C_WorkorderInvokeService.isB2C_ReprocessOutboundErrrorLogsBatchRunning = true;
        caseIdPrevStatusMap = new  map<Id, String>();
        internalIdCaseIdMap = new Map<String,Id>();
        caseIdCaseMap = new  Map <string,Case>();
        WO_RO_CaseMap = new map<String, set<Id>>();
        Set<String> internalIds = new Set<String>();
        for(Error_Log__c errorlog : (list<Error_Log__c>) scope){
            if(errorlog.Internal_ID__c !=null){
                internalIds.add(errorlog.Internal_ID__c);
            }
        } 
          
        //Get Case Record on the basis of Case number received from Error Logs
        getCaseRecords(internalIds);
        
        // Get previous status value from case history records
        getPreviousStatuses();
             
        //update  Error logs on the basis of case updates on result
        processErrorLogs((list<Error_Log__c>) scope);
    }
   

    global void finish(Database.BatchableContext BC){
        if(!Test.isRunningTest()){
            // GCS Callout  
            if(caseRecordIds_GCSCAllOut != null && caseRecordIds_GCSCAllOut.size()  > 0){
                B2C_MakeGCSCallout_R55StatusBatch batchInstance = new B2C_MakeGCSCallout_R55StatusBatch(caseRecordIds_GCSCAllOut);
                database.executebatch(batchInstance, 1);
            } 
           
           // WorkShop Callout        
            if(caseRecordIds_WorkShopCallOut != null && caseRecordIds_WorkShopCallOut.size()  > 0){
                B2C_MakeWorkShopCallout_StatusBatch batchInstance = new B2C_MakeWorkShopCallout_StatusBatch(caseRecordIds_WorkShopCallOut);
                database.executebatch(batchInstance, 1);
            } 
        }
     
    }
    
    //Get Case Records using Internal Id ( Case Number) from Error Logs
    private void getCaseRecords(Set<String> internalIds){
    set<Id> setWOSCaseIds  = new set<Id>();
    set<Id> setNoActionCaseIds  = new set<Id>();
    for(Case caseObject:[SELECT id,caseNumber,Work_Order_Status__c,Replacement_Order_Status__c  FROM Case WHERE CaseNumber IN :internalIds and RecordType.name='Products']){           
            if(caseObject.Work_Order_Status__c == I12_STATUS){
                setWOSCaseIds.add(caseobject.id);
            }else if(caseObject.Work_Order_Status__c != I12_STATUS && caseObject.Replacement_Order_Status__c != I12_STATUS){
                setNoActionCaseIds.add(caseObject.id);
            }
            
            internalIdCaseIdMap.put(caseObject.CaseNumber,caseObject.id);
            caseIdCaseMap.put(caseObject.id,caseObject);
        }
            WO_RO_CaseMap.put(WOS,setWOSCaseIds);
            WO_RO_CaseMap.put(NOACTION,setNoActionCaseIds); 
    }     
    
    // Get Previous value of case "Work Order Status" from case History Object
    private void getPreviousStatuses(){
        if(WO_RO_CaseMap.get(WOS)!= null && WO_RO_CaseMap.get(WOS).size() >0 ){
            getPreviousStatusValues(WORK_ORDER_STATUS_FIELD,new List<id>(WO_RO_CaseMap.get(WOS)), WOS+'_' );
        }
        
    }
    
    // Get Previous value of case field from case History Object
    private void getPreviousStatusValues(String fieldName, list<Id> lstCaseIds, String fieldPreFix){    
        for(CaseHistory caseHistoryObj : [SELECT Id, CaseId, NewValue, Oldvalue FROM CaseHistory WHERE  CaseId in :lstCaseIds AND Field =:fieldName ORDER BY CreatedDate  ]){
            String newValueStr = String.valueOf(caseHistoryObj.NewValue);
            if(newValueStr!=null && newValueStr.equalsIgnoreCase(I12_Status) ){
                caseIdPrevStatusMap.put((Id)caseHistoryObj.CaseId, fieldPreFix + String.valueOf(caseHistoryObj.OldValue));
            }
        }
        if(Test.isRunningTest()){
            for(Integer index = 0; index < lstCaseIds.size(); index++){
                if(index == 0){
                    caseIdPrevStatusMap.put(lstCaseIds[index], fieldPreFix + 'EC1 - Escalation');
                }else if(index == 1){
                    caseIdPrevStatusMap.put(lstCaseIds[index], fieldPreFix + '315 - Replacement set shipped');
                }else{
                    caseIdPrevStatusMap.put(lstCaseIds[index], fieldPreFix + 'XYZ');
                }
            }
            
        }
    }    
    
    // process Error Logs    
    private void processErrorLogs(list<Error_Log__c> lstErrorLogs){        
        Map<Id,Case> lstCasesToUpdate = new Map<Id,Case>();
        Map<Id,Boolean> insertOperation = new Map<Id,Boolean>();
        set<Id>  noActionCaseIds = WO_RO_CaseMap.get(NOACTION); 
        for(Error_log__c errorLogObj : lstErrorLogs){
            Id caseId = internalIdCaseIdMap.get(errorLogObj.Internal_Id__c);
            
            Boolean isNoActionRequired = noActionCaseIds.contains(caseId);
            if(isNoActionRequired || caseIdAlreadyProcessed.contains(caseId)){
                errorLogObj.Error_Status__c = CLOSED;
            }
            if(caseId != null && !caseIdAlreadyProcessed.contains(caseId) && !isNoActionRequired){
                Case caseObj = caseIdCaseMap.get(caseId);
                if(caseObj != null && (caseObj.Work_Order_status__c == I12_STATUS  ||  caseObj.Replacement_Order_status__c == I12_STATUS)){
                    String prevStatusValue = caseIdPrevStatusMap.get(caseId); 
                    if(prevStatusValue != null){     
                        String prevStatusKey = prevStatusValue.substring(0,7);   
                        
                        if(processCase(caseObj,prevStatusValue)){
                            if(prevStatusKey.equalsIgnoreCase(WOS_315_STATUS) || prevStatusKey.equalsIgnoreCase(WOS_XX3_STATUS)){
                                caseRecordIds_GCSCAllOut.add(caseId);
                            } 
                            errorLogObj.Error_Status__c = CLOSED;
                            caseRecordIds_WorkShopCallOut.add(caseId);
                            lstCasesToUpdate.put(caseObj.id, caseObj);
                            insertOperation.put(caseObj.id, false);
                        }
                    }
                }
            }
            
            caseIdAlreadyProcessed.add(caseId);
        }           
         
        // Closed Error logs irrespective of Case update result. as Call Out will create new error log is there is a failure because of ESB 
        Database.Update(lstErrorLogs ,false);
        if(lstCasesToUpdate.values() != null && lstCasesToUpdate.values().size() > 0){
            Database.Update(lstCasesToUpdate.values() ,false);  
        }
        
        // Update Replacement Status of 315/XX3 WOS status to R55
        if(caseRecordIds_GCSCAllOut != null && caseRecordIds_GCSCAllOut.size()  > 0){
            reprocess_315_xx3_Cases(caseRecordIds_GCSCAllOut);
        } 
         
    }
    
     // process Error Logs    
    private Boolean processCase(Case caseInstance , String previousStatus){
        Boolean isUpdateRequired = false;
        String prevStatusKey = previousStatus.substring(0,7);
        String updateOrderStatusStr = prevStatus_StatusChangeMap.get(prevStatusKey);  
        if(!String.isBlank(updateOrderStatusStr)){
            isUpdateRequired =true;
            List<String> updateStatusSplits =  updateOrderStatusStr.split('##'); 
            if(updateStatusSplits  != null && updateStatusSplits .size() > 1){            
                String fieldName = updateStatusSplits[0];
                String updateStatus = updateStatusSplits[1];
                if(updateStatus == BLANK){
                    updateStatus = '';
                }else if(updateStatus == SAME){
                    updateStatus = previousStatus.substring(4);
                }
                caseInstance.put(fieldName, updateStatus);
            }
            
        }
        return isUpdateRequired;
    }
    
    // Save Case record twice for XX3 and 315 Replacement Order status
    private void reprocess_315_xx3_Cases( set<Id> caseIds){
        if(caseIds != null && caseIds.size() > 0){
            list<Case> lstCases = new list<Case>();
            for(Id caseId : caseIds){
                Case caseInstance = new case( id = caseId);
                caseInstance.Replacement_Order_status__c = ROS_R55_STATUS;
                lstCases.add(caseInstance);
            }       
            Database.update(lstCases,false);     
        }
         
    }
}