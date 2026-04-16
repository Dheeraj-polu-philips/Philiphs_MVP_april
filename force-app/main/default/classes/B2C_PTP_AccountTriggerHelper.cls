public inherited sharing class B2C_PTP_AccountTriggerHelper{
    
      public static void checkDuplicateAccount(list<Account> accountList){
      
         try{
         //variable Declaration
         Set<String> firstNameSet = new Set<String>();
         Set<String> lastNameSet = new Set<String>();
         Set<String> personEmailSet = new Set<String>();
         List<Account>accountQueryList = new List<Account>();
         Map<String,String> key1Map = new Map<String,String>();
         //null Check
         if(accountList!= Null && !accountList.isEmpty()){
             system.debug('accountList is not null>>>>>>>>>' + accountList);
             //loop through the list
             for(Account dupacc:accountList){
                
                 if(dupacc.IsPersonAccount == true){
                 if(dupacc.FirstName != Null && dupacc.FirstName != ''){
                 firstNameSet.add(dupacc.FirstName);}
                 if(dupacc.LastName != Null && dupacc.LastName != ''){
                 lastNameSet.add(dupacc.LastName);}
                 if(dupacc.PersonEmail != Null && dupacc.PersonEmail != ''){
                 personEmailSet.add(dupacc.PersonEmail);}
                 }
            }
         }
         
         try {
            accountQueryList= [SELECT Id,FirstName,LastName,PersonEmail,PersonMobilePhone,PersonHomePhone,Customer_ID__c FROM Account
                             where FirstName IN:firstNameSet AND LastName IN:lastNameSet AND PersonEmail IN:personEmailSet
                                AND IsPersonAccount = true ];
        }
        catch(QueryException ex) {system.debug('Query Failed ' + ex);}   
         //null check   
         system.debug('rahul accountQueryList'+accountQueryList);
         if(accountQueryList!= Null && accountQueryList.size() > 0 && !accountQueryList.isEmpty()){
             system.debug('rahul accountQueryList'+accountQueryList);
             //Populate the Maps with unique key
             for(Account dupacclist:accountQueryList){
                 if(dupacclist.PersonEmail != '' && dupacclist.PersonEmail != null){
                 key1Map.put(dupacclist.FirstName+dupacclist.LastName+dupacclist.PersonEmail,dupacclist.Id);}
             }
         }
         system.debug('key1Map.size' +key1Map.size());
         if(accountList!= Null && !accountList.isEmpty() && key1Map.size() > 0){
             system.debug('accountList'+accountList);
             //Check for duplicates
             Integer i= 0;
             string customerId;
             string sfdcId;
             for(Account dupaccchek :accountList){
                     if(dupaccchek.IsPersonAccount == true && key1Map.containskey(dupaccchek.FirstName+dupaccchek.LastName+dupaccchek.PersonEmail)){
                         trigger.new[i].adderror('DUPLICATE_ACCOUNT  ' + dupaccchek.FirstName + ' ' + dupaccchek.LastName + ' ' + 'already exists as Customer');
                     }
                     i++ ;                    
                  }            
               }
          }
          catch(Exception e){system.debug('!e'+e);}
          
      }
 
 }