/*****************************************************************************
* @Author  : Megha Chugule
* @Date : 29 Mar 2024
* @Project: Oral Health care
* @Description  : Retrieves all Order Line Items with an aggregate of the Quantity field, sorted in descending order.
* @Test Class : BP_GetProductInfo_Test
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0		    Megha Chugule			29 Mar 2024		 Initial
1.1         Hrishikesh Upadhye      12-Sep-2025      Changes related to US3728405 to get Zoom products related Orders 
*****************************************************************************************************************************/
public with sharing class BP_GetProductInfo {
    
    public class GetProductInput {
        @InvocableVariable (label='accountId')
        public String accountId;
        
        @InvocableVariable (label='Filter Type')
        public String filterType;
    }
    
 
    @InvocableMethod(label='Get Order Line Items with Aggregated Quantity' description='Retrieves all Order Line Items with an aggregate of the Quantity field, sorted in descending order.')
    //public static list<List<Opportunity>> getOrderLineItems(List<Id> accountIds) {
    public static list<List<Opportunity>> getOrderLineItems(List<GetProductInput> productInputs) {
    
        GetProductInput productInfo = new GetProductInput();
        String accountId;
        if(productInputs.size()>0){
            productInfo = productInputs[0];
        }
        
        List<Opportunity> results = new List<Opportunity>();
        List<AggregateResult> aggResults = new List<AggregateResult>();
        string excludeProd = Label.BP_Prod_Exclution;     //Added for US3114874
        set < String > excludeProdSet = new set<string>();
        excludeProdSet.addAll(excludeProd.split( ';' ));
        
        if(productInfo.filterType != 'Zoom'){
            // Query OrderLineItem object to retrieve Order Line Items related to the Account Ids
         	aggResults = [SELECT Product2.name, product2.BP_Part_Description__c, 
                                            SUM(BP_Qty__c)totalQuantity 
                                             FROM OrderItem 
                                             WHERE Order.AccountId =:productInfo.accountId  
                                             AND BP_Product_Class_Description__c NOT IN :excludeProdSet
                                             GROUP BY Product2.name, product2.BP_Part_Description__c
                                             ORDER BY SUM(BP_Qty__c) DESC, Product2.name ASC limit 3];
        }else{
            // Query OrderLineItem object to retrieve Order Line Items related to the Account Ids for Zoom products
            aggResults = [SELECT Product2.name, product2.BP_Part_Description__c,
                                            Product2.BP_ProdHierarchyDescription__c, 
                                            SUM(BP_Qty__c)totalQuantity 
                                             FROM OrderItem 
                                             WHERE Order.AccountId  =:productInfo.accountId 
                                             AND Product2.BP_ProdHierarchyDescription__c like '%Zoom%'
                                             GROUP BY Product2.name, product2.BP_Part_Description__c,Product2.BP_ProdHierarchyDescription__c
                                             ORDER BY SUM(BP_Qty__c) DESC, Product2.name ASC limit 3];
        }
                 
       for (AggregateResult aggResult : aggResults) {
            system.debug(aggResult );
            Opportunity result = new Opportunity();
            result.name = (string) aggResult.get('Name');
            result.BP_Quantity__c = (Decimal) aggResult.get('totalQuantity');
            result.Description = (string) aggResult.get('BP_Part_Description__c');
            results.add(result);
        }
        
        list<List<Opportunity>> newList = New list<List<Opportunity>>();
        newlist.add(results);
        return newList;
    }  
    
    
}