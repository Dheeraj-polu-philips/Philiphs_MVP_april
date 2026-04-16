/**
@Classname :       B2C_OneContact_AccountDAO 
@Description :     This class is written to perform query/DML operation on Account Object.
@Author:           Anurag Singh
@Last Modified:    03/03/2015
**/

/** Modification Log ===================================================================================================
   Date                       Author                           Modification description 
04 July 2019        Rahul Gupta			 US-295738 - SR Number Issue/Adding LIMIT in SOQLs	
**/
public with sharing class B2C_OneContact_AccountDAO {

    /**
    @Description:Query on Accounts for Chat based on email.
    @Param: (String,String)
    @return:List of Accounts
    **/
   
    public static list<account> getAccountI3serach(String InteractionType,String searchParam) {
        List<Account> Accounts= new List<Account>();
        //  as a part of US 2585336 PIL : Technical Debt - List has no rows we commented all the separate try catch block and added a single try catch block all together
        try {
            //Removed InteractionType!=null && InteractionType!='' as a part of US 2585336 PIL : Technical Debt - List has no rows 
            If(InteractionType=='call') {
                Accounts=[SELECT Id,Name,PersonHomePhone,PersonOtherPhone,PersonMobilePhone,IsDeleted FROM Account 
                          WHERE  PersonOtherPhone=:searchParam OR PersonHomePhone=: searchParam OR  PersonMobilePhone =: searchParam LIMIT 50000];
                
            }
            //Removed InteractionType!=null && InteractionType!='' as a part of US 2585336 PIL : Technical Debt - List has no rows 
            Else If( InteractionType=='chat') {
                //US-295738 - SR Number Issue/Adding LIMIT in SOQLs
                Accounts=[SELECT Id,Name,PersonHomePhone,PersonOtherPhone,PersonMobilePhone,PersonEmail,Other_Email__c,IsDeleted FROM Account 
                          WHERE  Other_Email__c=:searchParam OR PersonEmail=: searchParam LIMIT 50000];
                
            }
        }
        Catch(Exception qexp){
            system.debug('exception-->' + qexp);
        }
        return Accounts;
    }
    
    
    /**
    @Description:Inserts a list PersonAccounts
    @param:List of Accounts
    @return:List of Accounts
    **/
   
    public static List<Account>insertPersonAccountList(List<Account> accountsToInsertList) {
        try {
            if(accountsToInsertList!= null && !accountsToInsertList.Isempty()  )
            {
                insert accountsToInsertList;
            } 
        }catch(DmlException dmle) {
            system.debug('Insert Failed ' + dmle);
        }
        return accountsToInsertList;
    }
    
    /**
    @Description:Updates  a list of Accounts
    @param:List of Accounts
    @return:List of Accounts
    **/
   
    public static List<Account>updateAccountList(List<Account> accountsToUpdateList) {
        try {
            if(accountsToUpdateList!= null && !accountsToUpdateList.Isempty()  )
            {
                update accountsToUpdateList;
            } 
        }catch(DmlException dmle) {
            system.debug('Insert Failed ' + dmle);
        }
        return accountsToUpdateList;
    }

}