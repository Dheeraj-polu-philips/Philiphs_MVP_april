global class PersonAccountDelete_Batch implements Schedulable,Database.Batchable<sObject>
{
	global Database.QueryLocator start(Database.BatchableContext BC)
    {
		Date twelveMonthsAgo;
        if(Test.isRunningTest()){
            twelveMonthsAgo = System.today().addMonths(1);
        }
        else{
            twelveMonthsAgo = System.today().addMonths(-12);
        }
        String query = 'SELECT Id, (SELECT Id FROM Assets), (SELECT Id FROM Product_Test_Registrations__r), (SELECT Id, RecordType.Name from Cases), (SELECT Id FROM Zuora__Subscriptions__r), (SELECT Id FROM Zuora__Invoices__r), (SELECT Id FROM Zuora__Refunds__r), (SELECT Id FROM Zuora__R00N40000001kyLcEAI__r) FROM Account WHERE PTP_User__c=True and IsPersonAccount = True and LastModifiedDate < :twelveMonthsAgo';
        return Database.getQueryLocator(query);
	}

	global void execute(Database.BatchableContext BC, List<Account> scope)
    {        
        List<Account> accountsToDelete = new List<Account>();
        map<Id, Case> mapCaseIdCaseToDelete = new map<Id, Case>();
        List<Account> accountstoUpdate = new List<Account>();
        List<Asset> assetToDelete = new List<Asset>();
        List<Product_Test_Registration__c> pTRToDelete = new List<Product_Test_Registration__c>();
        
            for(Account acc: Scope)
            {
                    if(acc.cases != null && acc.cases.Size() > 0)
                    {
                        boolean isAllCasesAreProductTester = true;
                        for(case caseRecord : acc.cases)
                        {
                            if(caseRecord.RecordType.Name != 'Product Tester')
                            {
                                isAllCasesAreProductTester = false;
                            }
                            else
                            {
                                mapCaseIdCaseToDelete.put(caseRecord.Id, caseRecord);
                            }
                        }
                        
                        if(isAllCasesAreProductTester &&
                           (acc.Zuora__Subscriptions__r.isEmpty() || acc.Zuora__Subscriptions__r == null) && 
                           (acc.Zuora__Invoices__r.isEmpty() || acc.Zuora__Invoices__r == null) && 
                           (acc.Zuora__Refunds__r.isEmpty() || acc.Zuora__Refunds__r == null) && 
                           (acc.Zuora__R00N40000001kyLcEAI__r.isEmpty() || acc.Zuora__R00N40000001kyLcEAI__r == null))
                        {
                            for(Case c: acc.cases)
                            {
                                mapCaseIdCaseToDelete.put(c.Id, c);
                            }
                            accountsToDelete.add(acc);
                        }
                        
                    	else
                        {
                            accountstoUpdate.add(acc);
                            if(acc.Product_Test_Registrations__r != null)
                            {
                                pTRToDelete.addAll(acc.Product_Test_Registrations__r);
                            }
                            if(acc.Assets != null)
                            {
                                assetToDelete.addAll(acc.Assets);
                            }
                        }
                    }
                else 
                {
                    if ((acc.Zuora__Subscriptions__r != null && !acc.Zuora__Subscriptions__r.isEmpty()) ||
                        (acc.Zuora__Invoices__r != null && !acc.Zuora__Invoices__r.isEmpty()) ||
                        (acc.Zuora__Refunds__r != null && !acc.Zuora__Refunds__r.isEmpty()) ||
                        (acc.Zuora__R00N40000001kyLcEAI__r != null && !acc.Zuora__R00N40000001kyLcEAI__r.isEmpty())) 
                    {
                        accountsToUpdate.add(acc);
                    } 
                    else
                    {
                        accountsToDelete.add(acc);
                    }
            	}
            }
            
            if(!mapCaseIdCaseToDelete.isEmpty())
            {
                database.Delete(mapCaseIdCaseToDelete.values(),false);
            }
            
            if(!accountsToDelete.isEmpty())
            {
                Database.Delete(accountsToDelete,false);
            }
            
            if(!assetToDelete.isEmpty())
            {
                Database.Delete(assetToDelete,false);
            }
            
            if(!pTRToDelete.isEmpty())
            {
                Database.Delete(pTRToDelete,false);
            }
            
            if(!accountstoUpdate.isEmpty())
            {
                For(Account acc: accountstoUpdate)
                {
                    acc.PTP_User__c = false;
                }
                
                DataBase.Update(accountstoUpdate, false);
            }
    }     
    global void execute(SchedulableContext SC)
    {
        PersonAccountDelete_Batch batch = new PersonAccountDelete_Batch();Database.executeBatch(batch, 200);
    }

    global void finish(Database.BatchableContext BC){
    }
}