/**
@Classname :       B2B2C_UpdateUserLicenseBatchScheduler 
@Description :     US254782:This class is written to Schedule B2B2C_UpdateUserLicenseBatch class Everyday.
@Author:           Riddhi
@Last Modified:    12-Jul-2017
Depricated on 31-1-2018 : US275393
**/
global class B2B2C_UpdateUserLicenseBatchScheduler implements Schedulable {
    
    //public static String Cron_x= '0 0 1 * * ?';  
    
   /*global static String scheduleMe() {
        B2B2C_UpdateUserLicenseBatchScheduler SC = new B2B2C_UpdateUserLicenseBatchScheduler(); 
        return System.schedule('User License Update', Cron_x, SC);
    }*/
    global void execute(SchedulableContext ctx){
    
     //B2B2C_UpdateUserLicenseBatch batchJob = new B2B2C_UpdateUserLicenseBatch();
   
      //ID batchprocessid = Database.executeBatch(batchJob,200);   
    }
}