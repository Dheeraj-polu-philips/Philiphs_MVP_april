/***************************************************************************************************************************
Name: BP_AccountMergeService
Copyright © Philips
============================================================================================================================
Purpose: This class will check Potential Duplicate Accounts and return to LWC Component. also check the user has access to 
edit Account, user market and current account market same or not to proceed with merge operation.
============================================================================================================================
Test Class:  BP_AccountMergeService_Test 
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0 		Naresh Chenikkayala		01/Nov/2023      This class will check Potential Duplicate Accounts and return to LWC Component.

***************************************************************************************************************************/
public with sharing class BP_AccountMergeService {
    
    //this method will return the Potential Duplicate Accounts.
    @AuraEnabled(cacheable=true)
    public static DuplicateAccountsWrapper getDuplicateAccounts(  String recordId, String objectName ){
        List<String> fieldNames = new List<String>(System.Label.BP_AccountDuplicateFieldsCheck.split(';'));                
        //form query based on the fields configured in the Custom label.
        String sQuery = 'SELECT Id';
        if(fieldNames.size()> 0 ) {
            for( String f : fieldNames){
                sQuery +=  ' , ' + f ;
            }
        }
        sQuery +=  ' FROM ' + objectName + ' WHERE Id = \''  + String.escapeSingleQuotes(recordId) + '\'';        
        Account acc = Database.query(sQuery);//return the current record details.        
        //prepare query to match the accounts details based on the fields configured in custom label.
        String sQuery1 = 'SELECT Id,  BP_PowerCerv_Account_Id__c, createddate  ';
        if(fieldNames.size()> 0 ) {
            for( String f : fieldNames){
                sQuery1 +=  ' , ' + f ;
            }
        }
        sQuery1 +=  ' FROM ' + objectName ;        
        if(fieldNames.size()> 0 ) { 
            sQuery1 += ' WHERE id  <> \'' + String.escapeSingleQuotes(recordId) + '\'' + ' and BP_is_OHC_Account__c = true  and ';
        }             
        Integer listsize = fieldNames.size();             
        if(fieldNames.size()> 0 ) { 
            Integer i = 0;           
            for( String f : fieldNames){
                i++;                
                string temp = (String)acc.get(f);                
                if (temp == null) {
                    sQuery1 +=   f + ' = null' ;    
                }else {
                    sQuery1 +=   f + '= \'' + String.escapeSingleQuotes(temp) + '\'' ;
                }
                if(i != listsize){
                    sQuery1 += ' and ';
                }
            }                                                
        }        
        sQuery1 +=  ' ORDER BY BP_PowerCerv_Account_Id__c DESC NULLS LAST ,  CreatedDate DESC limit 5';                    
        List<Account> accList = Database.query(sQuery1); //This will return duplicate accounts.
        List<Account> accMapList = new List<Account>();
        for (Account a:accList) {
            accMapList.add(a);
        }

        DuplicateAccountsWrapper accwrapData = new DuplicateAccountsWrapper();
        accwrapData.dupAccounts = accMapList;
        accwrapData.Message = 'We found ' + accList.size() + ' potential duplicate of this Account.';   
        accwrapData.listCount = accMapList.size();    
        return accwrapData;
    }

    
    //this method will check the user has access to edit Account and also it will check user market and current account market same or not.
    @AuraEnabled(cacheable=true)
    public static AccountdetailsWrapper checkUserAccess(String recordid ) {
        Boolean hasaccess = false;
        string errmsg;        
        
        //check current user assigne to 'BP_Account_Merge' PermissionSet.
        for (PermissionSetAssignment p:[SELECT Id, PermissionSetId, PermissionSet.Name, PermissionSet.ProfileId, 
                                        PermissionSet.Profile.Name, AssigneeId, Assignee.Name 
                                        FROM PermissionSetAssignment 
                                        WHERE AssigneeId =:userinfo.getUserId() and PermissionSet.name = 'BP_Account_Merge']){
            hasaccess = true;                     
        }
        //Start :US 3067995
        user currentUserMarket  = [select id,BP_Market__c from user where id =: UserInfo.getUserId()];                
        if(!hasaccess){
            if(currentUserMarket.BP_Market__c == 'NAM'){
                errmsg = Label.BP_NAM_AccountMergeError;
            }else{
                errmsg = Label.BP_AccountMergeError;
            }            
        }
        //END :US 3067995
        else{            
			account acc = [SELECT id, Name, BP_Market__c  FROM Account where id =:recordid ];            
            if (acc.BP_Market__c != currentUserMarket.BP_Market__c ) {
                hasaccess = false;
                errmsg = Label.BP_AccountMergeError;                       
            }
        }        
        
        AccountdetailsWrapper accwrapAccess = new AccountdetailsWrapper();
        accwrapAccess.priaccountName = '';
        accwrapAccess.secaccountName = '';
        accwrapAccess.updatePowercervid = '';
        accwrapAccess.priaccountPowerCervId = '';
        accwrapAccess.secaccountPowerCervId = '';
        accwrapAccess.userHasAccess = hasaccess;
        accwrapAccess.errorMessage = errmsg;
        return accwrapAccess;
    }

    //this method will return primary and Secondary account details.
    @AuraEnabled(cacheable=true)
    public static AccountdetailsWrapper getAccountDetails(  String priAccId , String secAccId,Boolean istooglechecked) {
        String pName;
        string sname;
        String priPowerCervId;
        String secPowerCervId;
        String newPowercervid;        
        for(account a : [SELECT id, Name, BP_PowerCerv_Account_Id__c  FROM Account where id =:priAccId ]){
            pName = a.Name;
            newPowercervid = a.BP_PowerCerv_Account_Id__c;
            priPowerCervId = a.BP_PowerCerv_Account_Id__c;
        } 

        for(account ac : [SELECT id, Name, BP_PowerCerv_Account_Id__c  FROM Account where id =:secAccId ]){
            sname = ac.Name;
            secPowerCervId = ac.BP_PowerCerv_Account_Id__c;                
            if (istooglechecked ) {
                newPowercervid = ac.BP_PowerCerv_Account_Id__c;    
            }            
        }

        AccountdetailsWrapper wrapAccDetails = new AccountdetailsWrapper();
        wrapAccDetails.priaccountName = pName;
        wrapAccDetails.secaccountName = sname;
        wrapAccDetails.updatePowercervid = newPowercervid;
        wrapAccDetails.priaccountPowerCervId = priPowerCervId;
        wrapAccDetails.secaccountPowerCervId = secPowerCervId;
        wrapAccDetails.userHasAccess = true;
        wrapAccDetails.errorMessage = '';
        return wrapAccDetails;
    }

    //below methos will update the wining Account Id. 
    @AuraEnabled 
    public static String upsertAccountDetails(String recordId,String wininingId, Boolean overrideCustNoFlag){                              
        try{
            List<String> accIds = new List<String>{recordId, wininingId};
            //querying on account to check if this is SAP or PowerCerv
            Map<Id, Account> accMap = new Map<Id, Account>([Select Id, BP_PowerCerv_Account_Id__c,(select ID from Claims4__r) from Account where Id IN:accIds]);
            String acc1Type = (accMap.get(accIds[0]).BP_PowerCerv_Account_Id__c.length()<9) ? 'PowerCerv' : 'SAP';
            String acc2Type = (accMap.get(accIds[1]).BP_PowerCerv_Account_Id__c.length()<9) ? 'PowerCerv' : 'SAP';
			Integer claims1 = accMap.get(accIds[0]).Claims4__r.size();
            Integer claims2 = accMap.get(accIds[1]).Claims4__r.size();
            
            if(acc1Type=='SAP' && acc2Type=='PowerCerv' && claims1>0){
                return System.Label.BP_Merge_Error_for_Claims2;
            }
            else if(acc1Type=='SAP' && acc2Type=='PowerCerv'){
                return System.Label.BP_Merge_Error_for_Claims1;
            }
            else if(acc1Type=='SAP' && acc2Type=='SAP' && claims1>0){
                return System.Label.BP_Merge_Error_for_Claims;
            }
           
            update new Account(
            Id = recordId,
            BP_Account_Winning_ID__c = wininingId,
            BP_Override_the_Customer_Number__c = overrideCustNoFlag
        );
		
            return 'success';
        }
        catch(exception e){            
            return e.getMessage();
        }
    }
    
    public class AccountdetailsWrapper{      
        @AuraEnabled public String priaccountName{get;set;} 
        @AuraEnabled public String secaccountName{get;set;}   
        @AuraEnabled public String priaccountPowerCervId{get;set;} 
        @AuraEnabled public String secaccountPowerCervId{get;set;} 
        @AuraEnabled public String updatePowercervid{get;set;}         
        @AuraEnabled public Boolean userHasAccess{get;set;} 
        @AuraEnabled public String errorMessage{get;set;}   
    }

    public class DuplicateAccountsWrapper{      
        @AuraEnabled public List<Account> dupAccounts{get;set;}         
        @AuraEnabled public String Message{get;set;}           
        @AuraEnabled public Integer listCount{get;set;}           
    }   
}