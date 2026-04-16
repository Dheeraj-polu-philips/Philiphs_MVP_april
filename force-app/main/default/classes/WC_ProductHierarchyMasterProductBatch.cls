/*===================================================================================
* Class :           WC_ProductHierarchyMasterProductBatch 
* Author :          Vaibhav Khodankar
* Version :         1.0
* Description :     Update the Master Product records as per the latest Product Hierarchy Records.
* Created Date :    23-Apr-2025
* Iteration :       1 
* Date Modified            Modified By             Description of the update
________________________________________________________________________________

==================================================================================*/
/*
* @description : Update the Spare Parts records as per the latest Product Hierarchy Records.
*/
public class WC_ProductHierarchyMasterProductBatch implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    private LIST<WC_Product_Hierarchy__c> phList = new List<WC_Product_Hierarchy__c>();
    private Map<String, WC_Product_Hierarchy__c> phMap = new Map<String, WC_Product_Hierarchy__c>();
    
    /**
* @description : execute
* @param sc
*/   
    public void execute(SchedulableContext sc) {
        WC_ProductHierarchyMasterProductBatch batchJob = new WC_ProductHierarchyMasterProductBatch();
        Database.executeBatch(batchJob);
    }
    
    /**
* @description  start
* @param bc
* @return Database.QueryLocator
*/ 
    public Database.QueryLocator start(Database.BatchableContext bc) {
        List<String> phKeys = new List<String>();
        String query;
        phList = [SELECT ID, WC_Prod_Hier__c, WC_BG_Description__c, WC_BU_Description__c, WC_MAG_Description__c, WC_AG_Description__c,
                  WC_PD_Description__c, WC_Reporting_Organization__c, WC_Status__c FROM WC_Product_Hierarchy__c
                  WHERE WC_Update_Master_Products__c = TRUE ORDER BY WC_Status__c DESC LIMIT 10];
        system.debug('phList--'+phList);
        if(phList.size() > 0){
            for(WC_Product_Hierarchy__c phRec: phList){
                phKeys.add(phRec.WC_Prod_Hier__c);
                phMap.put(phRec.WC_Prod_Hier__c,phRec);
            }
            
            query = 'SELECT ID, Business_Group_Name__c, Business_Unit_Name__c, Main_Article_Group_Name__c, Article_Group_Name__c, Product_Division_Name__c, Reporting_Organization__c, WC_Product_Hierarchy__c, WC_Prod_Hier_Lookup__c FROM Master_Product__c WHERE WC_Product_Hierarchy__c IN :phKeys';
        }
        else{
            query = 'SELECT ID FROM Master_Product__c WHERE ID = NULL';
        }
        
        system.debug('soql query--'+query);
        return Database.getQueryLocator(query);
    }
    
    /**
* @description  execute
* @param bc
* @param scope
*/ 
    public void execute(Database.BatchableContext bc, List<Master_Product__c> scope) {
        List<Master_Product__c> updateList = new List<Master_Product__c>();
        Id phLookupNull = null;
        if(scope != null && scope.size()>0){
            system.debug('scope size--'+scope.size());
            for(Master_Product__c mp: scope){
                // If Master Product PH is inactive, clear description and add in the update list
                if(phMap.get(mp.WC_Product_Hierarchy__c).WC_Status__c == 'Inactive'){
                    mp.WC_Prod_Hier_Lookup__c = phLookupNull;
                    updateList.add(mp);
                }
                // If Product2 PH is active and description is not matching then update the description and add in update list
                else if(phMap.get(mp.WC_Product_Hierarchy__c).WC_Status__c == 'Active'){
                    mp.Business_Group_Name__c = phMap.get(mp.WC_Product_Hierarchy__c).WC_BG_Description__c;
                    mp.Business_Unit_Name__c = phMap.get(mp.WC_Product_Hierarchy__c).WC_BU_Description__c;
                    mp.Main_Article_Group_Name__c = phMap.get(mp.WC_Product_Hierarchy__c).WC_MAG_Description__c;
                    mp.Article_Group_Name__c = phMap.get(mp.WC_Product_Hierarchy__c).WC_AG_Description__c;
                    mp.Product_Division_Name__c = phMap.get(mp.WC_Product_Hierarchy__c).WC_PD_Description__c;
                    mp.Reporting_Organization__c = phMap.get(mp.WC_Product_Hierarchy__c).WC_Reporting_Organization__c;
                    mp.WC_Prod_Hier_Lookup__c = phMap.get(mp.WC_Product_Hierarchy__c).Id;
                    updateList.add(mp);
                }
            }
        }
        
        System.debug('updateList--'+updateList.size());
        
        if (!updateList.isEmpty()){
            try{
                // Update Master Product records with all or none as false 
                Database.SaveResult[] saveProd2Res = Database.update(updateList, false);
                
                // handle update errors separately and create error log records for the Errors
                List<WC_Error_Log__c> errorList = new List<WC_Error_Log__c>();
                for(Database.SaveResult sr : saveProd2Res){
                    if (!sr.isSuccess()){
                        for(Database.Error err : sr.getErrors()){
                            String msgBody = err.getStatusCode()+' - Master Product fields that affected this error: '+err.getFields();
                            if((msgBody.contains('<') || msgBody.contains('<')) &&( !msgBody.contains('CDATA'))){
                                msgBody.replace('<','&lt;');
                                msgBody.replace('>','&gt;');
                                msgBody='<![CDATA['+msgBody+']]>';
                            }
                            
                            WC_Error_Log__c errorLogRecord = new WC_Error_Log__c(WC_Application_Name__c = 'WCMS', WC_Error_Description__c = 'Error in WC_ProductHierarchyMasterProductBatch class '+err.getMessage(), WC_Error_Status__c = 'New', WC_Internal_ID__c = sr.getId(), WC_Message_Body__c = msgBody, WC_Operation_Type__c = 'WC_ProductHierarchyMasterProductBatch');
                            errorList.add(errorLogRecord);
                        }
                    }
                }
                if(errorList.size()>0){
                    INSERT errorList;
                }
            }
            catch(DmlException e) {
                System.debug('Error updating records: ' + e.getMessage());
                WC_Error_Log__c errorLogRecord = new WC_Error_Log__c(WC_Application_Name__c = 'WCMS', WC_Error_Description__c = 'Error in WC_ProductHierarchyMasterProductBatch.execute: ' + e.getMessage(), WC_Error_Status__c = 'New', WC_Message_Body__c = e.getCause() + ' - Line Number : ' + e.getLineNumber() + ' - Stack Trace ' + e.getStackTraceString() , WC_Operation_Type__c = 'WC_ProductHierarchyMasterProductBatch');
                INSERT errorLogRecord;
            }
        }
    }
    
    /**
* @description  finish
* @param bc
*/ 
    public void finish(Database.BatchableContext bc) {
        if(phList.size() > 0){
            try{
                // Update the flag to false after processing the related Spare Part records.
                for(WC_Product_Hierarchy__c phRec: phList){
                    phRec.WC_Update_Master_Products__c = False;
                }
                UPDATE phList;
                
                // Schedule next batch
                WC_ProductHierarchyMasterProductBatch nextBatch = new WC_ProductHierarchyMasterProductBatch();
                Database.executeBatch(nextBatch, 200);
            }
            catch(DmlException e) {
                System.debug('Error updating records: ' + e.getMessage());
                WC_Error_Log__c errorLogRecord = new WC_Error_Log__c(WC_Application_Name__c = 'WCMS', WC_Error_Description__c = 'Error in WC_ProductHierarchyMasterProductBatch.finish: ' + e.getMessage(), WC_Error_Status__c = 'New', WC_Message_Body__c = e.getCause() + ' - Line Number : ' + e.getLineNumber() + ' - Stack Trace ' + e.getStackTraceString() , WC_Operation_Type__c = 'WC_ProductHierarchyMasterProductBatch');
                INSERT errorLogRecord;
            }
        }
    }
}