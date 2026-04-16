/**
@Classname   :  B2C_GDPR_BatchDeleteAccountWithNoCases    
@Description :  Class created as part of US-459157 to delete account details where no cases are linked
@Author      :  Rahul Gupta
@Date        :  14-Oct-2019
**/
global class B2C_GDPR_BatchDeleteAccountWithNoCases implements Schedulable, Database.Batchable<sObject>, Database.stateful {
    
    public integer successCount = 0;
    public integer failCount = 0;
    global Database.QueryLocator start(Database.BatchableContext bc) {  
        
        // collect the batches of records or objects to be passed to execute 
        List<list<SObject>> dnDAccounts = new List<List<SObject>>();
        //Bypass Do Not Delete Accounts
        dnDAccounts=[FIND 'Do Not Delete' IN NAME FIELDS RETURNING Account(Name,Id)];
        List<Account> soslAccRsult = ((List<Account>)dnDAccounts[0]); 
        List<Id> DnDIds = new List<Id>();
        for(Account acc : soslAccRsult){
            DnDIds.add(acc.Id);
        }
        //Bypass accoutns created by Philips Product Tester Program Site Guest User
        User ptpSiteUser = [SELECT Id FROM User WHERE Name = :'Philips Product Tester Program Site Guest User'];
        String ptpSiteUserId = ptpSiteUser.Id;
        Datetime currentDate = Datetime.Now();
        Datetime newDate = currentDate.addHours(-72);
        //With bypassing accounts with cases and service contracts
        String query = 'SELECT Id FROM Account where Id NOT IN (SELECT AccountId FROM Case) AND Id NOT IN (SELECT AccountId FROM ServiceContract) AND DO_NOT_DELETE__c = False AND Program_Code__c = null AND SRC_Lead_Converted_Account__c = False AND  CreatedDate <:newDate AND Id NOT IN :DnDIds AND (isPersonAccount=True OR (isPersonAccount = False AND Type =null)) AND createdById != :ptpSiteUserId ';
        system.debug('Query:'+query);
        return Database.getQueryLocator(query);
    }
    
    //batch class execute method
    global void execute(Database.BatchableContext bc, List<Account> records){
        // process each batch of records
        List<Id> accountIdsList = new List<Id>();
        for(Account acc : records)
        {
            accountIdsList.add(acc.Id);
        }
        //To bypass accounts with Service Roles and Zuora Billing Account related accounts
        List<Account> accountToDeleteFilter1 = [Select Id From Account Where Id IN :accountIdsList AND Id NOT IN (SELECT Person_Account__c FROM Service_Role__c)  AND Id NOT IN (SELECT Zuora__Account__c FROM Zuora__CustomerAccount__c)];
        system.debug('records in execute method to deletefilter1:'+accountToDeleteFilter1 );
        //To bypass Accouts for community/portal users
        List<Id> accountIdsList2 = new List<Id>();
        for(Account acc : accountToDeleteFilter1)
        {
            accountIdsList2.add(acc.Id);
        }
        List<Contact> contactList = [SELECT Id,AccountId FROM Contact WHERE AccountId IN :accountIdsList2];
        Map<Id,Id> conAccMap = new Map<Id,Id>();
        for(Contact con : contactList){
            conAccMap.put(con.Id,con.AccountId);
        }
        List<User>userList = [Select Id,ContactId From User WHERE ContactId IN :conAccMap.keySet()];
        for(User usr : userList){
            if(conAccMap.containsKey(usr.contactId)){
                conAccMap.remove(usr.contactId);
            }
        }
        //Accounts without contact and without PTR for PPT
        List<Account> accountToDeletewoContact = [Select Id From Account Where Id IN :accountIdsList2 AND Id NOT IN (SELECT AccountId From Contact) AND Id NOT IN (SELECT Person_Account__c From Product_Test_Registration__c)];
        system.debug('records in execute method to deletefilter1:'+accountToDeleteFilter1 );
        List<Account> accountToDelete = [Select Id From Account Where Id In :conAccMap.values()];
        accountToDelete.addAll(accountToDeletewoContact);
        system.debug('records in execute method to delete:'+accountToDeleteFilter1 );
        if(accountToDelete.size()>0 && !accountToDelete.IsEmpty() && accountToDelete != null)
        {
            try{
                List<Error_Log__c> errorLogList = new List<Error_Log__c>();
                Database.DeleteResult[] ds  = Database.delete(accountToDelete , false); //allows partial success
                for(Integer i=0;i<ds.size();i++)
                {
                    database.DeleteResult d = ds.get(i);
                    System.debug('d value '+d.isSuccess());
                    if(d.isSuccess() ){
                        System.debug('before Success '+successCount);
                        successCount++;
                        System.debug('after Success '+successCount);
                    }
                    else{
                        System.debug('before Fail '+failCount);
                        failCount++;
                        System.debug('after Fail'+failCount);
                        //Create Error Log for Failed User Update
                        Error_Log__c errLog = new Error_Log__c();
                        errLog.Error_Status__c = 'New';
                        errLog.External_System__c = 'N/A';
                        errLog.Internal_ID__c = accountToDelete.get(i).Id;
                        //errLog.Message_Body__c = d.getErrors();
                        for (Database.Error e : d.getErrors()){  
                            errLog.Message_Body__c = errLog.Message_Body__c + ', '+e.getMessage()+' '+d.getId();
                        }
                        errLog.Type_of_Error__c = 'Data';
                        errLog.Error_Description__c= System.Label.GDPR_Account_ERRDESC;
                        String fullRecordURL = URL.getOrgDomainUrl().toExternalForm() + '/' + accountToDelete.get(i).Id;
                        system.debug('URL is'+fullRecordURL );
                        errLog.Link__c='<a href="'+fullRecordURL +'">Click Here</a>';
                        errorLogList.add(errLog);
                    }
                }
                if(errorLogList.size()>0)
                    insert errorLogList;
            }
            catch(Exception e){
                system.debug('Account Deletion Failed with exception: '+e);
            }
        }
    }    
    
    //Batch Scheduler Execute Method
    global void execute(SchedulableContext SC)
    {
        B2C_GDPR_BatchDeleteAccountWithNoCases batchInstance = new B2C_GDPR_BatchDeleteAccountWithNoCases();
        database.executebatch(batchInstance,100);
    }
    
    global void finish(Database.BatchableContext bc){
        // store success count and failure count       
        System.debug('SuccessCount is '+successCount);
        System.debug('FailCount is '+failCount);
        GDPR_Data_Retention_Details__c batchDetails = new GDPR_Data_Retention_Details__c();
        batchDetails.Object_Name__c = 'Account';
        batchDetails.Success_Count__c = successCount;
        batchDetails.Failure_Count__c = failCount;
        batchDetails.Batch_Execution_Date__c = System.Today();
        insert batchDetails ;
    }    
}