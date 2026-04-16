/**
* @ClassName : B2B2C_ContactTrigger
* @Description : US254780 : This Trigger will create a Community User for the validated Contacts
* @Author : Preeti Khond  
* @CreateDate: 28/06/2017    
* @Last Modified : 
* #############Change Log#############
*  Modified by     Version     Change Date
*  
**/

trigger B2B2C_ContactTrigger on Contact (Before insert,After update, After insert){    
    
    if(!BP_AccountTerrritoryValidation.getOHCUser(userinfo.getUserId())){ 
        if(Trigger.isBefore && Trigger.isInsert){
            //US255897: This function will set the OwnerId for Contact as a Integration User 
            Set<Id> AccountId = new Set<Id>();
            Map<Id,ID> MapofAccountandOwnerId = new Map<Id,Id>();
            for(Contact con : Trigger.New)
            {
                if(!String.isnotBlank(con.BP_Market__c)){
                    AccountId.add(con.AccountId);
                }
            }
            List<Account> LstAccount = [Select Id,Name,OwnerId from Account where Id IN:AccountId];
            for(Account acc : LstAccount)
            {
                MapofAccountandOwnerId.put(acc.Id,acc.OwnerId);
            }
            for(Contact con : Trigger.New)
            {
                
                Id OwnerId = MapofAccountandOwnerId.get(con.AccountId);
                if(OwnerId !=null)
                    con.OwnerId= OwnerId;
                System.debug('Tabs......'+con.Enrollment_Tab_Access__c);
                if(con.Enrollment_Tab_Access__c =='' || con.Enrollment_Tab_Access__c==null)
                    con.Enrollment_Tab_Access__c = 'Assets;Contact;Contract;Subscriber;Role';
            }
        } 
        
        if((Trigger.isAfter && Trigger.isUpdate) || (Trigger.isAfter && Trigger.isInsert)){
            /**list the contacts having User Certified as checked**/
            List<Contact> conNew = new List<Contact>();
            for(Contact con: Trigger.new){
                if(con.User_Certified__c ==true && !String.isnotBlank(con.BP_Market__c)){
                    conNew.add(con);
                }
            }
            /**This method will create a Community User for the validated Contacts**/
            if(conNew !=null && conNew.size()>0)
                B2B2C_ContactTriggerHelper.createCommunityUser(conNew);       
        }
    }
    
  else {
    system.debug('insideISO');
    if(trigger.isInsert && trigger.isAfter) {
        BP_ContactTriggerHandler.onBeforeInsert(trigger.new);
        
    }
    if(trigger.isUpdate && trigger.isAfter) {
        BP_ContactTriggerHandler.onBeforeUpdate(trigger.new);
        system.debug('insideISO');
        
    } 
    } 
    
}