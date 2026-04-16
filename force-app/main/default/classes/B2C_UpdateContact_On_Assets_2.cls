/*===================================================================================
* Class       :  B2C_UpdateContact_On_Assets_2
* Author       : Abhinaba Poddar
* Version       : 1.0
*Description      : US1116617 - Created this class to fix the display of Pending Return/Pending Swap assets of Person Accounts in Classic version of Salesforce
* Created Date     : 04-February-2021
* Iteration :       1.0
==================================================================================*/
global class B2C_UpdateContact_On_Assets_2 implements Database.Batchable<sObject>,Database.Stateful
{
    Map<Id, Id> AccountContactMap = new Map<Id, Id>();
	List<Error_Log__c> errLogLst = new List<Error_Log__c>();
    Error_Log__c errLogRec = null;
	
    global List<Asset> start(Database.BatchableContext BC) 
    {  
        //This code will prepare the list of assets to be updated
		Id accRecTyp = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
		List<Asset> AssetLst = new List<Asset>();
        List<Contact> ContactLst = new List<Contact>();
        List<ID> AccountIdLst = new List<ID>();
        Set<ID> AccountIdSet = new Set<ID>();
        
        if(System.Label.B2C_Asset_CreatedDate == 'None'){
           AssetLst = [Select Id, AccountId, ContactId From Asset Where Account.RecordTypeId =:accRecTyp and (ContactId = '' or ContactId = null) and (Status = 'Pending Swap' or Auxillary_Status__c = 'Pending Swap' or Auxillary_Status__c = 'Pending Return' or Status = 'Pending Return' or Auxillary_Status__c = '' or Status = '') LIMIT 40000];
     	   for(Asset a:AssetLst){
                AccountIdLst.add(a.AccountId);
            }
            AccountIdSet = new Set<ID>(AccountIdLst);
        }
        else{
			AssetLst = [Select Id, AccountId, ContactId From Asset Where Account.RecordTypeId =:accRecTyp and (ContactId = '' or ContactId = null) and (Status = 'Pending Swap' or Auxillary_Status__c = 'Pending Swap' or Auxillary_Status__c = 'Pending Return' or Status = 'Pending Return' or Auxillary_Status__c = '' or Status = '') AND CreatedDate > :Date.valueOf(System.Label.B2C_Asset_CreatedDate)];            
        }
        
        if(System.Label.B2C_Asset_CreatedDate == 'None'){
           //ContactLst = [Select Id, AccountId From Contact Where AccountId IN (Select AccountId From Asset Where Account.RecordTypeId =:accRecTyp and (ContactId = '' or ContactId = null) and (Status = 'Pending Swap' or Auxillary_Status__c = 'Pending Swap' or Auxillary_Status__c = 'Pending Return' or Status = 'Pending Return' or Auxillary_Status__c = '' or Status = ''))];
           ContactLst = [Select Id, AccountId From Contact Where AccountId IN :AccountIdSet LIMIT 10000];
        }
        else{
			ContactLst = [Select Id, AccountId From Contact Where AccountId IN (Select AccountId From Asset Where Account.RecordTypeId =:accRecTyp and (ContactId = '' or ContactId = null) and (Status = 'Pending Swap' or Auxillary_Status__c = 'Pending Swap' or Auxillary_Status__c = 'Pending Return' or Status = 'Pending Return' or Auxillary_Status__c = '' or Status = '') AND CreatedDate > :Date.valueOf(System.Label.B2C_Asset_CreatedDate))];            
        }
        
        for(Contact c: ContactLst){
			try{
				AccountContactMap.put(c.AccountId, c.Id);
			}
            catch(Exception e){
				errLogRec = new Error_Log__c(Source__c = 'ACG', Message_Body__c = 'Map Creation Error:'+e.getMessage(), Error_Status__c = 'New', Error_Description__c = String.valueOf(e), Interface_Field_1__c = c.AccountId, Interface_Field_2__c = c.Id);
                errLogLst.add(errLogRec);
			}
        }
            
        return AssetLst;
    }  
     
    //Execute method 
    global void execute(Database.BatchableContext BC, List<Asset> scope) 
    {	
        List<Asset> assetLstUpd = new List<Asset>();
        if(scope.size()>0 && !scope.IsEmpty())
        {
            for (Asset a: scope)
            {
				try{
					a.ContactId = AccountContactMap.get(a.AccountId);
					assetLstUpd.add(a);
				}
				catch(Exception e){
					errLogRec = new Error_Log__c(Source__c = 'ACG', Message_Body__c = 'Asset Update Error:'+e.getMessage(), Error_Status__c = 'New', Error_Description__c = String.valueOf(e), Internal_ID__c = a.Id, Interface_Field_1__c = a.AccountId, Interface_Field_2__c = a.ContactId);
					errLogLst.add(errLogRec);
				}
            }
            
            update assetLstUpd;
			if (errLogLst !=null)
			{   if(errLogLst.size()>0)
				{
					insert errLogLst;
				}
			}
		}	
    }   
    
    //Finish method  
    global void finish(Database.BatchableContext BC) 
    {
        
    }
}