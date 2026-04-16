/*===================================================================================
* Class :           WC_ProductHierarchySparePartBatch 
* Author :          Vaibhav Khodankar
* Version :         1.0
* Description :     Update the Spare Part records as per the latest Product Hierarchy Records.
* Created Date :    23-Apr-2025
* Iteration :       1 
* Date Modified            Modified By             Description of the update
________________________________________________________________________________

==================================================================================*/
/*
* @description : Update the Spare Parts records as per the latest Product Hierarchy Records.
*/
public class WC_ProductHierarchySparePartBatch implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    private LIST<WC_Product_Hierarchy__c> phList = new List<WC_Product_Hierarchy__c>();
    private Map<String, WC_Product_Hierarchy__c> phMap = new Map<String, WC_Product_Hierarchy__c>();
    
    /**
* @description : execute
* @param sc
*/   
    public void execute(SchedulableContext sc) {
        WC_ProductHierarchySparePartBatch batchJob = new WC_ProductHierarchySparePartBatch();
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
        phList = [SELECT WC_Prod_Hier__c, WC_BG__c, WC_BU__c, WC_MAG__c, WC_AG__c, WC_PD__c, WC_IsModule__c, WC_Reporting_Organization__c, WC_Status__c
        FROM WC_Product_Hierarchy__c WHERE WC_Update_Spare_Parts__c = TRUE ORDER BY WC_Status__c DESC LIMIT 10];
        system.debug('phList--'+phList);
        
        if(phList.size() > 0){
            for(WC_Product_Hierarchy__c phRec: phList){
                phKeys.add(phRec.WC_AG__c);
                phMap.put(phRec.WC_AG__c, phRec);
            }
            
            query = 'SELECT ID, WC_Business_Group_Code__c, WC_Business_Unit_Code__c, WC_Main_Article_Group_Code__c, WC_Article_Group_Code__c, WC_Product_Division_Code__c, WC_Product_Hierarchy__c, WC_Reporting_Organization__c, WC_IsModule__c FROM WC_Spare_Part__c WHERE WC_Article_Group_Code__c IN :phKeys';
        }
        else{
            query = 'SELECT ID FROM WC_Spare_Part__c WHERE ID = NULL';
        }
        
        system.debug('soql query--'+query);
        return Database.getQueryLocator(query);
    }
    
    /**
* @description  execute
* @param bc
* @param scope
*/ 
    public void execute(Database.BatchableContext bc, List<WC_Spare_Part__c> scope) {
        List<WC_Spare_Part__c> updateList = new List<WC_Spare_Part__c>();
        if(scope != null && scope.size()>0){
            system.debug('scope size--'+scope.size());
            for(WC_Spare_Part__c sp: scope){
                // If Spare Part PH is inactive, clear other fields and add in the update list
                if(phMap.get(sp.WC_Article_Group_Code__c).WC_Status__c == 'Inactive'
                   && sp.WC_Business_Group_Code__c == phMap.get(sp.WC_Article_Group_Code__c).WC_BG__c
                   && sp.WC_Business_Unit_Code__c == phMap.get(sp.WC_Article_Group_Code__c).WC_BU__c
                   && sp.WC_Main_Article_Group_Code__c == phMap.get(sp.WC_Article_Group_Code__c).WC_MAG__c
                   && sp.WC_Article_Group_Code__c == phMap.get(sp.WC_Article_Group_Code__c).WC_AG__c
                   && sp.WC_Product_Division_Code__c == phMap.get(sp.WC_Article_Group_Code__c).WC_PD__c){
                       sp.WC_Business_Group_Code__c = '';
                       sp.WC_Business_Unit_Code__c = ''; 
                       sp.WC_Main_Article_Group_Code__c = '';
                       sp.WC_Product_Division_Code__c = '';
                       sp.WC_IsModule__c = FALSE;
                       sp.WC_Reporting_Organization__c = '';
                       updateList.add(sp);
                   }
                // If Spare Part PH is active then update the other PH fields and add in update list
                else if(phMap.get(sp.WC_Article_Group_Code__c).WC_Status__c == 'Active'){
                    sp.WC_Business_Group_Code__c = phMap.get(sp.WC_Article_Group_Code__c).WC_BG__c;
                    sp.WC_Business_Unit_Code__c = phMap.get(sp.WC_Article_Group_Code__c).WC_BU__c;
                    sp.WC_Main_Article_Group_Code__c = phMap.get(sp.WC_Article_Group_Code__c).WC_MAG__c;
                    sp.WC_Product_Division_Code__c = phMap.get(sp.WC_Article_Group_Code__c).WC_AG__c;
                    sp.WC_IsModule__c = phMap.get(sp.WC_Article_Group_Code__c).WC_IsModule__c;
                    sp.WC_Reporting_Organization__c = phMap.get(sp.WC_Article_Group_Code__c).WC_Reporting_Organization__c;
                    updateList.add(sp);
                }
            }
        }
        
        System.debug('updateList--'+updateList.size());
        
        if (!updateList.isEmpty()){
            try{
                // Update Spare Part records with all or none as false 
                Database.SaveResult[] saveProd2Res = Database.update(updateList, false);
                
                // handle update errors separately and create error log records for the Errors
                List<WC_Error_Log__c> errorList = new List<WC_Error_Log__c>();
                for(Database.SaveResult sr : saveProd2Res){
                    if (!sr.isSuccess()){
                        for(Database.Error err : sr.getErrors()){
                            String msgBody = err.getStatusCode()+' - Spare Part fields that affected this error: '+err.getFields();
                            if((msgBody.contains('<') || msgBody.contains('<')) &&( !msgBody.contains('CDATA'))){
                                msgBody.replace('<','&lt;');
                                msgBody.replace('>','&gt;');
                                msgBody='<![CDATA['+msgBody+']]>';
                            }
                            
                            WC_Error_Log__c errorLogRecord = new WC_Error_Log__c(WC_Application_Name__c = 'WCMS', WC_Error_Description__c = 'Error in WC_ProductHierarchySparePartBatch class '+err.getMessage(), WC_Error_Status__c = 'New', WC_Internal_ID__c = sr.getId(), WC_Message_Body__c = msgBody, WC_Operation_Type__c = 'WC_ProductHierarchySparePartBatch');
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
                WC_Error_Log__c errorLogRecord = new WC_Error_Log__c(WC_Application_Name__c = 'WCMS', WC_Error_Description__c = 'Error in WC_ProductHierarchySparePartBatch.execute: ' + e.getMessage(), WC_Error_Status__c = 'New', WC_Message_Body__c = e.getCause() + ' - Line Number : ' + e.getLineNumber() + ' - Stack Trace ' + e.getStackTraceString() , WC_Operation_Type__c = 'WC_ProductHierarchySparePartBatch');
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
                    phRec.WC_Update_Spare_Parts__c = False;
                }
                UPDATE phList;
                
                // Schedule next batch
                WC_ProductHierarchySparePartBatch nextBatch = new WC_ProductHierarchySparePartBatch();
                Database.executeBatch(nextBatch, 200);
            }
            catch(DmlException e) {
                System.debug('Error updating records: ' + e.getMessage());
                WC_Error_Log__c errorLogRecord = new WC_Error_Log__c(WC_Application_Name__c = 'WCMS', WC_Error_Description__c = 'Error in WC_ProductHierarchySparePartBatch.finish: ' + e.getMessage(), WC_Error_Status__c = 'New', WC_Message_Body__c = e.getCause() + ' - Line Number : ' + e.getLineNumber() + ' - Stack Trace ' + e.getStackTraceString() , WC_Operation_Type__c = 'WC_ProductHierarchySparePartBatch');
                INSERT errorLogRecord;
            }
        }
    }
}