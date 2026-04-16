/**
@Classname :       B2C_KM_UpdateLocaleProductSchedulable 
@Description :     This class is written to schedule B2C_KM_UpdateLocaleProductRefrencesBatch 
@Author:           Anurag Singh NS
@Last Modified:    02/26/2016
**/
global class B2C_KM_UpdateLocaleProductSchedulable implements Schedulable {
   global void execute(SchedulableContext sc) {
      B2C_KM_UpdateLocaleProductRefrencesBatch bInstance = new B2C_KM_UpdateLocaleProductRefrencesBatch(); 
      database.executebatch(bInstance);
   }
}