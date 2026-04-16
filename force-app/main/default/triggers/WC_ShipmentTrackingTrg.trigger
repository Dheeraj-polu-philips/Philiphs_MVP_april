/*===================================================================================
* Trigger :         WC_ShipmentTrackingTrg
* Author :          Mayank Agarwal
* Version :         1.0
* Description :     This trigger is related to WC_Shipment_Tracking__c.obj
* Created Date :    25-Nov-2024
* Iteration :       1
* Date Modified             Modified By             Description of the update
03/13/2025                LTIMindtree            Added changes for FOC tracking Url population in new field
==================================================================================*/

trigger WC_ShipmentTrackingTrg on WC_Shipment_Tracking__c (After Update,After Insert) {
    try{
        if(!BP_OHC_ByPassSetting__c.getInstance().WC_Shipment_Tracking_Trigger_By_Pass__c){
            if(Trigger.isAfter && Trigger.isUpdate){     
                WC_ShipmentTrackingHandler.afterUpdateHandler(Trigger.new,Trigger.oldMap);            
            }        }
    }catch(Exception ex){
        WC_ErrorLoggerClass.createErrorLog('WCMS','','WC_ShipmentTrackingTrg',ex,'',null,'WC_ShipmentTrackingTrg');
    }
}