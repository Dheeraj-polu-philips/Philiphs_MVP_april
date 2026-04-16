@istest
public class ST_TestDeactivateInactiveUsers {
static testMethod void testschedule(){
    String cronExpr = '0 0 0 15 3 ? *';
    Test.startTest();
    ST_DeactivateInactiveUsersSC usr = new ST_DeactivateInactiveUsersSC();
    String jobId = System.schedule('TestJob', cronExpr, usr);
   // usr.execute(null);
    Test.stopTest();
}
}