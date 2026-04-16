/****************************************************************************************
* Create By     :   Sai Harish
* Create Date   :   15-Oct-2019
* Description   :   Schedulable Class to delete records 10 years after expiration of the Service contract
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Sai Harish          15-Oct-2019       Created  
*****************************************************************************************/
global class B2C_Schedulable_OldContractDeleterBatch implements schedulable {

    global void execute(SchedulableContext sc)
	{
		B2C_Batch_OldContractDeleter runScheduleBatch= new B2C_Batch_OldContractDeleter();
		database.executeBatch(runScheduleBatch,100);            
	}
    
}