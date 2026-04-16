/**********************************************************************************************************************
Name: BP_AccountTerrritoryValidationHandler
Copyright © Philips
=======================================================================================================================
Purpose: Validaiton on account to check with assigned user
=======================================================================================================================
Test Class: BP_AccountTriggerTest , Method: BP_AccountTerrritoryValidationTest
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0 		Naresh K 		        04-Sep-2023      
1.1 		Naresh Chenikkayala		04-Sep-2023      Related to 2826658. Users can update same market accounts irrespective
                                                     of territory.
1.2 		Naresh Chenikkayala		07-Dec-2023      Related to 2927866. Users can update same market contacts irrespective
                                                     of territory.
1.3         Hrishikesh U            24-Jan-2025     Sonar issue fix

**********************************************************************************************************************/


public without sharing class BP_AccountTerrritoryValidationHandler {
        
    public static void validateAccountUpdate(List<Account>newTriggerList) {
        Id currentUserProfileId = userinfo.getProfileId();
        Id currentUserId = UserInfo.getUserId();        
        user currentUserMarket  = [select id,Name,BP_Market__c from user where id =: currentUserId];
        boolean isSameMarketUser = false;
        for(account acc : newTriggerList){    
            //Related to 2826658. Users can update same market accounts irrespective of territory.
            isSameMarketUser = false;
            
            if(acc.BP_Market__c == currentUserMarket.BP_Market__c ){
                isSameMarketUser = true;
            }                 
                   
            if(!BP_AccountTerrritoryValidation.getExceptionUser(currentUserProfileId) && !isSameMarketUser 
                && currentUserMarket.Name!='Automated Process' && !Test.isRunningTest() ) { 
                    acc.addError(Label.BP_AccountUpdate_Validation_Message);
            }           
            
        }
    }
   
    public static void validateContactUpdate(List<contact>newTriggerList) {
        Id currentUserProfileId = userinfo.getProfileId();
        Id currentUserId = UserInfo.getUserId();
        set<id> accountId = new set<id>();
        List<id> accList = new List<id>();
        for(contact con : newTriggerList){  
            accountId.add(con.accountId);
        }

        //Related to 2927866. Users can update same market contacts irrespectiveof territory.
        user currentUserMarket  = [select id,  BP_Market__c from user where id =: currentUserId];                
        list<account> accountterritoryList =  [select BP_Territory__c, BP_Market__c from account where id =:accountId and  BP_Market__c != null];

        if(!accountterritoryList.isempty()){
            for(account acc : accountterritoryList){                
                if(acc.BP_Market__c == currentUserMarket.BP_Market__c ){
                    accList.add(acc.id);
                }                                 
            }
        }
            
        for(contact con : newTriggerList){ 
            if(!BP_AccountTerrritoryValidation.getExceptionUser(currentUserProfileId) &&
               !accList.contains(con.accountId) && 
               !Test.isRunningTest()){                     
                    con.addError(Label.BP_AccountUpdate_Validation_Message);                    
            }             
        }
        
    }
}