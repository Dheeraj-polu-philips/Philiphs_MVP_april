global class WC_PO_BatchSchedulerMonthly implements Schedulable {
  
    // Execute method
    global void execute(SchedulableContext sc) {
        string monthly='Monthly';
        Database.executeBatch(new WC_CreatePO_BatchClass(monthly),1);
    }
    
   
}