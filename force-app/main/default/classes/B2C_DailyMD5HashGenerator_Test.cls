@isTest 
public class B2C_DailyMD5HashGenerator_Test{
//-- Test Method for Batch
@isTest
public static void test_HashGenerator()
{
    Md5Hash__c mdCustmSetting = new Md5Hash__c();
    mdCustmSetting.Hash_Code__c ='0000111112222';
    insert mdCustmSetting;
    
    
    Test.startTest();
    B2C_DailyMD5HashGenerator obj = new B2C_DailyMD5HashGenerator();
    DataBase.executeBatch(obj); 
    Test.stopTest();
}

//-- Test Method for Scheduler
@isTest
public static void schedulerTest() 
    {
        String CRON_EXP = '0 0 0 15 3 ? *';
        
       Md5Hash__c mdCustmSetting = new Md5Hash__c();
       mdCustmSetting.Hash_Code__c ='0000111112222';
       insert mdCustmSetting;
        
        Test.startTest();

            String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new B2C_DailyMD5HashGenerator());
            CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
            System.assertEquals(CRON_EXP, ct.CronExpression);
            System.assertEquals(0, ct.TimesTriggered);

        Test.stopTest();
        // Add assert here to validate result
    }

}