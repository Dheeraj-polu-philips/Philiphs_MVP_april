/*===================================================================================
* Class :           WC_ProductGroupCountryTrg
* Author :          Navdeep Pundeer
* Version :         1.0
* Description :     trigger on product group country
* Created Date :    28 Nov 2024
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________
  			              LTIMindtree           Second version (MVP 1.0)
==================================================================================*/
trigger WC_ProductGroupCountryTrg on WC_Product_Group_Country__c (After Insert) {

     if(!BP_OHC_ByPassSetting__c.getInstance().WC_Product_Group_Country_Trigger_By_Pass__c){
        if(Trigger.isAfter && Trigger.isInsert){     
            WC_ProductGroupCountryHandler.afterInsertHandler(Trigger.new);            
        }
	}
}