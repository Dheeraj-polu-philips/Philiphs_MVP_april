/**
@Classname :       B2C_KM_UpdateWebCatProductInfo_Schedule 
@Description :     This class is written to schedule B2C_KM_UpdateWebCatProductInfoBatch class.
@Author:           Meeta Pramanik
@Last Modified:    05/25/2016
**/

global class B2C_KM_UpdateWebCatProductInfo_Schedule implements schedulable

{
    /* This method processes query result in batches */
    global void execute(SchedulableContext SC)
    {
      B2C_KM_UpdateWebCatProductInfoBatch alias = new B2C_KM_UpdateWebCatProductInfoBatch();
      database.executebatch(alias);
    }
     
}