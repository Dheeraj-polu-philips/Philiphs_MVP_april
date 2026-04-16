public class B2C_PTP_AccountUtility{

    public static void blacklistPTR_On_AccountBlacklist(List<Account> listAccount){
        set<Id> accountIdsSet = new set<Id>();
        for(Account accObj : listAccount){
            Account oldAccount =  (Account)Trigger.oldMap.get(accObj.Id);
            if(accObj.PTP_Blacklisted__c == true && oldAccount.PTP_Blacklisted__c != accObj.PTP_Blacklisted__c ){
                system.debug('***accObj:'+accObj);
                accountIdsSet.add(accObj.Id);
            }
        }
        if(accountIdsSet != null && !accountIdsSet.isEmpty() && accountIdsSet.size() > 0){
            system.debug('***accountIdsSet :'+accountIdsSet );
            List<Product_Test_Registration__c> listRegistrations = [SELECT Id,Blacklisted__c FROM Product_Test_Registration__c
                                                                    WHERE (Status__c != 'Closed' OR Status__c != 'Closed - Incomplete') 
                                                                    AND Blacklisted__c = false
                                                                    AND Person_Account__c IN: accountIdsSet]; 
            
            List<Product_Test_Registration__c> listRegistrationsToUpdate = new List<Product_Test_Registration__c>();
            
            if(listRegistrations != null && !listRegistrations.isEmpty()){
                system.debug('***listRegistrations :'+listRegistrations );
                for(Product_Test_Registration__c ptrObj : listRegistrations){
                      ptrObj.Blacklisted__c = true;
                      ptrObj.Status__c = 'Rejected';
                      listRegistrationsToUpdate.add(ptrObj);
                }
            } 
            if(listRegistrationsToUpdate != null && !listRegistrationsToUpdate.isEmpty() && listRegistrationsToUpdate.size() > 0){
                system.debug('***listRegistrationsToUpdate :'+listRegistrationsToUpdate );
                update listRegistrationsToUpdate;                      
            }            
        }
    }
}