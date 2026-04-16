/***************************************************************************************************************************
Name: B2C_Product2Trigger
Copyright © Philips
============================================================================================================================
Purpose: This is the apex trigger on Product2 object for Business process automation.
============================================================================================================================
Test Class:  
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0         Anurag Singh            06-Apr-2016      To bring the Service plan logic from Config Table to Product. 
1.1         Naresh chenikkayala     12-Dec-2023      as part US:2920074 included logic to call BP_ProductTriggerHandler class
                                                     updateProductHierarchy method.

***************************************************************************************************************************/ 
Trigger B2C_Product2Trigger on Product2 (Before Insert,Before Update) {

    if(Trigger.Isinsert && Trigger.IsBefore && B2C_CheckRecursive.product2TriggerRecursiveCheck()) {
        B2C_KM_UpdateLocaleMasterOnProduct2.B2C_UpdateLocaleMasterProduct(trigger.new,null,false);
    }
    if(Trigger.IsUpdate && Trigger.IsBefore && B2C_CheckRecursive.product2TriggerRecursiveCheck()) {
        B2C_KM_UpdateLocaleMasterOnProduct2.B2C_UpdateLocaleMasterProduct(trigger.new,trigger.oldMap,true);
    }
    //US186592 
    if((Trigger.IsInsert || Trigger.IsUpdate) && Trigger.IsBefore)
    {        
        B2C_LocaleProductManagement.generateUniqueProductID(Trigger.New);    
        //US:2920074 **3646828 Commenting the following code as per new requirement of Product Hierarchy //BP_ProductTriggerHandler.updateProductHierarchy(trigger.new, trigger.oldMap);       
    }  
}