/**
* @Author  : 
* @Date : 01/06/2024
* @Project: Oral Health care
* @Description  : Hadler of Bp_OrderProductRelatedList LWC       
@Test Class : BP_OrderProductRelatedList_Test
@description: To show Order Product List related to Account.
* */
public without sharing class BP_OrderProductRelatedList {

    //get list of order product related to account's order
    @AuraEnabled
    public static List<OrderItem> getOrderProductDetails(String accountId) {
        List<Order> orderList = new List<Order>();
        List<OrderItem> orderItemList = new List<OrderItem>();
        try {
            for(Order orderRec : [SELECT Id FROM Order WHERE AccountId =: accountId]) {
                orderList.add(orderRec);
            }
            //check orderList
            if(orderList.size() > 0) {
                for(OrderItem orderItemRec : [SELECT Id,BP_Entered_Dt__c,BP_Line_No__c,BP_Line_Status__c,BP_Ext_Price__c,BP_Part_Description__c,BP_Qty__c,
                                                OrderItemNumber, BP_Shipped_Dt__c,BP_Net_Ext__c,Order.AccountId, BP_Account__c 
                                              FROM OrderItem 
                                              WHERE OrderId IN: orderList ORDER BY LastModifiedDate DESC]){
                    if(orderItemRec.BP_Account__c == NULL){
                        orderItemRec.BP_Account__c = orderItemRec.Order.AccountId;

                    }
                    orderItemList.add(orderItemRec);
                }
            }
            //check orderItemList
            if(orderItemList.size() > 0) {
                update orderItemList;
                return orderItemList;
            }
            return null;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }

    }
    
}