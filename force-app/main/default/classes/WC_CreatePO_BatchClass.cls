/*===================================================================================
* Class :           WC_CreatePO_BatchClass
* Author :          Vinod Beniwal
* Version :         1.0
* Description :     Batch class for PO
* Created Date :    06 March 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________
  22 April 2025               LTIMindtree           Second version (MVP 1.0)  
==================================================================================*/
public class WC_CreatePO_BatchClass implements Database.Batchable<SObject> ,Database.AllowsCallouts,Database.Stateful {
    private string pofreq; 
    private List<Id> purchaseOrderIds = new List<Id>(); 

    public WC_CreatePO_BatchClass(String pofreq) {
        this.pofreq = pofreq;
    }
    
	// start method
    public Database.QueryLocator start(Database.BatchableContext bc) {
                String qry = 'SELECT Id, Name, WC_AccountID__c, WC_AccountID__r.Name, WC_AccountID__r.RecordType.Name, WC_Company_Code__c, WC_Document_Type__c, WC_Vendor_Number__c, ' +
                    'wc_Purchase_Organization__r.Name, CurrencyIsoCode, WC_Reimbursement_Number__c, WC_Purchase_Group__c ' +
                    'FROM WC_Purchase_Order__c ' +
                    'WHERE WC_AccountID__c != null ' +
                    'AND WC_Integration_Status__c != \'PO Created\' ' + 
                    'AND  WC_Purchase_Order_Generation__c =:pofreq ' + 
                    'AND WC_AccountID__r.RecordType.Name = \'Vendor\''+
                    'And WC_Confirmation_Date__c=null';
        return Database.getQueryLocator(qry);
    }
    
	// execute method
    public void execute(Database.BatchableContext bc, List<WC_Purchase_Order__c> scope) {
        for (WC_Purchase_Order__c po : scope) {
            if(!Test.isRunningTest()){
            WC_PurchaseOrderUtilityClass.PurchaseorderMethod(po.Id);
            }
                purchaseOrderIds.add(po.id);
        }
    }
	
    // finish method
    public void finish(Database.BatchableContext bc) {
        List<string> freq=new List<string>();
        List<WC_Purchase_Order__c> polst = [SELECT id,WC_Integration_Status__c, WC_Purchase_Order_Generation__c FROM WC_Purchase_Order__c WHERE id IN: purchaseOrderIds];
        for(WC_Purchase_Order__c po : polst){
            po.WC_Integration_Status__c = 'PO Created';
             po.WC_Order_Sent_Date__c=system.today();
            freq.add(po.WC_Purchase_Order_Generation__c);
        }
        try{
            update polst;
             if(!Test.isRunningTest()){
            if (freq.contains('Monthly')){
                
            WC_PO_BatchMonthlyHelper.scheduleForMonthOffset(1);
            }
             }
            
            
        }
        catch(exception e){
            WC_ErrorLoggerClass.createErrorLog('WC_CreatePO_BatchClass',e.getStackTraceString(),e.getMessage(),e,'','','Batch Class');
        }
    }
    
   

}