/**
@Triggername :   UpdateBA
@Description :   This trigger invokes Classes related to Billing Account Contact Information Update
@Author:         Prasad Suravkar

**/
trigger UpdateBA on Zuora__CustomerAccount__c (after update) {
for(Zuora__CustomerAccount__c c : Trigger.new ){
if (c.LastModifiedById != System.label.Zuora_Portal_User_Id ){
Zuora_UpdateBillToAddress.updateBillTo(c.Zuora__BillToAddress1__c,c.Zuora__BillToId__c,c.Zuora__BillToAddress2__c,c.Zuora__BillToCity__c,c.Zuora__BillToState__c,c.Zuora__BillToPostalCode__c,c.Zuora__BillToCountry__c,c.Zuora__BillToWorkPhone__c,c.Zuora__BillToFax__c);
Zuora_UpdateSoldToAddress.UpdateSoldTo(c.Zuora__SoldToAddress1__c,c.Zuora__SoldToId__c,c.Zuora__SoldToAddress2__c,c.Zuora__SoldToCity__c,c.Zuora__SoldToState__c,c.Zuora__SoldToPostalCode__c,c.Zuora__SoldToCountry__c,c.Zuora__SoldToWorkPhone__c,c.Zuora__SoldToFax__c);
}
}
}