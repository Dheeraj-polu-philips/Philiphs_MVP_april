/**
* @Author  : Vinoth Panneer Selvam
* @Date : 15/09/2022
* @Project: Oral Health care
* @Description  : Helper class for BP_OrderTrigger to update countryisocode depends on the ohc market
@Test Class : BP_OrderTriggerHandler_Test

* */
public class BP_OrderTriggerHandler {
    
    //update countryisocode depends on the ohc market
    public static void onBeforeInsert(List<Order> newOrderList) {
        for (Order orderRec : newOrderList) {
            if (orderRec.BP_Market__c != NULL && orderRec.BP_Is_OHC_Order__c) {
                BP_OHC_Market__c ohcMarket = BP_OHC_Market__c.getInstance(orderRec.BP_Market__c);
                if (ohcMarket != NULL) {
                    orderRec.CurrencyIsoCode = getCurrencyCode(orderRec, ohcMarket);
                }
            }
        }
    }
    
    /**
* @Author  : Jagadeesh Kumar
* @Date : 01/10/2024
* @Description  : Method to Added the getCurrencyCode() function and implemented a switch statement to reduce cognitive complexity.
* */
    private static String getCurrencyCode(Order orderRec, BP_OHC_Market__c ohcMarket) {
        switch on orderRec.BP_Account_Country__c {
            when 'CH' {
                return 'CHF';
            }
            when 'CA' {
                return 'CAD';
            }
            when 'AT', 'DE', 'NL' {
                return 'EUR';
            }
            when 'GB' {
                return 'GBP';
            }
            when else {
                return ohcMarket.BP_CurrencyIsoCode__c;
            }
        }
    }
    /**
* @Author  : Nageswara Kurakula
* @Date : 10/08/2023
* @Description  : Method to update Webshop field value on Account based on number of eCommerce type orders it has
*                 It will set to TRUE if there is at least one eCommerce type order, otherwise set to FALSE
* */
    public static void updateWebHelpCheckboxOnAccount(Boolean isInsert, List<Order> newOrders, Map<Id,Order> oldOrderMap) {
        String eCommerceType = 'Ecommerce order';
        Set<Id> accIds = new Set<Id>();
        for(Order newOrder : newOrders){
            if(isInsert) {
                if(newOrder.Type == eCommerceType) {
                    accIds.add(newOrder.AccountId);
                }
            } else { //Update
                Order oldRecord = oldOrderMap.get(newOrder.Id);
                if(newOrder.Type != oldRecord.Type) {
                    if(newOrder.Type == eCommerceType || oldRecord.Type == eCommerceType) {
                        accIds.add(newOrder.AccountId);
                    }
                }
            }
        }
        List<Account> accUpdateList = new List<Account>();
        if(!accIds.isEmpty()) {
            for(Account acc : [SELECT Id, BP_WebShop__c,BP_Market__c, (SELECT Id FROM Orders WHERE Type=:eCommerceType) FROM Account WHERE BP_Market__c='DACH' and Id IN :accIds]) {
                if(acc.Orders.size()>0) {
                    if(!acc.BP_WebShop__c) {
                        acc.BP_WebShop__c = TRUE;
                        accUpdateList.add(acc);
                    }
                } else {
                    if(acc.BP_WebShop__c) {
                        acc.BP_WebShop__c = FALSE;
                        accUpdateList.add(acc);
                    }
                }
            }
        }
        if(!accUpdateList.isEmpty()) {
            update accUpdateList;
        }
    }
}