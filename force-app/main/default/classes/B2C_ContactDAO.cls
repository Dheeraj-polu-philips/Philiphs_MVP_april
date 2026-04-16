/**
@Classname :       B2C_ContactDAO
@Description :     This class is written to perform query/DML operation on Contact Object.
@Author:           Anurag Singh
@Last Modified:    05/28/2014
**/

public with sharing class B2C_ContactDAO {
    
    /**
    @Description: Queries the  Contact where Account Id  Matches on the Contact Object
    @param: AccountId
    @Return:      Contact 
    **/
    public static Contact getcontactRecord(Id AccountId) {
        Contact  contactRecord = new Contact();
        try {
            contactRecord = [SELECT Id,Name,Email FROM Contact 
                where accountId =: AccountId limit 1];
        }Catch(Exception e){
          //  catcherror(e);
        }
        return contactRecord ;
    }
      /**
    @Description: Queries the   all Contacts on the Contact Object
    @param:List of Accounts
    @Return:      List of Contacts
    **/
   
    public static List<Contact> getpersonContactLst(List<Account> personAccountLst) {
        List<Contact> personContactLst= new List<Contact>();
        try {
            /* Missing SR : Snehal Raut : 04-12-19 : Added 50k query limit to below query */
            personContactLst= [SELECT Id,Name,Email,accountId  FROM Contact 
                where accountId =: personAccountLst limit 50000];
        }Catch(Exception e){
           // catcherror(e);
        }
        return personContactLst;
    }
    
     /**
    @Description: Queries Contact record based on the account Id
    @param: Account
    @Return:Contact
    **/
    
    public static Contact getpersonContact(Account personAccountId) {
        Contact personContact= new Contact();
        try {
            personContact= [SELECT Id,Name,Email,accountId  FROM Contact 
                where accountId =: personAccountId.Id];
        }Catch(Exception e){
           // catcherror(e);
        }
        return personContact;
    }
    


     /**
    @Description: Queries Contact record based on the account Id
    @param: Account ID
    @Return:Contact
    **/
    
    public static Contact getpersonContactInfo(Id personAccountId) {
   // system.debug('***B2C_ContactDAO.getpersonContactInfo : personAccountId :'+personAccountId );
     Contact personContact;
        try {
      if(personAccountId != null){
        personContact= [SELECT Id,Name,Email,accountId  FROM Contact 
                where accountId =: personAccountId LIMIT 1];
      }
        }Catch(Exception e){
          //  catcherror(e);
        }
        return personContact;
    
    }
    //Method for Error logging in Error_Log__c object //Code added by Rohit as part of Enhancement.
  /*  public static Void catcherror(exception e)
    {
        Error_Log__c errLogRec = new Error_Log__c(Source__c = 'CaseDAO class Error', Message_Body__c = 'Errors List', Error_Status__c = 'New', Error_Description__c = e.getMessage()+' '+e.getStackTraceString());
        insert errLogRec; 
    } */
    }