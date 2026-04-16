/**===================================================================================
* @Class :           WC_ShipmentTrackingHandler
* @Author :          Mayank Agarwal
* @Version :         1.0
* @description :     This class will contains the logic to perform during Create/Edit/Edit Shipment Tracking Record
                     This class used as Helper class for the Shipment Tracking Object and for all the trigger event having seperate method to handle the business logic
* @Created Date :    25-Nov-2024
* @Iteration :       1
* Date Modified             Modified By             Description of the update
  03/13/2025                LTIMindtree            Added changes for FOC tracking Url population in new field
==================================================================================*/

public without sharing class WC_ShipmentTrackingHandler {
    
    /**
      * @description : Update shipment tracking information on claim__c object 
      * @param : String email, String productName
      * @return : B2C_JanrainProductDataWrapper
    */
    
    public static void afterUpdateHandler(List<WC_Shipment_Tracking__c> lstSTNew,Map<id,WC_Shipment_Tracking__c> mapSTOld){
        List<wc_Claim__c> lstClaim = new List<wc_Claim__c>();
        map<Id,wc_Claim__c> mapClaims = new map<Id,wc_Claim__c>();
        for(WC_Shipment_Tracking__c objST : lstSTNew){
            if(objST.WC_Tracking_Date_Info__c != null && mapSTOld.get(objST.Id).WC_Tracking_Date_Info__c == null && objST.wc_Claims__c != null && !String.isBlank(objST.WC_Field_API_Name__c)){
                wc_Claim__c objClaim = new wc_Claim__c();
                objClaim.Id = objST.wc_Claims__c;
                if(objST.WC_Field_API_Name__c == 'WC_FOC_Actual_Delivery_Date__c' ){
                    objClaim.WC_FOC_Actual_Delivery_Date__c = Date.ValueOf(objST.WC_Tracking_Date_Info__c); 
                }
                else if(objST.WC_Field_API_Name__c == 'WC_Shipment_Actual_Delivery_Date__c'){
                    objClaim.WC_Shipment_Actual_Delivery_Date__c = Date.ValueOf(objST.WC_Tracking_Date_Info__c);
                    if(mapClaims.size()>0 && mapClaims.containsKey(objST.wc_Claims__c) && mapClaims.get(objST.wc_Claims__c) != null &&
                       mapClaims.get(objST.wc_Claims__c).WC_Ship_Received_Dt_DO__c != null){
                           objClaim.WC_Ship_Received_Dt_DO__c = mapClaims.get(objST.wc_Claims__c).WC_Ship_Received_Dt_DO__c;
                       }
                }
                else if(objST.WC_Field_API_Name__c == 'WC_Ship_Received_Dt_DO__c'){
                    objClaim.WC_Ship_Received_Dt_DO__c = Date.ValueOf(objST.WC_Tracking_Date_Info__c);
                    if(mapClaims.size()>0 && mapClaims.containsKey(objST.wc_Claims__c) && mapClaims.get(objST.wc_Claims__c) != null
                       && mapClaims.get(objST.wc_Claims__c).WC_Shipment_Actual_Delivery_Date__c != null){
                           objClaim.WC_Shipment_Actual_Delivery_Date__c = mapClaims.get(objST.wc_Claims__c).WC_Shipment_Actual_Delivery_Date__c;
                       }
                }
                lstClaim.add(objClaim);
                mapClaims.put(objST.wc_Claims__c,objClaim);
            }
        }
        if(lstClaim.size() > 0){
            //create a map that will hold the values of the list 
            map<Id,wc_Claim__c> mapClaim = new map<Id,wc_Claim__c>();
            //put all the values from the list to map. 
            mapClaim.putall(lstClaim);
            if(mapClaim.size()>0){
                try{
                    update mapClaim.values();
                }catch(Exception ex){
                    WC_ErrorLoggerClass.createErrorLog('WCMS','','WC_ShipmentTrackingTrg',ex,'',null,'WC_ShipmentTrackingTrg');
                }
            }
        }
    }
}