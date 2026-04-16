/*****
Class Name: B2C_CaseOrderServiceClass
Description: This class is written for web service call to SAP for replacements orders.
Author: Sagar Patnoorkar
Last Modified: 17th June 2015
*****/
global inherited sharing class B2C_CaseOrderServiceClass {
    
    public  static void updateReplacementOrderStatus(List<Case> caseList){
        for(Case cs:caseList){
            if(cs.Ship_To_Consumer__c){
                cs.Work_Order_Status__c = 'XX3 - Replacement Order closed';
            }else{
                cs.Work_Order_Status__c = '315 - Replacement set shipped';
            }
            
        }
    }
    
    webservice static void submitReplacementOrder(id caseid){
     try{
        case cs = new case(id = caseid);
        cs.Replacement_Order_Status__c = '111 - Order Sent to Supplier';
        cs.Work_Order_Status__c = 'R12 - Replacement order sent (Manual)';
            update cs;
         }
       Catch(DmlException e){
            System.debug('An error occurs :- '+ e.getMessage());
               }
        
    }
    
    webservice static void submitRefundOrder(id caseid){
     try{
        case cs = new case(id = caseid);
       // cs.Replacement_Order_Status__c = '111 - Order Sent to Supplier';
        cs.Work_Order_Status__c = 'R57 - Refund - Product will be refunded, finalize repair/exchange';
        update cs;
        }
       Catch(DmlException e){
            System.debug('An error occurs :- '+ e.getMessage());
               }
        
    }
}