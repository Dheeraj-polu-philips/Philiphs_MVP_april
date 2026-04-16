/*************************************************************************************************************
Created Date: Aug 2024
Created By: Sayali Jogee
Details: US :3315242:OHC | Auto Currency update when Account's Address is updated_Part2
Description:This class will Update the currency of order and Order Items once the account's currency is getting changed.
**************************************************************************************************************/
public without sharing class BP_UpdateRelatedOrderAndItems {
    
    @InvocableMethod(label='Update Orders and BP Order Items')    
    public static void updateOrderAndItems(List<Id> accIds) {
        try {
            Map<Id, String> orderCurrencyMap = getOrderCurrencyMap(accIds);
            List<Order> ordersToUpdate = updateOrderCurrencies(orderCurrencyMap);
            List<BP_Order_Item__c> bpOrderItemsToUpdate = updateBPOrderItemCurrencies(orderCurrencyMap);
            List<OrderItem> tempOrderItems = getOrderItems(ordersToUpdate);
            List<OrderItem> newOrderItems = recreateOrderItems(tempOrderItems, orderCurrencyMap);
            
            delete tempOrderItems;
            upsertData(ordersToUpdate, bpOrderItemsToUpdate, newOrderItems);
        } catch(Exception e) {
            logError(e);
        }
    }
    
    private static Map<Id, String> getOrderCurrencyMap(List<Id> accIds) {
        Map<Id, String> orderCurrencyMap = new Map<Id, String>();
        for (Order ord : [SELECT Id, CurrencyIsoCode, Account.CurrencyIsoCode FROM Order WHERE AccountId IN :accIds]) {
            orderCurrencyMap.put(ord.Id, ord.Account.CurrencyIsoCode);
        }
        return orderCurrencyMap;
    }
    
    private static List<Order> updateOrderCurrencies(Map<Id, String> orderCurrencyMap) {
        List<Order> ordersToUpdate = new List<Order>();
        for (Id orderId : orderCurrencyMap.keySet()) {
            Order ord = new Order(Id = orderId, CurrencyIsoCode = orderCurrencyMap.get(orderId));
            ordersToUpdate.add(ord);
        }
        return ordersToUpdate;
    }
    
    private static List<BP_Order_Item__c> updateBPOrderItemCurrencies(Map<Id, String> orderCurrencyMap) {
        List<BP_Order_Item__c> bpOrderItemsToUpdate = new List<BP_Order_Item__c>();
        for (BP_Order_Item__c bpItem : [SELECT Id, CurrencyIsoCode, BP_Order__c FROM BP_Order_Item__c WHERE BP_Order__c IN :orderCurrencyMap.keySet()]) {
            if (orderCurrencyMap.containsKey(bpItem.BP_Order__c)) {
                bpItem.CurrencyIsoCode = orderCurrencyMap.get(bpItem.BP_Order__c);
                bpOrderItemsToUpdate.add(bpItem);
            }
        }
        return bpOrderItemsToUpdate;
    }

    private static List<OrderItem> getOrderItems(List<Order> ordersToUpdate) {
        return [SELECT Id, CreatedDate, CurrencyIsoCode, Product2Id, OrderId, PricebookEntryId, 
                OriginalOrderItemId, Quantity, UnitPrice, ListPrice, Description 
                FROM OrderItem WHERE OrderId IN :ordersToUpdate];
    }

    private static List<OrderItem> recreateOrderItems(List<OrderItem> tempOrderItems, Map<Id, String> orderCurrencyMap) {
        Set<Id> productIds = new Set<Id>();
        for (OrderItem item : tempOrderItems) {
            productIds.add(item.Product2Id);
        }

        Map<Id, PricebookEntry> pricebookEntryMap = new Map<Id, PricebookEntry>();
        if (!productIds.isEmpty()) {
            for (PricebookEntry pbe : [SELECT Id, Product2Id, UnitPrice FROM PricebookEntry 
                                        WHERE Product2Id IN :productIds 
                                        AND CurrencyIsoCode IN :orderCurrencyMap.values()]) {
                pricebookEntryMap.put(pbe.Product2Id, pbe);
            }
        }

        List<OrderItem> newOrderItems = new List<OrderItem>();
        for (OrderItem oldItem : tempOrderItems) {
            if (pricebookEntryMap.containsKey(oldItem.Product2Id)) {
                OrderItem newItem = oldItem.clone(false, false, false, false);
                newItem.PricebookEntryId = pricebookEntryMap.get(oldItem.Product2Id).Id;
                newItem.UnitPrice = pricebookEntryMap.get(oldItem.Product2Id).UnitPrice;
                newOrderItems.add(newItem);
            }
        }
        return newOrderItems;
    }
    
    private static void upsertData(List<Order> ordersToUpdate, List<BP_Order_Item__c> bpOrderItemsToUpdate, List<OrderItem> newOrderItems) {
        Database.update(ordersToUpdate, false);
        Database.update(bpOrderItemsToUpdate, false);
        Database.insert(newOrderItems, false);
    }

    private static void logError(Exception e) {
        System.debug('Exception: ' + e.getMessage());
        BP_OrderitemTriggerHelper.captureErrorLog(
            'BP_UpdateRelatedOrderAndItems',
            'Line: ' + e.getLineNumber() + ' Error: ' + e.getMessage(),
            'Order/OrderItem/BP_Order_Item__c currency update'
        );
    }
}