/*******************************************************************************************
Name:       B2C_AccountsGDPR
Copyright ©Philips
============================================================================================
Purpose: This apex class is used to check GDPR accounts under Account for incoming email Ids
============================================================================================
History

VERSION        AUTHOR                  DATE             DETAIL 
1.0 		Shrivatsa Sanjeev		   21-May-2021      Related to 3155485 
********************************************************************************************/
@RestResource(urlMapping='/api/Account/*')
global with sharing class B2C_AccountsGDPR {

    @HttpPost
    global static List<Account> markGDPRAccounts(List<String> emailIds){
        
       List<Account> markAccList = new List<Account>();
        for(Account acc : [Select Id, Personemail,GDPR_Account__c from Account Where PersonEmail IN: emailIds]){
            if(acc.PersonEmail != null){
               acc.GDPR_Account__c = true;
                markAccList.add(acc);
            }
        }
        if(!markAccList.isEmpty()){
            update markAccList;
        } 
        
        return markAccList;
    }
}