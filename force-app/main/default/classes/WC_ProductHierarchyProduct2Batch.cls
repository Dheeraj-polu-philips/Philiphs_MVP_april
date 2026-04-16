/*===================================================================================
* Class :           WC_ProductHierarchyProduct2Batch 
* Author :          Vaibhav Khodankar
* Version :         1.0
* Description :     Update the Product2 records as per the latest Product Hierarchy Records.
* Created Date :    15-Apr-2025
* Iteration :       1 
* Date Modified            Modified By             Description of the update
________________________________________________________________________________

==================================================================================*/
/*
* @description : Update the Product2 records as per the latest Product Hierarchy Records.
*/
public class WC_ProductHierarchyProduct2Batch implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    private LIST<WC_Product_Hierarchy__c> phList = new List<WC_Product_Hierarchy__c>();
    private Map<String, WC_Product_Hierarchy__c> phMap = new Map<String, WC_Product_Hierarchy__c>();
    
    /**
* @description : execute
* @param sc
*/   
    public void execute(SchedulableContext sc) {
        WC_ProductHierarchyProduct2Batch batchJob = new WC_ProductHierarchyProduct2Batch();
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
        phList = [SELECT WC_Prod_Hier__c, WC_BG_Description__c, WC_BU_Description__c, WC_MAG_Description__c, WC_AG_Description__c, WC_Status__c
                    FROM WC_Product_Hierarchy__c WHERE WC_Update_Product2__c = TRUE ORDER BY WC_Status__c DESC LIMIT 10];
        system.debug('phList--'+phList);
        if(phList.size() > 0){
            for(WC_Product_Hierarchy__c phRec: phList){
                phKeys.add(phRec.WC_Prod_Hier__c);
                phMap.put(phRec.WC_Prod_Hier__c,phRec);
            }
            
            query = 'SELECT ID, Business_Group__c, Business_Unit__c, Main_Article_Group__c, Article_Group__c, WC_Product_Hier_Formula__c FROM Product2 WHERE WC_Product_Hier_Formula__c IN :phKeys';
        }
        else{
            query = 'SELECT ID FROM Product2 WHERE ID = NULL';
        }
        
        system.debug('soql query--'+query);
        return Database.getQueryLocator(query);
    }
    
    /**
* @description  execute
* @param bc
* @param scope
*/ 
    public void execute(Database.BatchableContext bc, List<Product2> scope) {
        List<Product2> updateList = new List<Product2>();
        if(scope != null && scope.size()>0){
            system.debug('scope size--'+scope.size());
            for(Product2 prod: scope){
                // If Product2 PH is inactive, clear description and add in the update list
                if(phMap.get(prod.WC_Product_Hier_Formula__c).WC_Status__c == 'Inactive'){
                    prod.Business_Group__c = '';
                    prod.Business_Unit__c = ''; 
                    prod.Main_Article_Group__c = '';
                    prod.Article_Group__c = '';
                    updateList.add(prod);
                }
                // If Product2 PH is active and description is not matching then update the description and add in update list
                else if(phMap.get(prod.WC_Product_Hier_Formula__c).WC_Status__c == 'Active' && 
                        (phMap.get(prod.WC_Product_Hier_Formula__c).WC_BG_Description__c != prod.Business_Group__c || 
                         phMap.get(prod.WC_Product_Hier_Formula__c).WC_BU_Description__c != prod.Business_Unit__c || 
                         phMap.get(prod.WC_Product_Hier_Formula__c).WC_MAG_Description__c != prod.Main_Article_Group__c || 
                         phMap.get(prod.WC_Product_Hier_Formula__c).WC_AG_Description__c != prod.Article_Group__c)){
                             prod.Business_Group__c = phMap.get(prod.WC_Product_Hier_Formula__c).WC_BG_Description__c;
                             prod.Business_Unit__c = phMap.get(prod.WC_Product_Hier_Formula__c).WC_BU_Description__c;
                             prod.Main_Article_Group__c = phMap.get(prod.WC_Product_Hier_Formula__c).WC_MAG_Description__c;
                             prod.Article_Group__c = phMap.get(prod.WC_Product_Hier_Formula__c).WC_AG_Description__c;
                             updateList.add(prod);
                         }
            }
        }
        
        System.debug('updateList--'+updateList.size());
        
        if (!updateList.isEmpty()){
            try{
                // Update Product2 records with all or none as false 
                Database.SaveResult[] saveProd2Res = Database.update(updateList,false);
                
                // handle update errors separately and create error log records for the Errors
                List<WC_Error_Log__c> errorList = new List<WC_Error_Log__c>();
                for(Database.SaveResult sr : saveProd2Res){
                    if (!sr.isSuccess()){
                        for(Database.Error err : sr.getErrors()){
                            String msgBody = err.getStatusCode()+' - Product2 fields that affected this error: '+err.getFields();
                            if((msgBody.contains('<') || msgBody.contains('<')) &&( !msgBody.contains('CDATA'))){
                                msgBody.replace('<','&lt;');
                                msgBody.replace('>','&gt;');
                                msgBody='<![CDATA['+msgBody+']]>';
                            }
                                                        
                            WC_Error_Log__c errorLogRecord = new WC_Error_Log__c(WC_Application_Name__c = 'WCMS', WC_Error_Description__c = 'Error in WC_ProductHierarchyProduct2Batch class '+err.getMessage(), WC_Error_Status__c = 'New', WC_Internal_ID__c = sr.getId(), WC_Message_Body__c = msgBody, WC_Operation_Type__c = 'WC_ProductHierarchyProduct2Batch');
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
                WC_Error_Log__c errorLogRecord = new WC_Error_Log__c(WC_Application_Name__c = 'WCMS', WC_Error_Description__c = 'Error in WC_ProductHierarchyProduct2Batch.execute: ' + e.getMessage(), WC_Error_Status__c = 'New', WC_Message_Body__c = e.getCause() + ' - Line Number : ' + e.getLineNumber() + ' - Stack Trace ' + e.getStackTraceString() , WC_Operation_Type__c = 'WC_ProductHierarchyProduct2Batch');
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
                // Update the flag to false after processing the related Product2 records.
                for(WC_Product_Hierarchy__c phRec: phList){
                    phRec.WC_Update_Product2__c = False;
                }
                UPDATE phList;
                
                // Schedule next batch
                WC_ProductHierarchyProduct2Batch nextBatch = new WC_ProductHierarchyProduct2Batch();
                Database.executeBatch(nextBatch, 200);
            }
            catch(DmlException e) {
                System.debug('Error updating records: ' + e.getMessage());
                WC_Error_Log__c errorLogRecord = new WC_Error_Log__c(WC_Application_Name__c = 'WCMS', WC_Error_Description__c = 'Error in WC_ProductHierarchyProduct2Batch.finish: ' + e.getMessage(), WC_Error_Status__c = 'New', WC_Message_Body__c = e.getCause() + ' - Line Number : ' + e.getLineNumber() + ' - Stack Trace ' + e.getStackTraceString() , WC_Operation_Type__c = 'WC_ProductHierarchyProduct2Batch');
                INSERT errorLogRecord;
            }
        }
    }
}