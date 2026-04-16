/**
* @description       : 
* @author            : ChangeMeIn@UserSettingsUnder.SFDoc
* @group             : 
* @last modified on  : 05-21-2025
* @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
global class WC_SafetyAndQualityCaseScheduler implements Schedulable {
    
    public DateTime lastBatchRun;
    public DateTime executeBatch;
    
    /**
* @description  constractor for WC_SafetyAndQualityCaseScheduler
* @param lastBatchRun
* @param executeBatch
*/ 
    public WC_SafetyAndQualityCaseScheduler(DateTime lastBatchRun, DateTime executeBatch) {
        this.lastBatchRun = lastBatchRun;
        this.executeBatch = executeBatch;
    }
    
    /**
* @description  execute or process Schedular
* @param sc
*/ 
    global void execute(SchedulableContext sc) {
        try {
            DateTime currentExecutionTime = System.now();
            WC_SafetyAndQualityCaseCreationBatch batch = new WC_SafetyAndQualityCaseCreationBatch(null);
            Database.executeBatch(batch, 1);
            Integer addmin = Integer.valueof(Label.WC_safetycaseCreation_Interval);
            DateTime nextRunTime = currentExecutionTime.addMinutes(addmin);
            WC_SafetyAndQualityCaseScheduler.scheduleJob(nextRunTime, currentExecutionTime);
        }
        catch (Exception ex) {
            System.debug('Error in scheduler execution: ' + ex.getMessage());
        }
    }
    
    /**
* @description  process the schedule job
* @param runTime
* @param lastBatchRun
*/ 
    public static void scheduleJob(DateTime runTime, DateTime lastBatchRun) {
        String cronExpr = getCronExpression(runTime);
        String jobName = 'WC_CaseCreationBatchRun_' + String.valueOf(system.now());
        System.schedule(jobName, cronExpr, new WC_SafetyAndQualityCaseScheduler(lastBatchRun, null));
    }
    
    /**
* @description  corn expression creation 
* @param dt
*/ 
    private static String getCronExpression(DateTime dt) {
        return String.format('{0} {1} {2} {3} {4} ? {5}',
                             new List<String>{
                                 String.valueOf(dt.second()),
                                     String.valueOf(dt.minute()),
                                     String.valueOf(dt.hour()),
                                     String.valueOf(dt.day()),
                                     String.valueOf(dt.month()),
                                     String.valueOf(dt.year())
                                     }
                            );
    }
}