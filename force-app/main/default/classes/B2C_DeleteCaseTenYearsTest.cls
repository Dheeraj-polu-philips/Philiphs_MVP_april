@isTest 
public class B2C_DeleteCaseTenYearsTest {
    
    
    static testMethod void testMethod1() 
    {
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        System.runAs(testUser){
        
        List<sObject> ls = Test.loadData(Case.sObjectType, 'CaseRecordsGDPR');
        System.debug('*Lists**'+ls.size());
        System.assertEquals(ls.size(),9);
       
        Test.startTest();
        
        B2C_DeleteCaseTenYears obj = new B2C_DeleteCaseTenYears();
        DataBase.executeBatch(obj); 
        
        Test.stopTest();
    }
 }
    static testmethod void schedulerTest() 
    {
        String cron_exp = '0 0 0 15 3 ? *';
        
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        System.runAs(testUser){
                    
        Test.startTest();
        
        String jobId = System.schedule('ScheduleApexClassTest',  cron_exp, new B2C_DeletecaseTenYearsSched());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(cron_exp, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        
        Test.stopTest();
        
    }
   }
}