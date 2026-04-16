/**
* @Author  : Naresh K
* @Date : 15/09/2022
* @Project: Oral Health care
* @Description  : Helper class  to  validate contact update when terriotry is not assigend
@Test Class : BP_OHCTestCheck
version     Developer                   Date                Changes
1       Vinoth Panneer Selvam        19/09/2022     Addded new logic to update currencyIsoCode depends on OHC Market
* */
public without sharing class BP_ContactTriggerHandler {
    
    // to restrict contact update if contact is not assigned to territory
    public static void onBeforeInsert(List<Contact> newContactList) {
        list<contact> ohcContactList = new list<contact>();
        for(Contact contactRec : newContactList) {
            if(contactRec.BP_Market__c != null && contactRec.WC_WCMS_Contact__c  == FALSE){
                ohcContactList.add(contactRec);  
            }              
        }
        if(!ohcContactList.isempty()){
            BP_AccountTerrritoryValidationHandler.validateContactUpdate(ohcContactList);
        }
    }
    
    
    // to restrict contact update if contact is not assigned to territory
    public static void onBeforeUpdate(List<Contact> newContactList) {
        list<contact> ohcContactList = new list<contact>();
        for(Contact contactRec : newContactList) {
            if(contactRec.BP_Market__c != null && contactRec.WC_WCMS_Contact__c  == FALSE){
                ohcContactList.add(contactRec);  
            } 
            ohcContactList.add(contactRec);                
            
        }
        if(!ohcContactList.isempty()){
            BP_AccountTerrritoryValidationHandler.validateContactUpdate(ohcContactList);
        }
    }  
    
   
}