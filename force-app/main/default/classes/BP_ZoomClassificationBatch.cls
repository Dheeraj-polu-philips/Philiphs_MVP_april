/*
  @Author  : Hrishikesh Upadhye
* @Date : 24/10/2023
* @Project: Oral Health care
* @Description  : This batch class used to do zoom Classification for particular market account. 
@Test Class : BP_ZoomClassificationBatchTest
VERSION     AUTHOR                  DATE             DETAIL 
1.5			Hrishikesh Upadhye		29-Sep-2025		 Changes related to US3656293 add Part No. as well for identifier
 * */
global with sharing class BP_ZoomClassificationBatch implements Database.Batchable<sObject> , Database.Stateful{
    public string market;
    public boolean anyError;
    public integer accCounts;
    public string type;
    public String exType = 'EX'; 

    public BP_ZoomClassificationBatch(string flagM){
        market = flagM;
        accCounts = 0;
        type = 'Zoom';
    }
    
	global Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'SELECT Id FROM Account WHERE bp_is_OHC_Account__c = true and BP_Market__c = :market';
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext bc, List<Account> accList) {
        // Increment the count of processed accounts by the size of the current account list
        accCounts += accList.size();
        
        // Log the total number of processed accounts to the debug log
        system.debug('ProcessedAccounts:: ' + accCounts);
        
        // Retrieve a set of account IDs from the provided account list
        Set<Id> accIdSet = getAccountIds(accList);
        
        // Get the order items associated with the retrieved account IDs
        List<OrderItem> orderItems = getOrderItems(accIdSet);
        
        // Create a mapping of account IDs to their corresponding order items
        Map<Id, List<OrderItem>> accIdOrderItemsMap = createOrderItemsMap(orderItems);
        
        //Calculation starts here
        Set<Id> setExAccId = new Set<Id>();
        Map<Id,Integer> accIdPatientQuantity = new Map<Id,Integer>();
        List<Account> updateAccList = new List<Account>();
        for( Id accId : accIdOrderItemsMap.keySet()){
            Boolean isEx = true; 
            Integer patientQuantity = 0;
            date myDate = date.today();
			for(OrderItem oitem : accIdOrderItemsMap.get(accId)){
                date checkDate = myDate.addMonths(-18);
                if(oitem.BP_FY_Shipping_Dt__c >= checkDate ){
                   isEx = false;
                   //do calculation
                    if(oitem.Product2.BP_ProductHierarchy__c == System.Label.BP_ZoomInOfficeProductLabel){
                        patientQuantity += (Integer) oitem.BP_Qty__c * 2;
                    }else if(oitem.Product2.BP_ProductHierarchy__c == System.Label.BP_ZoomTakeHomeProductLabel){
                        patientQuantity += (Integer) oitem.BP_Qty__c;
                    }
                }
            }
            
            if(isEx){
                updateAccList.add( new Account(id=accId,BP_ZoomClassification__c=exType) );
                setExAccId.add(accId);
            }else{
                accIdPatientQuantity.put(accId,patientQuantity);
            }
            
        }  
        
        
        if(accIdPatientQuantity.keySet().size() > 0){
            List<BP_Segmentation__c> filterList= [SELECT id,BP_Type__c,BP_Tier__c,BP_Execution_Order__c, BP_Market__c,BP_Zoom_High__c, BP_Zoom_Low__c 
                                                  from BP_Segmentation__c where BP_Market__c =:market and BP_Type__c =:type order by BP_Execution_Order__c ASC];
            //Do classification based on Segmentations records
            //iterate on accIdPatientQuantity keySet i.e. AccId
            for(Id accId : accIdPatientQuantity.keySet()){
                //iterate on filterList
                for(BP_Segmentation__c filter:filterList){
                    if( (filter.BP_Zoom_High__c !=null && filter.BP_Zoom_Low__c != null) 
                       && (accIdPatientQuantity.get(accId) <= filter.BP_Zoom_High__c 
                       && accIdPatientQuantity.get(accId) >= filter.BP_Zoom_Low__c)){
                        updateAccList.add(new Account(id=accId,BP_ZoomClassification__c=filter.BP_Tier__c));
                    		break;
                       }else if((filter.BP_Zoom_High__c == null || filter.BP_Zoom_Low__c == null) 
                       && (accIdPatientQuantity.get(accId) >= filter.BP_Zoom_Low__c || 
                           accIdPatientQuantity.get(accId) <=filter.BP_Zoom_High__c)){
                           updateAccList.add(new Account(id=accId,BP_ZoomClassification__c=filter.BP_Tier__c));
                    		break;
                       }
                }
            }
        }
        
        if(updateAccList.size() > 0){
           update updateAccList;
        }
        
        //Calculation ends here          
    }
    
    global void finish(Database.BatchableContext bc) {
         // This method is intentionally left empty as no post-processing actions are required for this batch job.
        // If needed, this method can be used for logging final results, sending notifications, or handling errors that occurred during processing.

    }

    // Helper methods to reduce cognitive complexity
    private Set<Id> getAccountIds(List<Account> accList) {
        Set<Id> accIdSet = new Set<Id>();
        for (Account accRec : accList) {
            accIdSet.add(accRec.Id);
        }
        return accIdSet;
    }

    private List<OrderItem> getOrderItems(Set<Id> accIdSet) {
        String zoomProductString = System.Label.BP_ZoomInOfficeProductLabel + ',' + System.Label.BP_ZoomTakeHomeProductLabel;
        List<String> lstzoomProduct = zoomProductString.split(',');
        
        String zoomProduct_12NC = System.Label.BP_ZoomClassification_12NC;
        List<String> lstzoomProduct12NC = zoomProduct_12NC.split(',');
        
        return [SELECT id, Quantity, BP_Qty__c, Product2.Name, BP_FY_Shipping_Dt__c, OrderId, Order.AccountId,
                Product2.BP_ProductHierarchy__c, Product2.BP_ProdHierarchyDescription__c,Product2.BP_Part_No__c
                FROM OrderItem 
                WHERE Order.AccountId IN :accIdSet 
                AND BP_FY_Shipping_Dt__c = LAST_N_MONTHS:36 
                AND Product2.BP_ProductHierarchy__c IN :lstzoomProduct and Product2.BP_Part_No__c IN :lstzoomProduct12NC];
    }

    private Map<Id, List<OrderItem>> createOrderItemsMap(List<OrderItem> orderItems) {
        Map<Id, List<OrderItem>> accIdOrderItemsMap = new Map<Id, List<OrderItem>>();
        for (OrderItem item : orderItems) {
            if (!accIdOrderItemsMap.containsKey(item.Order.AccountId)) {
                accIdOrderItemsMap.put(item.Order.AccountId, new List<OrderItem>());
            }
            accIdOrderItemsMap.get(item.Order.AccountId).add(item);
        }
        return accIdOrderItemsMap;
    }

}