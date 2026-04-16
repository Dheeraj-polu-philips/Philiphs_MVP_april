/**
@Classname :       B2C_MaskInactiveUsersTwoYears
@Description :     This class is written for scheduling GDPR Inactive Users masking.
@Author:           Sujit Nirkhe
@Last Modified:    23/10/2019
**/
global class B2C_MaskInactiveUsersTwoYearsSched implements Schedulable {

 global void execute(SchedulableContext ctx) {
       B2C_MaskInactiveUsersTwoYears maskUsers = new B2C_MaskInactiveUsersTwoYears();
       Database.executeBatch(maskUsers,100);
   }   
}