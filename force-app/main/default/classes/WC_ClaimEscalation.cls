/**===================================================================================
* Class         :   WC_ClaimEscalation 
* Author        :   LTIMindtree
* Version       :   1.0
* Description   :   Batch class to Monitor claims in 'Valorised' or 'Escalated' status.
* Created Date  :   16-November-2024
* Date Modified             Modified By             Description of the update
==================================================================================*/

global class WC_ClaimEscalation implements Database.Batchable<sObject>, Schedulable {
    
    global void execute(SchedulableContext sc) {
        WC_ClaimEscalation batchJob = new WC_ClaimEscalation();
        Database.executeBatch(batchJob);
    }
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'SELECT Id,wc_Status__c,WC_OrderCreateDate_CO__c,wc_With_Return__c,WC_Shipment_Actual_Delivery_Date__c,WC_RIW_Requested_Delivery_Date__c,'+
            'WC_ShipLabel_Date__c,WC_Shipment_Label_Tracking__c,WC_General_Description__c,SO_Request_sent_to_SAP__c,WC_Credit_Order_Status__c,WC_Eligible_for_RIW__c,'+
            'WC_RIW_Order_Status__c,WC_FOC_Actual_Delivery_Date__c,WC_FOC_Requested_Delivery_Date__c,WC_Ship_Received_Dt_DO__c '+
            'FROM wc_Claim__c ' +
            'WHERE wc_Status__c IN (\'Valorised\',\'Escalated\') and WC_Claim_Country__c in (\'US\',\'CA\')';
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext bc, List<wc_Claim__c> scope) {
        Map<Id, String> claimToUpdate = new Map<Id, String>();
        String dateFormat = 'yyyy-MM-dd';
        DateTime dt = Date.Today();
        String dateString = dt.format(dateFormat);   
        for (wc_Claim__c c : scope) {
            String framedDesc = '';
            if (c.SO_Request_sent_to_SAP__c != null && c.SO_Request_sent_to_SAP__c.contains('Credit') &&
                c.WC_Credit_Order_Status__c != '30' && c.WC_OrderCreateDate_CO__c != null &&
                (Date.today() > c.WC_OrderCreateDate_CO__c.addDays(WC_ConstantHelper.rule1))) {
                    framedDesc = framedDesc + '\n' + dateString + ' Credit note not generated' ;
                    claimToUpdate.put(c.Id, framedDesc);
                }
            if (c.SO_Request_sent_to_SAP__c != null && c.SO_Request_sent_to_SAP__c.contains('FOC') &&
                c.WC_FOC_Actual_Delivery_Date__c == null && c.WC_FOC_Requested_Delivery_Date__c !=null &&
                Date.today() > c.WC_FOC_Requested_Delivery_Date__c.addDays(WC_ConstantHelper.rule2)) {
                    framedDesc = framedDesc + '\n' + dateString +' Outbound order product not delivered';
                    claimToUpdate.put(c.Id, framedDesc);
                }
            if (c.WC_Ship_Received_Dt_DO__c==null && (!String.isEmpty(c.WC_Shipment_Label_Tracking__c)) && c.WC_ShipLabel_Date__c != null 
                && Date.today() > c.WC_ShipLabel_Date__c.addDays(WC_ConstantHelper.rule3) && c.wc_With_Return__c) {
                    System.debug('#inside ship');
                    framedDesc = framedDesc + '\n' + dateString +' Product not received from DP';
                    claimToUpdate.put(c.Id, framedDesc);
                }
            if (c.SO_Request_sent_to_SAP__c != null && c.SO_Request_sent_to_SAP__c.contains('RIW') &&
                String.isEmpty(String.valueOf(c.WC_Shipment_Actual_Delivery_Date__c)) && c.WC_RIW_Requested_Delivery_Date__c != null &&
                Date.today() > c.WC_RIW_Requested_Delivery_Date__c.addDays(WC_ConstantHelper.rule4) && c.wc_With_Return__c) {
                    framedDesc = framedDesc + '\n' + dateString +' Inbound defective not delivered to Philips';
                    claimToUpdate.put(c.Id, framedDesc);
                }
            if (c.SO_Request_sent_to_SAP__c != null &&  c.SO_Request_sent_to_SAP__c.contains('FOC') && 
                c.WC_FOC_Actual_Delivery_Date__c != null &&  !String.isEmpty(c.WC_Shipment_Label_Tracking__c) && 
                c.WC_Ship_Received_Dt_DO__c==null && c.wc_With_Return__c &&
                Date.today() > c.WC_FOC_Actual_Delivery_Date__c.addDays(WC_ConstantHelper.rule5)) {
                    framedDesc = framedDesc + '\n' + dateString +' Product not received at Logistician location';
                    claimToUpdate.put(c.Id, framedDesc);
                }
            if (c.SO_Request_sent_to_SAP__c != null && c.SO_Request_sent_to_SAP__c.contains('RIW') && 
                c.WC_RIW_Order_Status__c != '30' && c.WC_RIW_Order_Status__c != '40' && c.WC_Shipment_Actual_Delivery_Date__c != null &&
                Date.today() > c.WC_Shipment_Actual_Delivery_Date__c.addDays(WC_ConstantHelper.rule6)) {
                    framedDesc = framedDesc + '\n' + dateString +' Good receipt not done in SAP';
                    claimToUpdate.put(c.Id, framedDesc);
                }
        }
        List<wc_Claim__c> claimsToUpdate = new List<wc_Claim__c>();
        for (Id claimId : claimToUpdate.keySet()) {
            wc_Claim__c claim = new wc_Claim__c(
                Id = claimId,
                wc_Status__c='Escalated',
                WC_General_Description__c = claimToUpdate.get(claimId)
            );
            claimsToUpdate.add(claim);
        }
        if (!claimsToUpdate.isEmpty()) {
            try {
                update claimsToUpdate;
            } catch (DmlException e) {
                WC_ErrorLoggerClass.createErrorLog('WCMS','','WC_ClaimEscalation',e,'',null,'EC1');
            }
        }
    }
    
    global void finish(Database.BatchableContext bc) {
        System.debug('Updated Records');  
    }
}