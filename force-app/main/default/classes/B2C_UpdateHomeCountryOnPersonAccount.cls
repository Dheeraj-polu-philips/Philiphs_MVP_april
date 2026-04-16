/*===================================================================================
* Class :          	B2C_UpdateHomeCountryOnPersonAccount 
* Author :           Neha Wakchaware 
* Version :         1.0
* Description :     Created as per requirement mentioned in US2153992
* Created Date :    27th July 2022  
* Iteration :       1
* Date Modified             Modified By                    Description of the update
9th August 2022           Neha Wakchaware        added conditions to bypass process builders on account
==================================================================================*/

public class B2C_UpdateHomeCountryOnPersonAccount implements Database.Batchable<sObject> {
    Public Integer definedBatchSize = Integer.valueof(Label.Account_Batch_Size);  // Batch size defined in custom label 
    Public Database.QueryLocator start(Database.BatchableContext BC){
        String searchValue = 'None';
        // Date_Value  will be the date for which we need to update the records
        String Start_Date = Label.AccountBatch_StartDate;
        String End_Date = Label.AccountBatch_EndDate;
        if(String.isBlank(Start_Date)){
            Start_Date = '2000-01-01T00:00:00Z';
        }
        if(String.isBlank(End_Date)){
            End_Date = String.valueof(System.now());
        }

        Id personRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
        String query = 'Select Id,RecordTypeId, IsPersonAccount ,name,BillingCountry ,PersonMailingCountry,ShippingCountry,PersonOtherCountry,Alternate_Country__c From Account Where (PersonOtherCountry = Null OR PersonOtherCountry = \''+String.escapeSingleQuotes(searchValue)+'\') AND ((BillingCountry != Null AND BillingCountry != \''+String.escapeSingleQuotes(searchValue)+'\') OR (PersonMailingCountry != Null AND PersonMailingCountry !=  \''+String.escapeSingleQuotes(searchValue)+'\') OR (ShippingCountry != Null AND ShippingCountry !=  \''+String.escapeSingleQuotes(searchValue)+'\')OR (Alternate_Country__c != Null AND Alternate_Country__c !=  \''+String.escapeSingleQuotes(searchValue)+'\'))AND RecordTypeId=\''+String.escapeSingleQuotes(personRecordTypeId)+'\' AND IsPersonAccount = true AND CreatedDate >='+Start_Date +' AND CreatedDate <='+End_Date;
        return Database.getQueryLocator(query); 
    }
    
    Public void execute(Database.BatchableContext bc, List<Account> accountList){ 
        List<Account> accountsToUpdateList  = new List<Account>();  //List of accounts to be updated
        Map<Id,String> mapOfAccountIdAndCountry  = new Map<Id,String>() ;  //Map to store country value
        // Fill the map with correct country
        for(Account acc: accountList){
            if(!String.isBlank(acc.PersonMailingCountry)){
                mapOfAccountIdAndCountry.put(acc.id,acc.PersonMailingCountry);
            }  else if(!String.isBlank(acc.ShippingCountry)){
                mapOfAccountIdAndCountry.put(acc.id,acc.ShippingCountry);
            } else if(!String.isBlank(acc.BillingCountry)){
                mapOfAccountIdAndCountry.put(acc.id,acc.BillingCountry);
            }  else if(!String.isBlank(acc.Alternate_Country__c)){
                mapOfAccountIdAndCountry.put(acc.id,acc.Alternate_Country__c);
            }
        }

        for(Account acc: accountList){
            if(mapOfAccountIdAndCountry.get(acc.id) != Null){
                acc.PersonOtherCountry = mapOfAccountIdAndCountry.get(acc.id);
                accountsToUpdateList.add(acc);
            }
            
        }
        
       List<Error_Log__c> errorList = new List<Error_Log__c>();
        if(!accountsToUpdateList.isEmpty()){
                Database.SaveResult[] srList = Database.update(accountsToUpdateList, false);
                
                // Iterate through each returned result
                for (Database.SaveResult sr : srList) {
                        if (sr.isSuccess()) {
                           // System.debug('Successfully updated accounts########' + sr.getId());
                        }
                        else {
                                // Operation failed, so get all errors                
                                for(Database.Error err : sr.getErrors()) {
                                    //System.debug(err.getStatusCode() + '---errormsg--' + err.getMessage());
                                    // Create error log records
                                    Error_Log__c errLogRec = new Error_Log__c(Source__c = 'Person Account Update Error', Message_Body__c = 'Errors List', Error_Status__c = 'New', Error_Description__c = err.getMessage());
                                    errorList.add(errLogRec);
                                }
                        }
                }
             if(!errorList.isEmpty() && errorList.size()>0){
                insert errorList;
            }
        }
        
    }
    
    Public void finish(Database.BatchableContext bc){
        
    }
}