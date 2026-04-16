/*===================================================================================
* Class :           WC_ProcessProdHierarchyController 
* Author :          Vaibhav Khodankar
* Version :         1.0
* Description :     Process Product Hierarchy Rules on Product Hierarchy
* Created Date :    26-Aug-2024
* Iteration :       1
* Date Modified             Modified By             Description of the update
	2025-04-21			Vaibhav Khodankar			User Story 3644854: In Product hierarchy management, include Product2 Object
==================================================================================*/
public without sharing class WC_ProcessProdHierarchyController {
    // Class level properties
    private static List<WC_Product_Hierarchy__c> deletedPHList {get;set;}
    private static List<WC_Product_Hierarchy__c> unchangedDraftPHList {get;set;}
    private static Map<String, WC_Product_Hierarchy__c> unchangedProcessedPHMap {get;set;}
    private static Map<String, WC_Product_Hierarchy__c> mapDraftPH {get;set;}
    private static Map<String, WC_Product_Hierarchy__c> mapProcessedPH {get;set;}
    private static final String PH_STATUS_ACTIVE = 'Active';
    private static final String PH_STATUS_DRAFT = 'Draft';
    private static final String PH_STATUS_INACTIVE = 'InActive';
    private static final string lineNumber = '- Line Number :';
    private static final string stackTrace='- Stack Trace';
    
     /*
    * Description: Process Product Hierarchy
    * Parameter: None
    * Return: Boolean
    * US: #3304187 - Design & Build Product Tree Management
    */
    @AuraEnabled
    public static Boolean processProductHierarchy(){
        processProductHierarchyFuture();
        return true;
    }
    
    /*
    * Description: Process Product Hierarchy
    * Parameter: None
    * Return: Boolean
    * US: #3304187 - Design & Build Product Tree Management
    */
    @future
    public static void processProductHierarchyFuture(){
        // Declaration
        List<WC_Product_Hierarchy_Rule__c> phRules = new List<WC_Product_Hierarchy_Rule__c>();
        List<WC_Product_Hierarchy_Log__c> prLogs = new List<WC_Product_Hierarchy_Log__c>();
        List<WC_Product_Hierarchy__c> phUpdate = new List<WC_Product_Hierarchy__c>();
        
        Map<string, WC_Product_Hierarchy__c> phUpdateMap = new Map<string, WC_Product_Hierarchy__c>();
        String claimableKeys = '';
        String repOrgKeys = '';
        String spareKeys = '';
        String fgKeys = '';
        String pgKeys = '';
        String isModuleKeys = ''; // SPARE_PART_CHANGE
        Savepoint sp = Database.setSavepoint(); 
        
        boolean response = false;
        try{
            // Compare the PH records and get comparison output data.
            setPHCompareLists();
            
            // For deleted records, update the Valid End date to today's date and set Status as Inactive
            if(deletedPHList.size() > 0){
                prLogs.add(handleDeletedRecords());
            }
            
            // For unchanged records, update the Status as Active for the new Ids and Inactive for the old Ids.
            if(unchangedDraftPHList.size() > 0){
                prLogs.add(handleUnchangedDraftPH());
            }
            
            if(unchangedProcessedPHMap.size() > 0){
                prLogs.add(handleUnchangedProcessedPH());
            }
            
            // For New records, 
            // 	Get list of Active PH Rules ordered by Sequence Number in ascending manner.
            phRules = getProductHierarchyRules();
            System.debug('Active Product Hierarchy Rules '+phRules);
            
            // For Each Rule
            for(WC_Product_Hierarchy_Rule__c phRule : phRules){
                System.debug('Current Rule'+ phRule);
                WC_Product_Hierarchy_Log__c prLog = new WC_Product_Hierarchy_Log__c();
                
                prLog.Name = phRule.Name;
                prLog.WC_Rule_Id__c = phRule.Name;
                prLog.WC_DateTime__c = System.Now();
                
                // Build the dynamic SOQL to fetch the matching Draft PH records.
                string query = getQueryString(phRule);
                System.debug('Dyanamic SOQL '+ query);
                
                // Get the matching records from Product Hierarchy
                List<WC_Product_Hierarchy__c> phResults = database.query(query);
                System.debug('Matching Product Hierarchy Records '+ phResults);
                
                // 	Set the value of respective column based on Rule for the matching records
                if(phResults != NULL && phResults.size() > 0){
                    Integer processedCount = 0;
                    for(WC_Product_Hierarchy__c phResult :phResults){
                        // Handle Claimable Logic
                        if(phRule.WC_Column_Name__c.toUpperCase() == 'CLAIMABLE'){
                            phResult.WC_Claimable__c = (phRule.WC_Result__c.toUpperCase() == 'Y') ? True : False;
                            
                            // START Changes for US#3644854
                            phResult.WC_Update_Master_Products__c = TRUE;
                            phResult.WC_Update_Product2__c = TRUE; 
                            phResult.WC_Update_Spare_Parts__c = TRUE;
                            // END Changes for US#3644854
                            
                            phResult.WC_Status__c = PH_STATUS_ACTIVE;
                            
                            
                            if(!claimableKeys.contains(phResult.Id)){
                                processedCount++;
                                claimableKeys = claimableKeys + phResult.Id + ',';
                                if(!phUpdateMap.containsKey(phResult.Id)){
                                    phUpdateMap.put(phResult.Id, phResult);
                                }
                                else{
                                    WC_Product_Hierarchy__c ph = phUpdateMap.get(phResult.Id);
                                    ph.WC_Claimable__c = (phRule.WC_Result__c.toUpperCase() == 'Y') ? True : False;
                                    phUpdateMap.put(phResult.Id, ph);
                                }
                            }
                        }
                        
                        // Handle Reporting Organization Logic
                        if(phRule.WC_Column_Name__c.toUpperCase() == 'REPORTING_ORGANIZATION' ){
                            phResult.WC_Reporting_Organization__c = phRule.WC_Result__c;
                            
                            // START Changes for US#3644854
                            phResult.WC_Update_Master_Products__c = TRUE;
                            phResult.WC_Update_Product2__c = TRUE; 
                            phResult.WC_Update_Spare_Parts__c = TRUE;
                            // END Changes for US#3644854
                            
                            phResult.WC_Status__c = PH_STATUS_ACTIVE;
                            
                            if(!repOrgKeys.contains(phResult.Id)){
                                processedCount++;
                                repOrgKeys = repOrgKeys + phResult.Id + ',';
                                if(!phUpdateMap.containsKey(phResult.Id)){
                                    phUpdateMap.put(phResult.Id, phResult);
                                }
                                else{
                                    WC_Product_Hierarchy__c ph = phUpdateMap.get(phResult.Id);
                                    ph.WC_Reporting_Organization__c = phRule.WC_Result__c;
                                    phUpdateMap.put(phResult.Id, ph);
                                }
                            }
                        }
                        
                        // Handle LOAD_AS_SPARE Logic
                        if(phRule.WC_Column_Name__c.toUpperCase() == 'LOAD_AS_SPARE'){
                            phResult.WC_Load_As_Spare__c = (phRule.WC_Result__c.toUpperCase() == 'Y') ? True : False;
                            
                            // START Changes for US#3644854
                            phResult.WC_Update_Master_Products__c = TRUE;
                            phResult.WC_Update_Product2__c = TRUE; 
                            phResult.WC_Update_Spare_Parts__c = TRUE;
                            // END Changes for US#3644854
                            
                            phResult.WC_Status__c = PH_STATUS_ACTIVE;
                            
                            if(!spareKeys.contains(phResult.Id)){
                                processedCount++;
                                spareKeys = spareKeys + phResult.Id + ',';
                                if(!phUpdateMap.containsKey(phResult.Id)){
                                    phUpdateMap.put(phResult.Id, phResult);
                                }
                                else{
                                    WC_Product_Hierarchy__c ph = phUpdateMap.get(phResult.Id);
                                    ph.WC_Load_As_Spare__c = (phRule.WC_Result__c.toUpperCase() == 'Y') ? True : False;
                                    phUpdateMap.put(phResult.Id, ph);
                                }
                            }
                        }
                        
                        // Handle LOAD_AS_FG Logic
                        if(phRule.WC_Column_Name__c.toUpperCase() == 'LOAD_AS_FG'){
                            phResult.WC_Load_As_FG__c = (phRule.WC_Result__c.toUpperCase() == 'Y') ? True : False;
                            
                            // START Changes for US#3644854
                            phResult.WC_Update_Master_Products__c = TRUE;
                            phResult.WC_Update_Product2__c = TRUE; 
                            phResult.WC_Update_Spare_Parts__c = TRUE;
                            // END Changes for US#3644854
                            
                            phResult.WC_Status__c = PH_STATUS_ACTIVE;
                            
                            if(!fgKeys.contains(phResult.Id)){
                                processedCount++;
                                fgKeys = fgKeys + phResult.Id + ',';
                                if(!phUpdateMap.containsKey(phResult.Id)){
                                    phUpdateMap.put(phResult.Id, phResult);
                                }
                                else{
                                    WC_Product_Hierarchy__c ph = phUpdateMap.get(phResult.Id);
                                    ph.WC_Load_As_FG__c = (phRule.WC_Result__c.toUpperCase() == 'Y') ? True : False;
                                    phUpdateMap.put(phResult.Id, ph);
                                }
                            }
                        }
                         
                        // Handle PRODUCT_GROUP Logic
                        if(phRule.WC_Column_Name__c.toUpperCase() == 'PRODUCT_GROUP' ){
                            phResult.WC_Product_Group__c = phRule.WC_Result__c;
                            
                            // START Changes for US#3644854
                            phResult.WC_Update_Master_Products__c = TRUE;
                            phResult.WC_Update_Product2__c = TRUE; 
                            phResult.WC_Update_Spare_Parts__c = TRUE;
                            // END Changes for US#3644854
                            
                            phResult.WC_Status__c = PH_STATUS_ACTIVE;
                            
                            if(!pgKeys.contains(phResult.Id)){
                                processedCount++;
                                pgKeys = pgKeys + phResult.Id + ',';
                                if(!phUpdateMap.containsKey(phResult.Id)){
                                    phUpdateMap.put(phResult.Id, phResult);
                                }
                                else{
                                    WC_Product_Hierarchy__c ph = phUpdateMap.get(phResult.Id);
                                    ph.WC_Product_Group__c = phRule.WC_Result__c;
                                    phUpdateMap.put(phResult.Id, ph);
                                }
                            }
                        }
                        
                        // Handle IS_MODULE Logic        SPARE_PART_CHANGE 
                        if(phRule.WC_Column_Name__c.toUpperCase() == 'IS_MODULE'){
                            phResult.WC_IsModule__c = (phRule.WC_Result__c.toUpperCase() == 'Y') ? True : False;
                            
                            // START Changes for US#3644854
                            phResult.WC_Update_Master_Products__c = TRUE;
                            phResult.WC_Update_Product2__c = TRUE; 
                            phResult.WC_Update_Spare_Parts__c = TRUE;
                            // END Changes for US#3644854
                            
                            phResult.WC_Status__c = PH_STATUS_ACTIVE;
                            
                            if(!isModuleKeys.contains(phResult.Id)){
                                processedCount++;
                                isModuleKeys = isModuleKeys + phResult.Id + ',';
                                if(!phUpdateMap.containsKey(phResult.Id)){
                                    phUpdateMap.put(phResult.Id, phResult);
                                }
                                else{
                                    WC_Product_Hierarchy__c ph = phUpdateMap.get(phResult.Id);
                                    ph.WC_IsModule__c = (phRule.WC_Result__c.toUpperCase() == 'Y') ? True : False;
                                    phUpdateMap.put(phResult.Id, ph);
                                }
                            }
                        }
                    }
                    
                    if(phRule.WC_Column_Name__c.toUpperCase() == 'CLAIMABLE' ||
                       phRule.WC_Column_Name__c.toUpperCase() == 'REPORTING_ORGANIZATION' ||
                       phRule.WC_Column_Name__c.toUpperCase() == 'LOAD_AS_SPARE' ||
                       phRule.WC_Column_Name__c.toUpperCase() == 'LOAD_AS_FG' ||
                       phRule.WC_Column_Name__c.toUpperCase() == 'PRODUCT_GROUP' ||
                       phRule.WC_Column_Name__c.toUpperCase() == 'IS_MODULE'){
                        prLog.WC_Message__c = 'Processed ' + processedCount + ' records.'; 
                    }
                    else{
                        prLog.WC_Message__c = 'No matching column found for ' +phResults.size()+ ' records.'; 
                    }
                }
                else{
                    prLog.WC_Message__c = 'No matching records found.'; 
                }
                
                System.debug('Log Record '+ prLog);
                prLogs.add(prLog);
                // 	Proceed for next Rule.
            }
            
            // 	Set status of all Draft PH records as Active.
            System.debug('Product Hierarchy Updates '+ phUpdate.size());
            
            if(phUpdateMap.size() > 0){
                UPDATE phUpdateMap.values();
            }
            
            List<WC_Product_Hierarchy__c> draftPH = [SELECT ID From WC_Product_Hierarchy__c WHERE WC_Status__c = :PH_STATUS_DRAFT];
            for(WC_Product_Hierarchy__c ph : draftPH){
                ph.WC_Status__c = PH_STATUS_ACTIVE;
            }
            if(draftPH.size() > 0){
                UPDATE draftPH;
            } 
            
            Database.releaseSavepoint(sp);
            response = true;
        }catch(Exception ex){
            Database.rollback(sp);
            System.debug('Error in WC_ProcessProdHierarchyController.ProcessProductHierarchy'+ ex);
            WC_ErrorLoggerClass.ErrorLog log = new WC_ErrorLoggerClass.ErrorLog();
            log.errorDescription =  'Error in WC_ProcessProdHierarchyController.ProcessProductHierarchy ' + ex.getMessage() ;
            log.messageBody  = ex.getCause() + lineNumber+ex.getLineNumber() + stackTrace+ex.getStackTraceString();
            WC_ErrorLoggerClass.addErrorLog(Log);
            WC_Product_Hierarchy_Log__c prExLog = new WC_Product_Hierarchy_Log__c();
            prExLog.WC_Rule_Id__c = 'Exception';
            prExLog.WC_DateTime__c = System.Now();
            prExLog.WC_Message__c = 'Error in WC_ProcessProdHierarchyController.ProcessProductHierarchy ' + ex.getMessage() ; 
            INSERT prExLog;
        }finally{
            if(prLogs.size() > 0){
                INSERT prLogs;
            }
        }
    }
    
    /*
    * Description: sets the list of Product Hierarchy Comparison
    * Parameter: None
    * Return: List<ProdHierarchyCmpWrapper>
    * US: #3304187 - Design & Build Product Tree Management
    */
    private static void setPHCompareLists(){
        // Variable Declaration
        List<WC_Product_Hierarchy__c> phRecords = new List<WC_Product_Hierarchy__c>();
        mapDraftPH = new Map<String, WC_Product_Hierarchy__c>();
        mapProcessedPH = new Map<String, WC_Product_Hierarchy__c>();
        deletedPHList = new List<WC_Product_Hierarchy__c>();
        unchangedDraftPHList = new List<WC_Product_Hierarchy__c>();
        unchangedProcessedPHMap = new Map<String, WC_Product_Hierarchy__c>();
        
        try{
            // Get PH records
            phRecords = [SELECT ID, WC_Prod_Hier__c, WC_Status__c, WC_Claimable__c, WC_Load_As_FG__c, WC_Load_As_Spare__c,
                         WC_Product_Group__c, WC_Reporting_Organization__c, WC_Service_Part__c, WC_Spare_Part__c, WC_IsModule__c,
                         WC_BG_Description__c, WC_BU_Description__c, WC_MAG_Description__c, WC_AG_Description__c
                         FROM WC_Product_Hierarchy__c
                         WHERE WC_Status__c = :PH_STATUS_DRAFT OR WC_Status__c = :PH_STATUS_ACTIVE];
            
            // Prepare map of draft and processed records.
            if(phRecords != NULL && phRecords.size() > 0){
                for(WC_Product_Hierarchy__c phRec:phRecords){
                    if(phRec.WC_Status__c == PH_STATUS_DRAFT){
                        mapDraftPH.put(phRec.WC_Prod_Hier__c, phRec);
                    }
                    else{
                        mapProcessedPH.put(phRec.WC_Prod_Hier__c, phRec);
                    }
                }
                
                if(mapDraftPH == null || mapDraftPH.size() == 0){
                    string errorMessage = 'No Draft Product Hierarchy Found';
                    HandledException auraEx = new HandledException(errorMessage);
                    auraEx.setMessage(errorMessage);
                    throw auraEx;
                }
                else{
                    for(string draftKey: mapDraftPH.keySet()){
                        if(mapProcessedPH.containsKey(draftKey)){
                            // add to the unchanged list
                            unchangedDraftPHList.add(mapDraftPH.get(draftKey));
                            unchangedProcessedPHMap.put(draftKey, mapProcessedPH.get(draftKey));
                        }
                    }
                    for(string processKey: mapProcessedPH.keySet()){
                        if(!mapDraftPH.containsKey(processKey)){
                            // add to the deleted PH list
                            deletedPHList.add(mapProcessedPH.get(processKey));
                        }
                    }
                } 
            }
            else{
                string errorMessage = 'No Draft/Active Product Hierarchy Found';
                HandledException auraEx = new HandledException(errorMessage);
                auraEx.setMessage(errorMessage);
                throw auraEx;
            }
        }catch(Exception ex){
            System.debug('Error in WC_ProcessProdHierarchyController.setPHCompareLists'+ ex);
            WC_ErrorLoggerClass.ErrorLog log = new WC_ErrorLoggerClass.ErrorLog();
            log.errorDescription =  'Error in WC_ProcessProdHierarchyController.setPHCompareLists' + ex.getMessage() ;
            log.messageBody  = ex.getCause()+lineNumber+ex.getLineNumber()+stackTrace+ex.getStackTraceString();
            WC_ErrorLoggerClass.addErrorLog(Log);
            throw ex;
        }
    }
    
    /*
    * Description: Handle removed PH records.
    * Parameter: None
    * Return: WC_Product_Hierarchy_Log__c
    * US: #3304187 - Design & Build Product Tree Management
    */
    private static WC_Product_Hierarchy_Log__c handleDeletedRecords(){
        for(WC_Product_Hierarchy__c delPH: deletedPHList){
            delPH.WC_Valid_End__c = System.Today();
            delPH.WC_Status__c = PH_STATUS_INACTIVE;
            
            // START Changes for US#3644854
            delPH.WC_Update_Master_Products__c = TRUE;
            delPH.WC_Update_Product2__c = TRUE; 
            delPH.WC_Update_Spare_Parts__c = TRUE;
            // END Changes for US#3644854
        }
        UPDATE deletedPHList;
        
        // Insert Log record
        WC_Product_Hierarchy_Log__c prLog = new WC_Product_Hierarchy_Log__c();
        prLog.Name = 'Deactivated Records';
        prLog.WC_Rule_Id__c = '';
        prLog.WC_DateTime__c = System.Now();
        prLog.WC_Message__c = 'Changed status to Inactive for ' + deletedPHList.size() + ' records'; 
        
        return prLog;
    }
    
    /*
    * Description: Handle unchanged Draft PH records.
    * Parameter: None
    * Return: WC_Product_Hierarchy_Log__c
    * US: #3304187 - Design & Build Product Tree Management
    */
    private static WC_Product_Hierarchy_Log__c handleUnchangedDraftPH(){
        for(WC_Product_Hierarchy__c draftPH: unchangedDraftPHList){
            draftPH.WC_Status__c = PH_STATUS_ACTIVE;
            draftPH.WC_Claimable__c = unchangedProcessedPHMap.get(draftPH.WC_Prod_Hier__c).WC_Claimable__c;
            draftPH.WC_Load_As_FG__c = unchangedProcessedPHMap.get(draftPH.WC_Prod_Hier__c).WC_Load_As_FG__c;
            draftPH.WC_Load_As_Spare__c = unchangedProcessedPHMap.get(draftPH.WC_Prod_Hier__c).WC_Load_As_Spare__c;
            draftPH.WC_Product_Group__c = unchangedProcessedPHMap.get(draftPH.WC_Prod_Hier__c).WC_Product_Group__c;
            draftPH.WC_Reporting_Organization__c = unchangedProcessedPHMap.get(draftPH.WC_Prod_Hier__c).WC_Reporting_Organization__c;
            draftPH.WC_Service_Part__c = unchangedProcessedPHMap.get(draftPH.WC_Prod_Hier__c).WC_Service_Part__c;
            draftPH.WC_Spare_Part__c = unchangedProcessedPHMap.get(draftPH.WC_Prod_Hier__c).WC_Spare_Part__c;
            draftPH.WC_IsModule__c = unchangedProcessedPHMap.get(draftPH.WC_Prod_Hier__c).WC_IsModule__c;
            
            // START Changes for US#3644854
            draftPH.WC_Update_Master_Products__c = TRUE;
            
            // Set flag to update related product2 records only if the description is changed.
            if(draftPH.WC_BG_Description__c != mapProcessedPH.get(draftPH.WC_Prod_Hier__c).WC_BG_Description__c || 
               draftPH.WC_BU_Description__c != mapProcessedPH.get(draftPH.WC_Prod_Hier__c).WC_BU_Description__c || 
               draftPH.WC_MAG_Description__c != mapProcessedPH.get(draftPH.WC_Prod_Hier__c).WC_MAG_Description__c || 
               draftPH.WC_AG_Description__c != mapProcessedPH.get(draftPH.WC_Prod_Hier__c).WC_AG_Description__c){
                   draftPH.WC_Update_Product2__c = TRUE;
               }
            // END Changes for US#3644854
        }
        
        UPDATE unchangedDraftPHList;
        
        // Insert Log record
        WC_Product_Hierarchy_Log__c prLog = new WC_Product_Hierarchy_Log__c();
        prLog.Name = 'Activated Unchanged Draft Records';
        prLog.WC_Rule_Id__c = '';
        prLog.WC_DateTime__c = System.Now();
        prLog.WC_Message__c = 'Changed status to Active for ' + unchangedDraftPHList.size() + ' draft unchanged records'; 
        return prLog;
    }
    
    /*
    * Description: Handle unchanged Processed PH records.
    * Parameter: None
    * Return: WC_Product_Hierarchy_Log__c
    * US: #3304187 - Design & Build Product Tree Management
    */
    private static WC_Product_Hierarchy_Log__c handleUnchangedProcessedPH(){
        List<WC_Product_Hierarchy__c> phUpdtList = new List<WC_Product_Hierarchy__c>();
        for(String phKey: unchangedProcessedPHMap.Keyset()){
            WC_Product_Hierarchy__c procPH = unchangedProcessedPHMap.get(phKey);
            procPH.WC_Status__c = PH_STATUS_INACTIVE;
            phUpdtList.add(procPH);
        }
        UPDATE phUpdtList;
        
        WC_Product_Hierarchy_Log__c prLog = new WC_Product_Hierarchy_Log__c();
        prLog.Name = 'Deactivated Unchanged Processed Records';
        prLog.WC_Rule_Id__c = '';
        prLog.WC_DateTime__c = System.Now();
        prLog.WC_Message__c = 'Changed status to Inactive for ' + phUpdtList.size() + ' existing unchanged records';
        return prLog;
    }
    
    /*
    * Description: Return the query to get matching PH records
    * Parameter: None
    * Return: String
    * US: #3304187 - Design & Build Product Tree Management
    */
    private static string getQueryString(WC_Product_Hierarchy_Rule__c phRule){
        String query;
        try{
            // Build the dynamic SOQL to fetch the matching Draft PH records.
                query = 'SELECT ID From WC_Product_Hierarchy__c WHERE WC_Status__c = \''+ PH_STATUS_DRAFT +'\' ';
                
                if(phRule.WC_PD__c != 'N.A.' && phRule.WC_PD__c != 'NULL' && phRule.WC_PD__c != 'FILL'){
                    query = query + 'AND WC_PD__c = \'' + phRule.WC_PD__c+'\' ';               
                }
                if(phRule.WC_PD__c == 'NULL'){
                    query = query + 'AND WC_PD__c = \'\' ';               
                }
                if(phRule.WC_PD__c == 'FILL'){
                    query = query + 'AND WC_PD__c != \'\' ';               
                }
                if(phRule.WC_BG__c != 'N.A.' && phRule.WC_BG__c != 'NULL' && phRule.WC_BG__c != 'FILL'){
                    query = query + 'AND WC_BG__c = \'' + phRule.WC_BG__c+'\' ';               
                }
                if(phRule.WC_BG__c == 'NULL'){
                    query = query + 'AND WC_BG__c = \'\' ';               
                }
                if(phRule.WC_BG__c == 'FILL'){
                    query = query + 'AND WC_BG__c != \'\' ';               
                }
                if(phRule.WC_BU__c != 'N.A.' && phRule.WC_BU__c != 'NULL' && phRule.WC_BU__c != 'FILL'){
                    query = query + 'AND WC_BU__c = \'' + phRule.WC_BU__c+'\' ';               
                }
                if(phRule.WC_BU__c == 'NULL'){
                    query = query + 'AND WC_BU__c = \'\' ';               
                }
                if(phRule.WC_BU__c == 'FILL'){
                    query = query + 'AND WC_BU__c != \'\' ';               
                }
                if(phRule.WC_MAG__c != 'N.A.' && phRule.WC_MAG__c != 'NULL' && phRule.WC_MAG__c != 'FILL'){
                    query = query + 'AND WC_MAG__c = \'' + phRule.WC_MAG__c+'\' ';               
                }
                if(phRule.WC_MAG__c == 'NULL'){
                    query = query + 'AND WC_MAG__c = \'\' ';               
                }
                if(phRule.WC_MAG__c == 'FILL'){
                    query = query + 'AND WC_MAG__c != \'\' ';               
                }
                if(phRule.WC_AG__c != 'N.A.' && phRule.WC_AG__c != 'NULL' && phRule.WC_AG__c != 'FILL'){
                    query = query + 'AND WC_AG__c = \'' + phRule.WC_AG__c+'\' ';               
                }
                if(phRule.WC_AG__c == 'NULL'){
                    query = query + 'AND WC_AG__c = \'\' ';               
                }
                if(phRule.WC_AG__c == 'FILL'){
                    query = query + 'AND WC_AG__c != \'\' ';               
                }
                if(phRule.WC_Description__c != 'N.A.' && phRule.WC_Description__c != 'NULL'){
                    query = query + 'AND (WC_BG_Description__c LIKE \''+ 
                        phRule.WC_Description__c +'\' OR WC_BU_Description__c LIKE \''+
                        phRule.WC_Description__c+ '\' OR WC_MAG_Description__c LIKE \''+
                        phRule.WC_Description__c+ '\' OR WC_AG_Description__c LIKE \''+
                        phRule.WC_Description__c+ '\')';               
                }
            return query;
        }
        catch(Exception ex){
            System.debug('Error in WC_ProcessProdHierarchyController.getQueryString'+ ex);
            WC_ErrorLoggerClass.ErrorLog log = new WC_ErrorLoggerClass.ErrorLog();
            log.errorDescription =  'Error in WC_ProcessProdHierarchyController.getQueryString' + ex.getMessage() ;
            log.messageBody  = ex.getCause()+lineNumber+ex.getLineNumber()+stackTrace+ex.getStackTraceString();
            WC_ErrorLoggerClass.addErrorLog(Log);
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    /*
    * Description: Return the list of WC_Product_Hierarchy_Rule__c
    * Parameter: None
    * Return: List<WC_Product_Hierarchy_Rule__c>
    * US: #3304187 - Design & Build Product Tree Management
    */
    private static List<WC_Product_Hierarchy_Rule__c> getProductHierarchyRules(){
        List<WC_Product_Hierarchy_Rule__c> response = new List<WC_Product_Hierarchy_Rule__c>();
        try{
            response = [SELECT Id, Name, WC_AG__c, WC_BG__c, WC_BU__c, WC_Column_Name__c, WC_Description__c,
                        WC_MAG__c, WC_PD__c, WC_Result__c, WC_Sequence__c FROM WC_Product_Hierarchy_Rule__c
                        WHERE WC_Active__c = True ORDER BY WC_Column_Name__c, WC_Sequence__c ASC ];
            return response;
        }
        catch(Exception ex){
            System.debug('Error in WC_ProcessProdHierarchyController.getProductHierarchyRules'+ ex);
            WC_ErrorLoggerClass.ErrorLog log = new WC_ErrorLoggerClass.ErrorLog();
            log.errorDescription =  'Error in WC_ProcessProdHierarchyController.getProductHierarchyRules' + ex.getMessage() ;
            log.messageBody  = ex.getCause()+lineNumber+ex.getLineNumber()+stackTrace+ex.getStackTraceString();
            WC_ErrorLoggerClass.addErrorLog(Log);
            throw new AuraHandledException(ex.getMessage());
        }
    }
}