/**
@Classname :       B2C_AccountDAO
@Description :     This class is written to perform query/DML operation on Account Object.
@Author:           Anurag Singh
@Last Modified:    08/14/2015

* Modification Log ===================================================================================================
Date                       Author                           Modification description 
14 March 2016      Vishnu Dewarkonda     Userstory US181999, For updating the Account billing address to Service role address
04 July 2019        Rahul Gupta          US-295738 - SR Number Issue/Adding Null check
**/

public without sharing class B2C_AccountDAO {
    
    /**
@Description: Queries the  PersonAccount Recordtype on the account Object
@Return:      RecordType(Person Account)
**/
    public static RecordType  getPersonAccountRecordType() {
        RecordType   personAccountRecordType= new RecordType();
        try {
            personAccountRecordType = [SELECT Id,Name,SobjectType 
                                       FROM RecordType WHERE SobjectType = 'account' AND Name = 'Person Account' limit 1];
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return personAccountRecordType;
    }
    
    /**
@Description: Queries the   all Accounts on the account Object
@param:       set of string
@Return:       List of Accounts
**/
    
    public static List<Account> getpersonAccountLst(set<String> caseEmailIdSet) {
        List<Account> personAccountLst= new List<Account>();
        
        try {
            if((!caseEmailIdSet.Isempty()) &&  (caseEmailIdSet != null))
            {
                //US-295738 - SR Number Issue/Adding In parameter and LIMIT in SOQL
                personAccountLst= [SELECT Id,PersonOtherStreet,PersonOtherCountryCode,PersonOtherPostalCode,PersonOtherCity,PersonOtherState,
                                   PersonOtherCountry,PersonOtherPhone,PersonHomePhone,
                                   PersonEmail,FirstName,LastName,PersonEmailBouncedDate,Language__c,
                                   PersonEmailBouncedReason,PersonContactId,RecordTypeId FROM Account where PersonEmail IN:caseEmailIdSet LIMIT 50000];
            }
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return personAccountLst;
    }
    
    
    /**
@Description:Inserts one PersonAccount
@return:Account
**/
    
    public static Account insertPersonAccount(B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation, Account PersonAccount) {
        List<B2C_WorkOrderClass.WorkOrderWrapperObject> WorkOrderClassList = new List<B2C_WorkOrderClass.WorkOrderWrapperObject>();
        try {
            if(PersonAccount != null)
            {
                system.debug(loggingLevel.ERROR,'--inside B2C_AccountDAO.insertPersonAccount--');
                insert PersonAccount;
            } 
        }catch(DmlException dmle) {
            system.debug('Insert Failed ' + dmle);
            WorkOrderClassList.add(WorkOrderInformation);
            if(WorkOrderClassList != null){
            system.debug('List is-->'+WorkOrderClassList);
            	B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,String.valueOf(dmle));
            }
        }
        return PersonAccount;
    }
    
    
    /**
@Description:Inserts a list PersonAccounts
@param:List of Accounts
@return:List of Accounts
**/
    
    public static List<Account>insertPersonAccountLst(B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation, List<Account> accountsToInsertLst) {
        List<B2C_WorkOrderClass.WorkOrderWrapperObject> WorkOrderClassList = new List<B2C_WorkOrderClass.WorkOrderWrapperObject>();
        try {
            if((!accountsToInsertLst.Isempty()) && (accountsToInsertLst != null ))
            {
                insert accountsToInsertLst;
            } 
        }catch(DmlException dmle) {
            system.debug('Insert Failed ' + dmle);
            WC_ErrorLoggerClass.createErrorLog('WCMS','B2C_AccountDAO insertPersonAccountLst',dmle.getMessage()+'WorkOrderInformation : '+WorkOrderInformation+' Account Information : '+accountsToInsertLst,dmle,'',null,'Person Account Create');//added by VInod WCMS
            WorkOrderClassList.add(WorkOrderInformation);
            system.debug('List is-->'+WorkOrderClassList);
            //US 3176078 Vedha PIL : Prod Errors- Investigate and Fix
            if(WorkOrderClassList != null){
            	B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,String.valueOf(dmle));
            }
        }
        return accountsToInsertLst;
    }
    
    
    /**
@Description : query on Account object to get the Contact ID
@param: Account Id
@return:List of Accounts
**/
    
    public static Account getAccountRecord(Id accountId) {
        Account accountRecord;
        
        try {
            if(accountId != null)
            {
                accountRecord = [Select PersonContactId,PersonOtherCountryCode,UUID__c,personEmail from Account where Id = :accountId];
            } 
        }catch(DmlException dmle) {
            system.debug('Retrieval Failed ' + dmle);
        }
        return accountRecord ;
    }
    
    
    /**
@Description:updates a list PersonAccounts
@param:List of Accounts
@return:void
**/
    
    public static void updatePersonAccountLst(B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation, list<Account> accountsToUpdateLst) {
        List<B2C_WorkOrderClass.WorkOrderWrapperObject> WorkOrderClassList = new List<B2C_WorkOrderClass.WorkOrderWrapperObject>();        
        try {
            if((!accountsToUpdateLst.Isempty()) && (accountsToUpdateLst != null))
            {
                system.debug('DEBUGTEXT' + accountsToUpdateLst);
                update accountsToUpdateLst;
            } 
        }catch(DmlException dmle) {
            system.debug('Update Failed ' + dmle);
            WorkOrderClassList.add(WorkOrderInformation);
            if(WorkOrderClassList != null){
            system.debug('List is-->'+WorkOrderClassList);
            B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,String.valueOf(dmle));
            }
       }
    }
    
    
    /**
@Description: Queries the   all Accounts on the account Object
@param:       set of account Id's
@Return:       List of Accounts
**/
    
    public static List<Account> getcaseAccountLst(set<Id> caseAccountId) {
        /*do not edit query being used in multiple classes create new if required*/
        List<Account> personAccountLst= new List<Account>();
        
        try {
            if((!caseAccountId.Isempty()) && (caseAccountId != null))
            {
                personAccountLst= [SELECT Id,PersonOtherStreet,PersonOtherCountryCode,PersonOtherPostalCode,PersonOtherCity,PersonOtherState,
                                   PersonOtherCountry,PersonOtherPhone,PersonHomePhone,
                                   PersonEmail,FirstName,LastName,PersonEmailBouncedDate,Language__c,IsFraudConsumer__c,
                                   PersonEmailBouncedReason,PersonContactId,RecordTypeId FROM Account where Id in:caseAccountId limit 5000];
            }
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return personAccountLst;
    }
    
    /**
@Description: Queries list of Accounts for B2C_CrossObjectReferenceService class.
@Return: Account List
@Author: Jairaj Jadhav
Last Modified Date: 29th Jan 2015
**/
    public static List<Account> getAccList(list<Id> listAccID)
    {
        List<Account> accList = new List<Account>();
        try
        {
            accList = [SELECT Id, PersonEmail,FirstName,LastName,PersonOtherCountryCode,PersonContactId,RecordTypeId,Permission_Granted__c FROM Account where Id in: listAccID];
        }
        catch(QueryException ex)
        {
            system.debug('Query Failed ' + ex);
        }
        return accList;
    }
    
    
    public static List<Account> getUUIDAccountList(String UUIDJainrain){
        List<Account> accountUUIDList= new List<Account>();
        
        try {
            if(UUIDJainrain != null)
            {
                accountUUIDList= [Select Id, name, PersonOtherCountryCode,PersonContactId,  UUID__c from Account where UUID__c= :UUIDJainrain];
            }
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return accountUUIDList;
    }
    
    
    /**
@Description: Queries the   all Accounts on the account Object as per string
@param:       query string
@Return:       List of Accounts
**/
    public static List<Account> getPersonAccountList(String query) {
        List<Account> personAccountLst= new List<Account>();
        try {
            personAccountLst=Database.Query(query);
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return personAccountLst;
    } 
    
    public static Account getWorkShopInfo(Id accountID){
        Account workShopInfo = new Account();
        
        try {
            if(accountID!= null)
            {
                workShopInfo = [SELECT Claimer_Id__c,PersonOtherCountryCode,House_Number__c,Id,Type FROM Account where Id= :accountID];
            }
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return workShopInfo;
    }
    //US158676:modified code to add search on Account based on FLE/FLP/FLH key  
    public static Account getpersonAccountInfo(string searchParam1,string searchParam2,string searchParam3,Boolean isPersonAccount,string searchParam4,string searchParam5) {
        List<Account>PersonAccountInfo = new List<Account>();
        
        try {
            String[] specialCharList;
            string str1='';
            string str2='';
            string str3='';
            string str4='';
            string str5='';
            
            //specialCharList = Label.B2C_Send_SMS_Message_Special_Character.split(',');	//BUG-2602848:Abhinaba Poddar:Commented this code to fix the issue
            if(searchParam1!= null && searchParam1!= '')
            {
                str1 = searchParam1.deleteWhitespace();
            }
            if(searchParam2!= null && searchParam2!= '')
            {
                str2 = searchParam2.deleteWhitespace();
            }
            if(searchParam3!= null && searchParam3!= '')
            {
                str3 = searchParam3.deleteWhitespace();
            }
            if(searchParam4!= null && searchParam4!= '')
            {
                str4 = searchParam4.deleteWhitespace();
                //BUG-2602848:Abhinaba Poddar:Commented below code to fix the issue:START
                /*for(string loopVar : specialCharList) {
str4 = str4.replace(loopVar,'');
}
str4 = str4.replace(' ','');*/
                //BUG-2602848:Abhinaba Poddar:Commented below code to fix the issue:END
            }
            
            if(searchParam5!= null && searchParam5!= '') {
                str5 = searchParam5.deleteWhitespace();
                //BUG-2602848:Abhinaba Poddar:Commented below code to fix the issue:START
                /*for(string loopVar : specialCharList) {
str5 = str5.replace(loopVar,'');
}
str5= str5.replace(' ','');*/
                //BUG-2602848:Abhinaba Poddar:Commented below code to fix the issue:END
            }
            string fle = str1+str2+str3;
            string flp = str1+str2+str4;
            string flh = str1+str2+str5;
            String fleString = fle.trim();
            String flpString = flp.trim();
            String flhString = flh.trim();
            
            if ((searchParam2!=null && searchParam3!=null && isPersonAccount) || (searchParam2!=null && searchParam4!=null && isPersonAccount) || (searchParam2!=null && searchParam5!=null && isPersonAccount)) {
                if(str3 != '') {
                    PersonAccountInfo= [SELECT Account.billingcountrycode,Account.FirstName,Account.LastName,PersonOtherPhone,Account.PersonEmail,recordTypeId,Id,Type,Language__c,Permission_Granted__c,Salutation,BillingStreet,PersonOtherStreet,BillingPostalCode,PersonOtherPostalCode,BillingCity,PersonOtherCity,BillingCountry,PersonOtherCountry,BillingState,PersonOtherState,PersonOtherCountryCode,phone,Other_Email__c,Fax,PersonMobilePhone,Tax_Number__c,
                                        ShippingStreet,ShippingCity,ShippingState,ShippingCountry,ShippingPostalCode,Shipping_Street__c,Shipping_House_Number__c,Home_Street__c,Home_House_Number__c, PersonHomePhone,PersonContactId,CheckContact__c,Billing_House_Number__c,Billing_Street__c
                                        FROM Account where Account.FLE_Key__c = :fleString  limit 1];
                }
                if (str4 != '' && PersonAccountInfo.IsEmpty()) {
                    PersonAccountInfo= [SELECT Account.billingcountrycode,Account.FirstName,Account.LastName,PersonOtherPhone,Account.PersonEmail,recordTypeId,Id,Type,Language__c,Permission_Granted__c,Salutation,BillingStreet,PersonOtherStreet,BillingPostalCode,PersonOtherPostalCode,BillingCity,PersonOtherCity,BillingCountry,PersonOtherCountry,BillingState,PersonOtherState,PersonOtherCountryCode,phone,Other_Email__c,Fax,PersonMobilePhone,Tax_Number__c,
                                        ShippingStreet,ShippingCity,ShippingState,ShippingCountry,ShippingPostalCode,Shipping_Street__c,Shipping_House_Number__c,Home_Street__c,Home_House_Number__c, PersonHomePhone,PersonContactId,CheckContact__c,Billing_House_Number__c,Billing_Street__c 
                                        FROM Account where Account.FLP_Key__c = :flpString  limit 1];             
                }
                if (str5 != '' && PersonAccountInfo.IsEmpty()) {
                    PersonAccountInfo= [SELECT Account.billingcountrycode,Account.FirstName,Account.LastName,PersonOtherPhone,Account.PersonEmail,recordTypeId,Id,Type,Language__c,Permission_Granted__c,Salutation,BillingStreet,PersonOtherStreet,BillingPostalCode,PersonOtherPostalCode,BillingCity,PersonOtherCity,BillingCountry,PersonOtherCountry,BillingState,PersonOtherState,PersonOtherCountryCode,phone,Other_Email__c,Fax,PersonMobilePhone,Tax_Number__c,
                                        ShippingStreet,ShippingCity,ShippingState,ShippingCountry,ShippingPostalCode,Shipping_Street__c,Shipping_House_Number__c,Home_Street__c,Home_House_Number__c,PersonHomePhone,PersonContactId,CheckContact__c,Billing_House_Number__c,Billing_Street__c 
                                        FROM Account where Account.FLH_Key__c = :flhString  limit 1];
                }                 
            }
            else If(searchParam1!= null && searchParam2!=null && searchParam3!=null && !isPersonAccount) {
                PersonAccountInfo = [SELECT Account.billingcountrycode,Account.FirstName,Account.LastName,PersonOtherPhone,Account.PersonEmail,recordTypeId,Id,Type,Language__c,Permission_Granted__c,Salutation,Name,BillingStreet,PersonOtherStreet,BillingPostalCode,PersonOtherPostalCode,BillingCity,PersonOtherCity,BillingCountry,PersonOtherCountry,BillingState,PersonOtherState,PersonOtherCountryCode,phone,Other_Email__c,Fax,
                                     ShippingStreet,ShippingCity,ShippingState,ShippingCountry,ShippingPostalCode,Shipping_Street__c,Shipping_House_Number__c,Home_Street__c,Home_House_Number__c,CheckContact__c,Billing_House_Number__c,Billing_Street__c, Tax_Number__c
                                     FROM Account where Account.Name= :searchParam1 and Account.BillingCountryCode= :searchParam2 and account.BillingPostalCode=:searchParam3 limit 1];
            }
        }
        catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        if(!PersonAccountInfo.IsEmpty())
            return PersonAccountInfo[0];
        else
            return null;
    }
    
    //added by - Saheli Pal
	public static Account getpersonAccountDuplicateCheck(String mobilePhone, String email, String firstName, String lastName, String homePhone) {

        String query = 'SELECT UUID__c,Account.billingcountrycode,Account.FirstName,Account.LastName,PersonOtherPhone,PersonMobilePhone,Account.PersonEmail,recordTypeId,Id,Type,Language__c,Permission_Granted__c,Salutation,BillingStreet,PersonOtherStreet,BillingPostalCode,PersonOtherPostalCode,BillingCity,PersonOtherCity,BillingCountry,PersonOtherCountry,BillingState,PersonOtherState,PersonOtherCountryCode,phone,Other_Email__c,Fax,Tax_Number__c,ShippingStreet,ShippingCity,ShippingState,ShippingCountry,ShippingPostalCode,Shipping_Street__c,Shipping_House_Number__c,Home_Street__c,Home_House_Number__c,PersonHomePhone,PersonContactId,CheckContact__c,Billing_House_Number__c,Billing_Street__c,CreatedDate FROM Account Where ';
        String phoneSearch = '(PersonMobilePhone = :mobilePhone OR PersonHomePhone=:mobilePhone OR PersonOtherPhone=:mobilePhone)';
        String emailSearch = ' PersonEmail = :email';
        String homePhoneSearch = 'FirstName=:firstName and LastName=:lastName and PersonHomePhone=:homePhone';
        String orderByStr = ' and IsPersonAccount = true order by CreatedDate desc limit 1';
		system.debug('###Mobile : '+mobilePhone+' Email :  '+email+' FirstName : '+firstName+' LastName : '+lastName+' HomePhone : '+homePhone);
        if(email!=null && email!='' && mobilePhone!=null && mobilePhone!=''){
            query+= emailSearch+' AND '+phoneSearch;
        }
        else if (email!=null && email!='') {
            query += emailSearch; 
        }
        else if (mobilePhone!=null && mobilePhone!='') {
            query += phoneSearch;
        }
        else if (firstName!=null && firstName!='' && lastName!=null && lastName!='' && homePhone!=null && homePhone!='') {
            query += homePhoneSearch;
        }
        query += orderByStr;
        system.debug(query);
        List<Account>PersonAccountInfo = new List<Account>();
        try{
             PersonAccountInfo = dataBase.query(query);
        }
        catch(exception ex){
            WC_ErrorLoggerClass.createErrorLog('WCMS','B2C_AccountDAO getpersonAccountDuplicateCheck',ex.getMessage()+'\n'+query,ex,'',null,'Query Error');//added by VInod WCMS
        }
        if (PersonAccountInfo!=null && !PersonAccountInfo.isEmpty()) {
            return PersonAccountInfo[0];
        }
        return null;
    }
    
    public static Account workOrderAccountUpdate(B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation, Account existingAccount) {
        List<B2C_WorkOrderClass.WorkOrderWrapperObject> WorkOrderClassList = new List<B2C_WorkOrderClass.WorkOrderWrapperObject>();      
        try {
            if(existingAccount!= null) {
                system.debug('Updated Account-->'+existingAccount);
                update existingAccount;
                
            } 
            // }catch(DmlException dmle) {
        }catch(Exception dmle) {
            //  system.debug('Update Failed ' + dmle);
            WorkOrderClassList.add(WorkOrderInformation);
            String Errormsg = 'Error on Line Number ' + dmle.getLineNumber() ;
            //    B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,String.valueOf(dmle));
            B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,String.valueOf(dmle) + Errormsg );
            
        }
        return existingAccount;
    }
    
    public static Account workOrderAccountInsert(B2C_WorkOrderClass.WorkOrderWrapperObject WorkOrderInformation, Account newAccount) {
        List<B2C_WorkOrderClass.WorkOrderWrapperObject> WorkOrderClassList = new List<B2C_WorkOrderClass.WorkOrderWrapperObject>();        
        try {
            if(newAccount!= null){
                system.debug('NewAccount' + newAccount);
                Insert newAccount;
                system.debug('NewAccount' + newAccount.Id);
            } 
        }catch(DmlException dmle) {
            system.debug('Insert Failed ' + dmle);
            WC_ErrorLoggerClass.createErrorLog('WCMS','B2C_AccountDAO workOrderAccountInsert',dmle.getMessage(),dmle,'',null,'Account Insert Error');//added by VInod WCMS
            WorkOrderClassList.add(WorkOrderInformation);
            if(WorkOrderInformation != null){
            system.debug('List is-->'+WorkOrderClassList);
            B2C_WorkOrderInformationIterator.WorkOrderIterator(WorkOrderClassList,String.valueOf(dmle));
            }
           }
        return newAccount;
    }     
    
    public static Account getWorkShopAccountInfo(String ClaimerId){
        Account workShopInfo;
        
        try {
            if(ClaimerId!= null)
            {
                /* Missing SR : Snehal Raut : 04-12-19 : Added query limit 50k in below query */
                workShopInfo = [SELECT Claimer_Id__c,House_Number__c,Id,Type,Website FROM Account where Claimer_Id__c= :ClaimerId limit 50000];
            }
        }catch(QueryException ex) {
            system.debug('Query Failed ' + ex);
        }
        return workShopInfo;
    }
    /**@MethodName : getAccountList
@Description: US145019.R3.1:This method is for getting the list of Person Accounts for its associated service class B2C_CrossObjectReferenceService
@Param      : List of Account Ids.
@Return     : List of Accounts.
**/        
    public static List<Account> getAccountForCase(List<id> lstAccountId){
        List<Account> accountList = new List<Account>();
        accountList = [select id,Name,PersonOtherStreet,PersonOtherCity,PersonOtherCountry, 
                       PersonOtherCountryCode, PersonOtherState, PersonOtherStateCode, PersonOtherPostalCode,IsPersonAccount  from account where id in: lstAccountId and IsPersonAccount = True limit 1];
        return accountList;
    }
    
    /**@MethodName : getDealerAccount()
@Description: US145019.R3.1:This method is for getting the list of Person Accounts for its associated service class B2C_FraudComsumerAlertService
@Param      : Set of Account Ids.
@Return     : List of Accounts.
**/        
    public static List<Account> getDealerAccount(Set<id> setAccountId){
        List<Account> accountList = new List<Account>();
        /* Missing SR : Snehal Raut : 04-12-19 : Added query limit 50k in below query*/
        accountList = [select id from account where id in: setAccountId and IsPersonAccount = false and Type = 'Reseller' limit 50000];
        return accountList;
    }
    
    
    /**
@Description : query on Account object to get the Contact ID
@param: Account Id
@return:List of Accounts
**/
    
    public static Account getSmsAccount(Id accountId) {
        Account smsAccount = new Account();
        If(accountId!=null) {
            smsAccount=[Select id,Language__C,PersonMobilePhone,RecordTypeId,PersonOtherCountryCode from Account where id=:accountId limit 1];
        }
        return smsAccount;
    }
    
    /**
@Description : query on Account object to get the list of Account records
@param: Account Id
@return:List of Accounts
@User Story : US181999
**/
    
    public static List<Account> getAccountListAddress(Set<Id> accountId) {
        List<Account> accList = new List<Account>();
        If(accountId!=null) {
            /* Missing SR : Snehal Raut : 04-12-19 : Added query limit 50k in following query  */
            accList = [Select id, Name, BillingCity, BillingCountryCode, BillingStateCode, BillingStreet,BillingPostalCode  from Account where id=:accountId limit 50000];
        }
        return accList;
    }
    
    /**
@Description : query on Program Account object to get the list of program Account records
@param: Account Id
@return:Map of Accounts
@User Story : US217541
**/
    public static Map<Id,Account> getProgramAccountMap(List<Id> accountId) {
        Map<Id,Account> accMap = new Map<Id,Account>();
        If(accountId!=null) {
            accMap = new Map<Id,Account>([SELECT Id, Program_Channel__c FROM Account WHERE Id IN : accountId]);
        }
        return accMap;
    }
    
    /**@MethodName : updateSubscriptionInfo
@Description: US358921.Zuora - List of subscription products on SF Account & Details pages -This method returns list of Product as comma sepearted values on Subscription Object if SPC is Shipping
@Param      : List of Ssubcription Product & Charge Ids.
@Return     : List of Products.
**/             
    @InvocableMethod
    //Method that accepts SPC Ids from Process and executes the de dup and update logic
    
    public static void updateSubscriptionInfo(List<Id> SPIds){
        Id spId =SPIds[0];
        Zuora__Subscription__c sp =[Select Id,List_of_products2__c from Zuora__Subscription__c where Id =: spId];
        sp.List_of_products2__c = null;
        List<Zuora__SubscriptionProductCharge__c> SPClist = new List<Zuora__SubscriptionProductCharge__c>();
        SPClist = [SELECT id,Name,Zuora__Product__r.name from Zuora__SubscriptionProductCharge__c where Zuora__Subscription__r.id=: spId  And Name ='Shipping'];
        
        if(SPClist.size()>0){
            Set <String> product = new Set<String>();
            for(Zuora__SubscriptionProductCharge__c SPCobj :SPClist){
                if(!String.isBlank(SPCobj.Zuora__Product__r.name)){
                    product.add(SPCobj.Zuora__Product__r.name);
                }
            }
            if(!product.isEmpty()){
                for(String prod : product){
                    if(!String.isBlank(sp.List_of_products2__c)){
                        //Concatenation od Product values
                        sp.List_of_products2__c = sp.List_of_products2__c + ',' +prod;
                    }
                    else
                    {
                        sp.List_of_products2__c = prod;
                    }
                }
            }
        }
        try 
        {
            update sp;
        }catch(exception e){
            System.debug('Exception :::' +e.getMessage());
        }
    }
    /**
@MethodName : updateIncomingAccountList
@Description: US450700 - DML Operation Class
@Param      : Account List
@Return     : void
**/ 
    public static void updateIncomingAccountList(list<account> accountList) {
        try{
            
            if(!accountList.isEmpty()){
                Database.SaveResult[] srListIterative = Database.update(accountList,false);
                system.debug('srListIterative  '+ srListIterative);
                
            }
        }catch(exception eCatch){
            system.debug('EXCEPTION OCCURRED in B2C_AccountDAO.updateIncomingAccountList '+ eCatch + '/n Line # '+eCatch.getLineNumber()+'/n MESSAGE ' + eCatch.getMessage() );
        }
    }
    
    /*Missing SR Number : Added logic to populate FLP_Key__c, ,FLE_Key__c, FLH_Key__c fields of account in before trigger 
and deactivated below workflows which was invoking Account trigger twice
1.B2C Populate FLE On Account
2.B2C Populate FLH On Account
3.B2C Populate FLP On Account */
    public static void populateAccountKeys(List<Account> accList,Map<ID,Account> oldaccMap,boolean isInsertEvent) { 
        Id personAccountRecordType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        //Code block for populating FLE, FLP, FLH on insertion.
        if(isInsertEvent==true) {
            for(Account acc:accList) {
                if(acc.RecordTypeId == personAccountRecordType && (acc.FirstName!=''||acc.LastName!=''||acc.PersonEmail!=null||acc.PersonHomePhone!=null||acc.PersonMobilePhone!=null)) {
                    //2809874
                    acc.FLE_Key__c = ((acc.FirstName + acc.LastName + acc.PersonEmail).replace(' ','').trim()).replace('null','');
                    acc.FLP_Key__c = ((acc.FirstName + acc.LastName + acc.PersonMobilePhone).replace(' ','').trim()).replace('null','');
                    acc.FLH_Key__c = ((acc.FirstName + acc.LastName + acc.PersonHomePhone).replace(' ','').trim()).replace('null','');
                } else {
                    acc.FLE_Key__c = ((acc.FirstName + acc.LastName + acc.PersonEmail).replace(' ','').trim()).replace('null','');
                    acc.FLP_Key__c = ((acc.FirstName + acc.LastName + acc.PersonMobilePhone).replace(' ','').trim()).replace('null','');
                    acc.FLH_Key__c = ((acc.FirstName + acc.LastName + acc.PersonHomePhone).replace(' ','').trim()).replace('null','');
                }
            }
        }
        // Code block for populating FLE,FLH,FLP key on Update
        //This below code change has been implemented for Hybris story for PIL Sustain project
        if (isInsertEvent==false) {
            for (Account acc:accList) {
                if (acc.RecordTypeId == personAccountRecordType && oldaccMap!=null && (oldaccMap.get(acc.Id).FirstName!=acc.FirstName) || 
                    (oldaccMap.get(acc.Id).LastName!=acc.LastName) || (oldaccMap.get(acc.Id).PersonEmail!=acc.PersonEmail) ||
                    (oldaccMap.get(acc.Id).PersonMobilePhone!=acc.PersonMobilePhone) || 
                    (oldaccMap.get(acc.Id).PersonHomePhone!=acc.PersonHomePhone)|| (oldaccMap.get(acc.Id).B2B_Sold_to_Cust_ID__c==acc.B2B_Sold_to_Cust_ID__c)) {
                        //2809874
                        acc.FLE_Key__c=((acc.FirstName + acc.LastName + acc.PersonEmail).replace(' ','').trim()).replace('null','');
                        acc.FLP_Key__c=((acc.FirstName + acc.LastName + acc.PersonMobilePhone).replace(' ','').trim()).replace('null','');
                        acc.FLH_Key__c=((acc.FirstName + acc.LastName + acc.PersonHomePhone).replace(' ','').trim()).replace('null','');
                        acc.FLEId_key__c=((acc.FirstName + acc.LastName + acc.PersonEmail + acc.B2B_Sold_to_Cust_ID__c).replace(' ','').trim()).replace('null','');
                    }
                else if (acc.RecordTypeId == personAccountRecordType && acc.FLEId_key__c == null && oldaccMap!=null && (oldaccMap.get(acc.Id).FirstName==acc.FirstName) || 
                         (oldaccMap.get(acc.Id).LastName==acc.LastName) || (oldaccMap.get(acc.Id).PersonEmail==acc.PersonEmail) ||
                         (oldaccMap.get(acc.Id).PersonMobilePhone==acc.PersonMobilePhone) || 
                         (oldaccMap.get(acc.Id).PersonHomePhone==acc.PersonHomePhone)||(oldaccMap.get(acc.Id).B2B_Sold_to_Cust_ID__c==acc.B2B_Sold_to_Cust_ID__c)) {
                             //2809874
                             acc.FLE_Key__c=((acc.FirstName + acc.LastName + acc.PersonEmail).replace(' ','').trim()).replace('null','');
                             acc.FLP_Key__c=((acc.FirstName + acc.LastName + acc.PersonMobilePhone).replace(' ','').trim()).replace('null','');
                             acc.FLH_Key__c=((acc.FirstName + acc.LastName + acc.PersonHomePhone).replace(' ','').trim()).replace('null','');
                             acc.FLEId_key__c=((acc.FirstName + acc.LastName + acc.PersonEmail + acc.B2B_Sold_to_Cust_ID__c).replace(' ','').trim()).replace('null','');
                         }
            }
        }
    }
}