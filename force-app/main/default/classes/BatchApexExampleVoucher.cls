global class BatchApexExampleVoucher implements Database.Batchable<Voucher__c>{
    
    List<Voucher__c> voucherBatchLIst = new  List<Voucher__c>();
    Integer checkOperationFromApex=0;
    
    global BatchApexExampleVoucher(){        
    }  
    
    global BatchApexExampleVoucher(List<Voucher__c> voucherList){
        voucherBatchLIst=voucherList;   
        checkOperationFromApex= 0;
    }  
    global BatchApexExampleVoucher(List<Voucher__c> voucherList,Integer getCheckOperation){
      
        voucherBatchLIst=voucherList;   
        checkOperationFromApex=getCheckOperation;
    }
    
    //global Database.QueryLocator start(Database.BatchableContext BC) {   
    global Iterable<Voucher__c> start(Database.BatchableContext BC) { 
        return voucherBatchLIst;
    }
    
    global void execute(Database.BatchableContext BC, List<Voucher__c> vccList) {
        // process each batch of records default size is 200
        try {            
            if(vccList.size()>0){
                
                if(checkOperationFromApex == 0)
                    insert vccList;  
                
                if(checkOperationFromApex == 1)                    
                    update vccList;
                
                if(checkOperationFromApex == 2) 
                    delete vccList;
            }                
            
        } 
        catch(Exception e) 
        {
            System.debug(e);
        }        
    }   
    
    global void finish(Database.BatchableContext BC) {
    }
}