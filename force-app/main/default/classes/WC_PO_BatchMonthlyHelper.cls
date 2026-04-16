public without sharing class  WC_PO_BatchMonthlyHelper {
    
    public static void scheduleForMonthOffset(Integer monthOffset) {
    Date today = Date.today();
 
        Date futureDate = Date.newInstance(today.year(), today.month(), 1).addMonths(monthOffset);
        Integer year = futureDate.year();
        Integer month = futureDate.month();
        if (month > 12) {
            month = 1;
            year = year + 1;
        }
 
        String monthStr = (month < 10) ? '0' + month : String.valueOf(month);
        String monthKey = year + '-' + monthStr;
 
        // Fetch from Custom Metadata
        List<WC_Last_Business_Working_Day_Monthly__mdt> records = [
            SELECT WC_Last_Working_Day__c
            FROM WC_Last_Business_Working_Day_Monthly__mdt
            WHERE WC_Month__c = :monthKey
            LIMIT 1
        ];
 
        if (records.isEmpty()) {
            System.debug('No CMDT entry found for month: ' + monthKey);
            return;
        }
 
        Date runDate = records[0].WC_Last_Working_Day__c;
 
        // Cron Expression → 8 PM on Last Working Day
        String cronExp = '0 0 4 ' + runDate.day() + ' ' + runDate.month() + ' ? ' + runDate.year();
        String jobName = 'POBatchScheduler_' + monthKey;
 
        // Check for existing job
        List<CronTrigger> jobs = [
            SELECT Id FROM CronTrigger
            WHERE CronJobDetail.Name = :jobName AND State = 'WAITING'
        ];
 
        if (!jobs.isEmpty()) {
            System.debug('Job already scheduled for: ' + jobName);
            return;
        }
 
        System.schedule(jobName, cronExp, new WC_PO_BatchSchedulerMonthly());
        System.debug('Scheduled job: ' + jobName + ' at: ' + cronExp);
    }

}