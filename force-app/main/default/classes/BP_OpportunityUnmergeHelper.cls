/**
* @Author  : Tania Bhattacharjee
* @Date : 14/08/2020
* @Project: Oral Health care
*
* @Description  : This class will reparent Auto Opportunities for unmerge.
*
* */
public with sharing class BP_OpportunityUnmergeHelper implements Queueable{
    private Map<String, String> mapAccountIds = new Map<String,String>();
    private Set<Id> lstOrderIds = new Set<Id>();
    private Set<Id> lstOldAccIds = new Set<Id>();
    private Set<String> setManualOpp = new Set<String>();
    public BP_OpportunityUnmergeHelper(Set<Id> lstOdrIds, Set<Id> lstAccIds, Set<String> setOpp){ 
        this.lstOrderIds = lstOdrIds; 
        this.lstOldAccIds = lstAccIds;
        this.setManualOpp = setOpp;
        system.debug('---lstOrderIds----'+lstOrderIds);
    }
    
    public void execute(QueueableContext context) {
        List<sObject> objUpdateList = new List<sObject>();
        List<Opportunity> delOpptyList = new List<Opportunity>();
        List<OrderItem> lstOHCOrderItem = new list<orderItem>();
        Map<Id,List<Date>> mapOrderWithShippedDt = new Map<Id,List<Date>>();
        Set<String> oppIdSet = new Set<String>();
        List<Database.SaveResult> updateResults = new List<Database.SaveResult>();
        try{
            //Get all orders
            for(OrderItem objOrdrLine : [Select Id,OrderId,BP_FY_Shipping_Dt__c,BP_Opportunity__c,BP_Product_Class_Description__c,BP_Opportunity__r.AccountId,BP_Net_Ext__c from OrderItem
                                         where OrderId IN:lstOrderIds AND BP_Opportunity__c NOT IN:setManualOpp]){
                                             if(!System.Label.BP_Prod_Exclution.contains(objOrdrLine.BP_Product_Class_Description__c) && 
                                                    objOrdrLine.BP_Net_Ext__c!=0.00 && objOrdrLine.BP_FY_Shipping_Dt__c!=Null && 
                                                    objOrdrLine.BP_FY_Shipping_Dt__c > Date.valueOf(System.Label.BP_MinOrderLineShippedDt)){
                                                 if(mapOrderWithShippedDt.containsKey(objOrdrLine.OrderId)){
                                                     mapOrderWithShippedDt.get(objOrdrLine.OrderId).add(objOrdrLine.BP_FY_Shipping_Dt__c);
                                                 }
                                                 else
                                                     mapOrderWithShippedDt.put(objOrdrLine.OrderId,new List<Date>{objOrdrLine.BP_FY_Shipping_Dt__c});
                                                 lstOHCOrderItem.add(objOrdrLine);
                                                 oppIdSet.add(objOrdrLine.BP_Opportunity__c);
                                             }
                                         }
            if(mapOrderWithShippedDt.keySet().size() > 0){
                map<string,string> orderTable = BP_OrderitemTriggerHelper.searchForOpportunity(mapOrderWithShippedDt); 
                for(orderItem objOrdrLine :lstOHCOrderItem){
                    string keyF = objOrdrLine.OrderId+'#'+string.valueOf(objOrdrLine.BP_FY_Shipping_Dt__c);
                    if(orderTable.containsKey(keyF)){
                        objUpdateList.add(new orderItem(Id=objOrdrLine.id,BP_Opportunity__c = orderTable.get(keyF)));
                    }
                }    
            }           
            if(objUpdateList!=Null && !objUpdateList.isEmpty()){
                updateResults = Database.UPDATE(objUpdateList, false);
            }  
            //Get all opportunity          
            for(Opportunity objOpp : [Select Id,accountId,BP_Auto_Opportunity__c,BP_Actual_Sale_Amount1__c,(Select id from Order_Products__r) from Opportunity 
                                      where BP_Auto_Opportunity__c=True AND accountId IN:lstOldAccIds]){
                                          if(objOpp.Order_Products__r.size()==0 && objOpp.BP_Actual_Sale_Amount1__c==0){
                                              delOpptyList.add(objOpp); 
                                          }
                                           else{
                                               oppIdSet.add(objOpp.Id);
                                          }
                                      }
               if(oppIdSet!=Null && !oppIdSet.isEmpty()){
                //rollup on opportunity
                BP_OrderitemTriggerHelper.rollUpOnOpp(oppIdSet);
            }
            //check for delete
            if(delOpptyList!=Null && !delOpptyList.isEmpty()){
                Delete delOpptyList; 
            }
            //check for update
            if(updateResults!=Null && !updateResults.isEmpty()){
                BP_AccountTriggerHelper.constructSaveResultMap(updateResults,objUpdateList,'BP_OpportunityUnmergeHelper');      
            }            
        }
        catch(Exception e){
            string errMsg = 'Line No: '+e.getLineNumber()+' ' +e.getMessage();
            BP_OrderitemTriggerHelper.captureErrorLog('BP_OpportunityUnmergeHelper',errMsg,'BP_OpportunityUnmergeHelper');              
        }        
    }       
}