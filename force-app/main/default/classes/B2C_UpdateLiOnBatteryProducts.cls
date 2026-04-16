/*===================================================================================
* Class :          	B2C_UpdateLiOnBatteryProducts 
* Author :           Neha Wakchaware 
* Version :         1.0
* Description :     Created as per requirement mentioned in US2250117
* Created Date :    29th Sept 2022  
* Iteration :       1
* Date Modified             Modified By                    Description of the update

==================================================================================*/

global class B2C_UpdateLiOnBatteryProducts implements Database.Batchable<sObject> {
    
    global List<Li_On_Product__c> LiOnProductCodesList = Li_On_Product__c.getAll().Values();
    global Set<String> liOnProductCodeSet1 =  new Set<String> ();
    global Set<String> LiOnProductCodeSet2 =  new Set<String> (); 
    global Database.QueryLocator start(Database.BatchableContext BC){
        For(Li_On_Product__c code: LiOnProductCodesList){
            liOnProductCodeSet1.add(code.name);
        }

        String query = 'Select id,name,Li_ion_battery__c from product2 where Li_ion_battery__c=false and name IN :liOnProductCodeSet1' ;
        //system.debug('query==='+query);
        return Database.getQueryLocator(query); 
    }
    
    global void execute(Database.BatchableContext bc, List<Product2> productList){  
        List<Product2> productUpdateList = new List<Product2> ();
        For(Li_On_Product__c code: LiOnProductCodesList){
            LiOnProductCodeSet2.add(code.name.toUpperCase());
        }

        For(Product2 p: productList){
            if(LiOnProductCodeSet2.contains(p.name.toUpperCase())){
                p.Li_ion_battery__c = true;
            } else {
                p.Li_ion_battery__c = false;
            }
            productUpdateList.add(p);
            
        }
        
        if(!productUpdateList.isEmpty()){
            Database.SaveResult[] srList = Database.update(productUpdateList, false);
            
            // Iterate through each returned result
            for (Database.SaveResult sr : srList) {
                if (sr.isSuccess()) {
                    //System.debug('Successfully updated product########' + sr.getId());
                }
                else {
                    // Operation failed, so get all errors                
                    for(Database.Error err : sr.getErrors()) {
                       // System.debug('######'+err.getStatusCode() + '---errormsg--' + err.getMessage());
                    }
                }
            }
        }
    }
    
    global void finish(Database.BatchableContext bc){ 
    }
}