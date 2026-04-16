/*===================================================================================
* Class :           WC_ProductGroupCountryHandler
* Author :          Navdeep Pundeer
* Version :         1.0
* Description :     This class will contains the logic of Automation to create new Product Service Policies based on new Product Group Country
* Created Date :    28-Nov-2024
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/

 /*
 * @description : Collect the IDs of associated WC_Product_Group__c
 */

public without sharing class WC_ProductGroupCountryHandler {
    public static void afterInsertHandler(List<WC_Product_Group_Country__c> lstPGCNew){
        try{
           Set<Id> setPGIds = new Set<Id>();
        List<WC_Product_Service_Policy__c> lstPSP = new List<WC_Product_Service_Policy__c>();
        Map<Id,List<WC_Product_Group_Country__c>> mapPGToPGC = new Map<Id,List<WC_Product_Group_Country__c>>();
        for(WC_Product_Group_Country__c objPGC : lstPGCNew){
            if(objPGC.WC_Product_Group__c != null){
                setPGIds.add(objPGC.WC_Product_Group__c);
                if(mapPGToPGC.containsKey(objPGC.WC_Product_Group__c)){
                    mapPGToPGC.get(objPGC.WC_Product_Group__c).add(objPGC);
                }
                else{
                    List<WC_Product_Group_Country__c> lstPGCs = new List<WC_Product_Group_Country__c>();
                    lstPGCs.add(objPGC);
                    mapPGToPGC.put(objPGC.WC_Product_Group__c,lstPGCs);
                }
            }
        }
        
        // Now, create WC_Product_Service_Policy__c records
        for(Master_Product__c objMP : [Select Id, WC_Claimable__c, WC_Product_Group__c from Master_Product__c where WC_Product_Group__c IN :setPGIds]){
            if(mapPGToPGC.containsKey(objMP.WC_Product_Group__c) && mapPGToPGC.get(objMP.WC_Product_Group__c) != null){
                for(WC_Product_Group_Country__c objPGCs : mapPGToPGC.get(objMP.WC_Product_Group__c)){
                    WC_Product_Service_Policy__c objPSP = new WC_Product_Service_Policy__c();
                    objPSP.WC_Master_Product__c = objMP.Id;
                    objPSP.WC_Service_Policy__c = objPGCs.WC_Service_Policy__c;
                    objPSP.WC_Country__c = objPGCs.WC_Country__c;
                    objPSP.Authorization_Process_Applicable__c = objPGCs.WC_Authorization_Process_Applicable__c; 
                    objPSP.WC_Warranty_Period__c = objPGCs.WC_Warranty_Period_Months__c; 
                    objPSP.CurrencyIsoCode = objPGCs.CurrencyIsoCode;
                    objPSP.WC_Claimable__c = objMP.WC_Claimable__c;
                    lstPSP.add(objPSP);
                }
            }
        }
        // Insert WC_Product_Service_Policy__c records if there are any
        if(lstPSP.size() > 0){
            insert lstPSP;  
       		 } 
          
        } catch(Exception ex){
        WC_ErrorLoggerClass.createErrorLog('WCMS','','WC_ProductGroupCountryTrg',ex,'',null,'WC_ProductGroupCountryTrg');
    		} 
        
    }
}