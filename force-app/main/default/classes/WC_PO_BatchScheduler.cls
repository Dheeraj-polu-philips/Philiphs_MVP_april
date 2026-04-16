/*===================================================================================
* Class :           WC_PO_BatchScheduler
* Author :          Vinod Beniwal
* Version :         1.0
* Description :     Schedulable class for PO
* Created Date :    10 March 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________
  07 April 2025               LTIMindtree           Second version (MVP 1.0)
==================================================================================*/
public class WC_PO_BatchScheduler implements Schedulable {
    
 /*
 * @description : Getting the Account IDs
 * @return Map<String, List<String>>
 */
    public static  Map<String, List<String>>  getAccountIds() {
        List<Account> accounts = [SELECT id,WC_Vendor__c, WC_Customer__c, WC_Vendor__r.WC_Home_Address__CountryCode__s,
                                  WC_Vendor__r.WC_Purchase_Organization__r.WC_Purchase_Organisation_Name__c, WC_Purchase_Order_Generation__c,
                                  WC_Vendor__r.WC_Purchase_Organization__r.WC_Company_Code__c, WC_Customer__r.WC_Home_Address__CountryCode__s,
                                  WC_Customer__r.WC_Sales_Area__r.WC_Sales_Organization__c, WC_Customer__r.WC_Sales_Area__r.WC_Distribution_Channel__c,
                                  WC_Customer__r.WC_Sales_Area__r.WC_Division__c,WC_Customer__r.WC_Sales_Area__r.WC_Company_Code__c 
                                  FROM Account WHERE Recordtype.Name ='Claimer'  AND (/*WC_Customer__c != null OR*/ WC_Vendor__c != null)]; 
        Map<String, List<String>> scheduleVsAccountIds = new Map<String, List<String>>();
        List<String> weeklyActs = new List<String>();
        List<String> monthlyActs = new List<String>();
        List<Id> actIds = new List<Id>();
        for(Account acts : accounts){
            actIds.add(acts.id);
        }
        Map<String,String> actvsSchedule = new Map<String,String>();
        List<WC_Claimer_Configuration__c> claimerconfigs = [SELECT id,WC_Purchase_Order_Generation__c,WC_Account_Claimer__c 
                                                            FROM WC_Claimer_Configuration__c WHERE WC_Account_Claimer__c IN: actIds];
        for(WC_Claimer_Configuration__c config : claimerconfigs){
            ActvsSchedule.put(config.WC_Account_Claimer__c, config.WC_Purchase_Order_Generation__c);
        }
        
        Map<String, List<WC_Domain_Classification__mdt>> domainClassMap = new Map<String, List<WC_Domain_Classification__mdt>>();
        List<WC_Domain_Classification__mdt> dClist = [SELECT id,WC_Purchase_Order_Generation__c,WC_Country_Region__r.WC_Country_ISO_Code__c,WC_Distribution_Channel__c,
                                                      WC_Company_Code__c,WC_Sales_Org__c,WC_Purchase_Organization__c,WC_Division__c
                                                      FROM WC_Domain_Classification__mdt];
        for(WC_Domain_Classification__mdt dc : DClist){
            List<WC_Domain_Classification__mdt> templst = new List<WC_Domain_Classification__mdt>();
            if(domainClassMap.containskey(dc.WC_Country_Region__r.WC_Country_ISO_Code__c)){
                templst = domainClassMap.get(dc.WC_Country_Region__r.WC_Country_ISO_Code__c);
                templst.add(dc);
                domainClassMap.put(dc.WC_Country_Region__r.WC_Country_ISO_Code__c,templst);
            }
            else{
                templst.add(dc);
                domainClassMap.put(dc.WC_Country_Region__r.WC_Country_ISO_Code__c,templst);
            }            
        }
        
        for (Account acc : accounts) {
            if(acc.WC_Purchase_Order_Generation__c != null ){
                if(acc.WC_Purchase_Order_Generation__c == 'Weekly'){
                    WeeklyActs.add(acc.id);
                }
                else{
                    MonthlyActs.add(acc.id);
                }
            }
            else if(ActvsSchedule.containsKey(acc.id)){
                if(ActvsSchedule.get(acc.id) == 'Weekly'){
                    WeeklyActs.add(acc.id);
                } else if(ActvsSchedule.get(acc.id) == 'Monthly'){
                    MonthlyActs.add(acc.id);
                }
            }
            else if(acc.WC_Vendor__c != null){
                if(domainClassMap.containsKey(acc.WC_Vendor__r.WC_Home_Address__CountryCode__s)){
                    for(WC_Domain_Classification__mdt dcCheck : domainClassMap.get(acc.WC_Vendor__r.WC_Home_Address__CountryCode__s)){
                        if(dcCheck.WC_Purchase_Organization__c == acc.WC_Vendor__r.WC_Purchase_Organization__r.WC_Purchase_Organisation_Name__c &&
                           dcCheck.WC_Company_Code__c == acc.WC_Vendor__r.WC_Purchase_Organization__r.WC_Company_Code__c)
                            if(dcCheck.WC_Purchase_Order_Generation__c == 'Weekly'){
                                WeeklyActs.add(acc.id);
                            }
                        else if(dcCheck.WC_Purchase_Order_Generation__c == 'Monthly'){
                            MonthlyActs.add(acc.id);
                        }
                    }
                }
                /*}*/
                
                
            }
        }
        scheduleVsAccountIds.put('Weekly',weeklyActs);
        scheduleVsAccountIds.put('Monthly',monthlyActs);
        return ScheduleVsAccountIds;
    }
    
    // Execute method
    public void execute(SchedulableContext sc) {
        Map<String, List<String>> accountIds = getAccountIds();
        
        // Run batch job for Weekly Accounts
        List<String> weeklyActs = accountIds.get('Weekly');
        if (weeklyActs != null && !weeklyActs.isEmpty()) {
        }
        
        // Run batch job for Monthly Accounts
        List<String> monthlyActs = accountIds.get('Monthly');
        if (monthlyActs != null && !monthlyActs.isEmpty()) {
        }
    }
    
    // Scheduling Job
    public static void scheduleWeeklyBatch() {
        String cronExp = '0 0 0 ? * 2'; // Runs every Monday at midnight
        String jobName = 'WeeklyBatchJob';
        System.schedule(jobName, cronExp, new WC_PO_BatchScheduler());
    }
    
    // Scheduling Job
    public static void scheduleMonthlyBatch() {
        String cronExp = '0 0 0 L * ?'; // Runs on the last day of the month
        String jobName = 'MonthlyBatchJob';
        System.schedule(jobName, cronExp, new WC_PO_BatchScheduler());
    }
    
    // Scheduling Batches
    public static void scheduleBatches() {
        scheduleWeeklyBatch();
        scheduleMonthlyBatch();
    }    
    
}