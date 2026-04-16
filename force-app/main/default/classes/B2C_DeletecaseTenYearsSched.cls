global class B2C_DeletecaseTenYearsSched implements Schedulable {

 global void execute(SchedulableContext ctx) {
       B2C_DeleteCaseTenYears delecase = new B2C_DeleteCaseTenYears();
       Database.executeBatch(delecase,200);
   }   
}