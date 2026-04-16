trigger RefundTrackingTrigger on Refund_Tracking__c (before insert, after insert, before update, after update) {
    
    if(trigger.isAfter) {
        if(trigger.isInsert) {
            RefundTrackingHandler.sendEmail(trigger.new);
        }
    }
    if(trigger.isBefore) {
        if(trigger.isUpdate) {
            RefundTrackingHandler.sendRefundClosedConfirmation(trigger.new);
        }
    }
}