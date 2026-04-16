/*===================================================================================
* Class :          	B2C_ScheduleAgentConcurrency
* Author :          Nithin Vemula 
* Version :         1.0
* Description :     This class schedule the B2C_AgentConcurrencyBatch class to run on daily basis.
* Created Date :    03-May-2025
* Iteration :       1
==================================================================================*/

global class B2C_ScheduleAgentConcurrency implements Schedulable {
    global void execute(SchedulableContext sc) {
        String country;
        String triggerId = sc.getTriggerId();
        if(triggerId != null){
            CronJobDetail jobDetail = [SELECT Name FROM CronJobDetail WHERE Id in (SELECT CronJobDetailId FROM CronTrigger WHERE Id = :triggerId)];
            if(jobDetail != null){
                List<String> countryArray = jobDetail.Name.split('_');
                country = countryArray.get(1);
                B2C_AgentConcurrencyBatch obj = new B2C_AgentConcurrencyBatch();
                obj.processAgentConcurrency(country, jobDetail.Name);
            }
        }
    }
}