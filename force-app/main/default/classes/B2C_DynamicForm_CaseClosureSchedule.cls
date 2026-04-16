/***************************************************************************************************************************
Name: B2C_DynamicForm_CaseClosureSchedule
Copyright © Philips
============================================================================================================================
Purpose: Daily Batch Job to Close the Unused Cases from Dynamic Contact Form

============================================================================================================================
Test Class:  B2C_DynamicForm_CaseClosureBatchTest
History
VERSION     AUTHOR                  DATE             DETAIL
1.0         Nithin Vemula     	17/Oct/2025      Initial Creation (US-4009654)
***************************************************************************************************************************/

global  class B2C_DynamicForm_CaseClosureSchedule implements Schedulable {
    global String countryCode;

    public B2C_DynamicForm_CaseClosureSchedule(String countryCode) {
        this.countryCode = countryCode;
    }

    global void execute(SchedulableContext sc) {
        B2C_DynamicForm_CaseClosureBatch batch = new B2C_DynamicForm_CaseClosureBatch(countryCode);
        Database.executeBatch(batch, 200);
    }
}