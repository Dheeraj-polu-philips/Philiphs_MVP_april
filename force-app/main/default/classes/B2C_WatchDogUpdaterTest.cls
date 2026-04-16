/**
@Classname :       B2C_WatchDogUpdaterTest
@Description :     This test class is written to cover B2C_WatchDogUpdater class. 
@CreatedBy:          Riddhi Basnal
@Last Modified:    04/01/2016
**/
@isTest(SeeAllData='true')
public class B2C_WatchDogUpdaterTest {

    public testmethod static void B2C_WatchDogUpdaterTest() {
        Test.StartTest();
        B2C_WatchDogUpdater sh1 = new B2C_WatchDogUpdater();
        String sch = '0 15 * * * ?'; //schedule interval time
        String jobId = system.schedule('Test check', sch, sh1);
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id =: jobId];
        Test.stopTest();
    }
}