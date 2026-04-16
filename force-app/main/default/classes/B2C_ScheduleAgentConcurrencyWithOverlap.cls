/*===================================================================================
* Class :          	B2C_ScheduleAgentConcurrencyWithOverlap 
* Author :          Mehaboob Arshiya 
* Version :         1.0
* Description :     This class schedule the B2C_AgentConcurrencyWithOverlapBatch class to run on daily basis.
* Created Date :    03-March-2025
* Iteration :       1
==================================================================================*/

global class B2C_ScheduleAgentConcurrencyWithOverlap implements Schedulable {
    global void execute(SchedulableContext sc) {
        B2C_AgentConcurrencyWithOverlapBatch obj = new B2C_AgentConcurrencyWithOverlapBatch();
        obj.processAgentConcurrency();
    }
}