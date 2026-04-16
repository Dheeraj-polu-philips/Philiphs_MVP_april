public class WC_GeneratePO_BatchScheduler  implements Schedulable{
     
    public void execute(SchedulableContext sc) {
        List<wc_claim__c> recordsToProcess = [
            SELECT id,WC_Vendor_Purchaseorg__c FROM wc_claim__c
            WHERE (WC_Status__c='Valorised' )and WC_PO_Exclusion__c =null and WC_PO_Number__c=null 
            and WC_Vendor_SAP_Identification__c<> null and WC_Purchase_Organisation__c<> null
            
        ];
 
        if (!recordsToProcess.isEmpty()) {
            Set<string> idList = new Set<string>();
            string temp;
            for (wc_claim__c cl : recordsToProcess) {
                idList.add(cl.WC_Vendor_Purchaseorg__c);
                if (temp!=null){
                    temp=cl.WC_Vendor_Purchaseorg__c;
                }
            }
            
            //string firstId = idList.remove();
            Database.executeBatch(new WC_generatePO_batchclass(temp, idList), 1);
        }
    }


}