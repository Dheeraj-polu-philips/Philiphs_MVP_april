/*===================================================================================
* Class :           WC_ProductHierarchyCompareController 
* Author :          TCS
* Version :         1.0
* Description :     Compare Product Hierarchy
* Created Date :    25-May-2024
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
public without sharing class WC_ProductHierarchyCompareController {
    
    private static final String PH_STATUS_ACTIVE = 'Active';
    private static final String PH_STATUS_DRAFT = 'Draft';
    
    /*
    * Description: Return the list of Product Hierarchy Comparison
    * Parameter: None
    * Return: List<ProdHierarchyCmpWrapper>
    * US: #3304187 - Design & Build Product Tree Management
    */
    @AuraEnabled
    public static List<ProdHierarchyCmpWrapper> getPHCompareList(){
        List<ProdHierarchyCmpWrapper> response = new List<ProdHierarchyCmpWrapper>();
        List<WC_Product_Hierarchy__c> phRecords = new List<WC_Product_Hierarchy__c>();
        Map<String, WC_Product_Hierarchy__c> mapDraftPH = new Map<String, WC_Product_Hierarchy__c>();
        Map<String, WC_Product_Hierarchy__c> mapProcessedPH = new Map<String, WC_Product_Hierarchy__c>();
        
        try{
            phRecords = [SELECT ID, WC_PD__c, WC_BG__c, WC_BU__c, WC_MAG__c, WC_AG__c, WC_PD_Description__c,
                         WC_BG_Description__c, WC_BU_Description__c, WC_MAG_Description__c, WC_AG_Description__c,
                         WC_Prod_Hier__c, WC_Status__c From WC_Product_Hierarchy__c
                         WHERE WC_Status__c = :PH_STATUS_DRAFT OR WC_Status__c = :PH_STATUS_ACTIVE];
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
                    AuraHandledException auraEx = new AuraHandledException(errorMessage);
                    auraEx.setMessage(errorMessage);
                    throw auraEx;
                }
                if(mapProcessedPH == null || mapProcessedPH.size() == 0){
                    string errorMessage = 'No Processed Product Hierarchy Found';
                    AuraHandledException auraEx = new AuraHandledException(errorMessage);
                    auraEx.setMessage(errorMessage);
                    throw auraEx;
                } 
                
                if(mapDraftPH != null && mapDraftPH.size() > 0 && mapProcessedPH != null && mapProcessedPH.size() > 0){
                    for(string draftKey: mapDraftPH.keySet()){
                        if(mapProcessedPH.containsKey(draftKey)){
                            WC_Product_Hierarchy__c draftPH = mapDraftPH.get(draftKey);
                            WC_Product_Hierarchy__c processedPH = mapProcessedPH.get(draftKey);
                            if(draftPH.WC_BG_Description__c != processedPH.WC_BG_Description__c || 
                               draftPH.WC_BU_Description__c != processedPH.WC_BU_Description__c ||
                               draftPH.WC_MAG_Description__c != processedPH.WC_MAG_Description__c ||
                               draftPH.WC_AG_Description__c != processedPH.WC_AG_Description__c){
                                   response.add(getProdHierarchyCmpWrapper(mapProcessedPH.get(draftKey), mapDraftPH.get(draftKey), 'Updated'));
                               }
                        }
                        else{
                            response.add(getProdHierarchyCmpWrapper(null, mapDraftPH.get(draftKey), 'New'));
                        }
                    }
                    for(string processKey: mapProcessedPH.keySet()){
                        if(!mapDraftPH.containsKey(processKey)){
                            response.add(getProdHierarchyCmpWrapper(mapProcessedPH.get(processKey), null, 'Deleted'));
                        }
                    }
                }
            }
            else{
                if(mapDraftPH == null || mapDraftPH.size() == 0){
                    string errorMessage = 'No Draft/Active Product Hierarchy Found';
                    AuraHandledException auraEx = new AuraHandledException(errorMessage);
                    auraEx.setMessage(errorMessage);
                    throw auraEx;
                }
            }
        }catch(Exception ex){
            System.debug('Error in WC_ProductHierarchyCompareController.getPHCompareList'+ ex);
            B2C_ErrorLoggerClass.ErrorLog log = new B2C_ErrorLoggerClass.ErrorLog();
            log.errorDescription =  'Error in WC_ProductHierarchyCompareController.getPHCompareList' + ex.getMessage() ;
            log.messageBody  = ex.getCause()+' - Line Number : '+ex.getLineNumber()+' - Stack Trace '+ex.getStackTraceString();
            B2C_ErrorLoggerClass.addErrorLog(Log);
            throw new AuraHandledException(ex.getMessage());
        }
        return response;
    }
    
    /*
    * Description: Return the list of WC_Product_Hierarchy_Rule__c
    * Parameter: None
    * Return: List<WC_Product_Hierarchy_Rule__c>
    * US: #3304187 - Design & Build Product Tree Management
    */
    private static ProdHierarchyCmpWrapper getProdHierarchyCmpWrapper(WC_Product_Hierarchy__c oldPH, WC_Product_Hierarchy__c newPH, String type){
        ProdHierarchyCmpWrapper response = new ProdHierarchyCmpWrapper();
        try{
            response.NewPD = type == 'Deleted' ? '' : newPH.WC_PD__c;
            response.NewBG = type == 'Deleted' ? '' : newPH.WC_BG__c;
            response.NewBU = type == 'Deleted' ? '' : newPH.WC_BU__c;
            response.NewMAG = type == 'Deleted' ? '' : newPH.WC_MAG__c;
            response.NewAG = type == 'Deleted' ? '' : newPH.WC_AG__c;
            response.NewBGDesc = type == 'Deleted' ? '' : newPH.WC_BG_Description__c;
            response.NewBUDesc = type == 'Deleted' ? '' : newPH.WC_BU_Description__c;
            response.NewMAGDesc = type == 'Deleted' ? '' : newPH.WC_MAG_Description__c;
            response.NewAGDesc = type == 'Deleted' ? '' : newPH.WC_AG_Description__c;
            response.CurPD = type == 'New' ? '' : oldPH.WC_PD__c;
            response.CurBG = type == 'New' ? '' : oldPH.WC_BG__c;
            response.CurBU = type == 'New' ? '' : oldPH.WC_BU__c;
            response.CurMAG = type == 'New' ? '' : oldPH.WC_MAG__c;
            response.CurAG = type == 'New' ? '' : oldPH.WC_AG__c;
            response.CurBGDesc = type == 'New' ? '' : oldPH.WC_BG_Description__c;
            response.CurBUDesc = type == 'New' ? '' : oldPH.WC_BU_Description__c;
            response.CurMAGDesc = type == 'New' ? '' : oldPH.WC_MAG_Description__c;
            response.CurAGDesc = type == 'New' ? '' : oldPH.WC_AG_Description__c;
            response.Type = type;
        }
        catch(Exception ex){
            System.debug('Error in WC_ProductHierarchyCompareController.getProdHierarchyCmpWrapper'+ ex);
            B2C_ErrorLoggerClass.ErrorLog log = new B2C_ErrorLoggerClass.ErrorLog();
            log.errorDescription =  'Error in WC_ProductHierarchyCompareController.getProdHierarchyCmpWrapper' + ex.getMessage() ;
            log.messageBody  = ex.getCause()+' - Line Number : '+ex.getLineNumber()+' - Stack Trace '+ex.getStackTraceString();
            B2C_ErrorLoggerClass.addErrorLog(Log);
            throw new AuraHandledException(ex.getMessage());
        }
        return response;
    }

    public class ProdHierarchyCmpWrapper {
        @AuraEnabled
        public String CurPD {get;set;}
        
        @AuraEnabled
        public String CurBG {get;set;}
        
        @AuraEnabled
        public String CurBU {get;set;}
        
        @AuraEnabled
        public String CurMAG {get;set;}
        
        @AuraEnabled
        public String CurAG {get;set;}
        
        @AuraEnabled
        public String CurBGDesc {get;set;}
        
        @AuraEnabled
        public String CurBUDesc {get;set;}
        
        @AuraEnabled
        public String CurMAGDesc {get;set;}
        
        @AuraEnabled
        public String CurAGDesc {get;set;}
        
        @AuraEnabled
        public String NewPD {get;set;}
        
        @AuraEnabled
        public String NewBG {get;set;}
        
        @AuraEnabled
        public String NewBU {get;set;}
        
        @AuraEnabled
        public String NewMAG {get;set;}
        
        @AuraEnabled
        public String NewAG {get;set;}
        
        @AuraEnabled
        public String NewBGDesc {get;set;}
        
        @AuraEnabled
        public String NewBUDesc {get;set;}
        
        @AuraEnabled
        public String NewMAGDesc {get;set;}
        
        @AuraEnabled
        public String NewAGDesc {get;set;}
        
        @AuraEnabled
        public String Type {get;set;}
    }
}