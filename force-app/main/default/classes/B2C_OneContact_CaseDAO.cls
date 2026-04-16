/**
@Classname :       B2C_OneContact_CaseDAO
@Description :     This class is written to perform query/DML operation on Case Object.
@Author:           Anurag Singh
@Last Modified:    02/04/2015
* Date Modified             Modified By             Description of the update
* 01-06-2021                Deepanshu/Srijan        Modified query for the new Genesys implementation which requires an email id instead of Code1 - Deepanshu Soni
**/
public with sharing class B2C_OneContact_CaseDAO {

 /**
    @Description:Query on User Object to get List of system Users 
    @Param: Name(String)
    @return:Set<Id>
    **/
   
    public static set<Id> SystemUserId(List<String>systemUserNameList) {
        List <User> systemUserList =new List<User>();
        Set<Id> systemUserIDSet = new Set<Id>();
        If(systemUserNameList!= null && !systemUserNameList.Isempty()) {
            try {
               /* Missing SR : Snehal Raut : 05-12-19 : Added Query limit 50k */
               systemUserList = [SELECT Id,Name FROM User WHERE Name =:systemUserNameList limit 50000];
            } catch(QueryException qexp) {
              system.debug('Query Failed ' + qexp);
            }
        }
        If(systemUserList!= null && !systemUserList.Isempty()) {
            for(User UserLoopVar:systemUserList) {
                systemUserIDSet.add(UserLoopVar.id);
            }
        
        }
        return systemUserIDSet;
    }
    
    /**
    @Description:Query on Case Object to get latest Open Case 
    @Param: Id(AccoutID)
    @return:case
    
    **/
    // change Return type from Case to List<Case> Under US 2585336 : PIL : Technical Debt - List has no rows
    public static List<case> getLastOpenCaseInfo(Id accountId) {
        // case latestOpenCase=null;
        List<Case>  latestOpenCase = new List<Case>();
        If(accountId!= null) {
            try {
                latestOpenCase= [SELECT Id,AccountID,Status,Ambassador__c,caseNumber,Product__r.Id,Product__r.Category__c,Product__r.Name FROM case WHERE Accountid=:accountId AND  status != 'Closed' ORDER BY createddate DESC NULLS LAST LIMIT 1];
            } catch(Exception exp) {
                catcherror(exp);
            }
        }
        return latestOpenCase;
    }
    
     /**
    @Description:Query on Case Object to get latest Open Case 
    @Param: Id(AccoutID)
    @return:case
    **/
    // change Return type from User to List<User> Under US 2585336 : PIL : Technical Debt - List has no rows
    public static List<user> getAmbassadorAgentInfo(Id UserID) {
        //user AmbassadorAgent=null;
        List<user> AmbassadorAgent = new List<user>();
        If(UserID!= null) {
            try {
                //AmbassadorAgent= [SELECT Id,FederationIdentifier FROM user WHERE id=:UserID Limit 1];
                //Modified query for the new Genesys implementation which requires an email id instead of Code1 - Deepanshu Soni
               
                AmbassadorAgent= [SELECT Id,CallCenterId, FederationIdentifier, email, UPN_Number__c FROM user WHERE id=:UserID Limit 1];
                
            } catch(Exception exp) {
                catcherror(exp);
            }
        }
        return AmbassadorAgent;
    }
    
    /**
    @Description:Query on Case Object  
    @Param: set(Id)
    @return:caseList
    **/
   
    public static List<case> getCaseAccountInfo(set<Id> caseIdSet) {
        List<case> caseInfoList;
        If(caseIdSet!= null && !caseIdSet.Isempty()) {
            try {
               caseInfoList= [select id,AccountId,ContactID, Account.Name,Account.Permission_Granted__c,Account.PersonEmail,Account.other_Email__c from case where Id=:caseIdSet];
            } catch(Exception exp) {
                catcherror(exp);
            }
        }
        return caseInfoList;
    }
 //Common Method for Errorlogging as a part of US 2585336 : PIL : Technical Debt - List has no rows
    public static Void catcherror(exception e)
    {
        Error_Log__c errLogRec = new Error_Log__c(Source__c = 'B2C_OneContact_CaseDAO class Error', Message_Body__c = 'Errors List', Error_Status__c = 'New', Error_Description__c = e.getMessage()+' '+e.getStackTraceString());
        insert errLogRec; 
    }



}