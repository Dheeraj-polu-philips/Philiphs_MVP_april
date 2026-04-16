/*===================================================================================
* Class :          	BP_CopyOldPowerCervId_Batch_Test 
* Author :          Srijan Saurya
* Version :         1.0
* Description :     This is a batch Test class for BP_CopyOldPowerCervId_Batch
* Created Date :    05-September-2021
* Iteration :       1
* Date Modified             Modified By             Description of the update
==================================================================================*/
@istest 
public class BP_CopyOldPowerCervId_Batch_Test {
    @istest static void testMethodForBatch(){
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName', 'LastName', pf.Id);
        insert ohcDACHUser;        
        system.runAs(ohcDACHUser)
        {
            Id accRecTyp = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business_Account').getRecordTypeId();
            Account acc = new Account();
            acc.RecordTypeID=accRecTyp;
            acc.Name = 'BName';	
            acc.BP_Market__c = 'NAM';
            acc.BP_is_OHC_Account__c = true;
            acc.BillingCountry = 'United States';
            acc.BillingPostalCode = '90407-6383';
            acc.BillingCity = 'Minipolis';
            insert acc;
            
            Account acc1 = [Select Id, BP_PowerCerv_Account_Id__c, Old_BP_PowerCerv_Account_Id__c, BP_is_OHC_Account__c From Account Where BP_is_OHC_Account__c = true Limit 1];
            acc1.Old_BP_PowerCerv_Account_Id__c = acc1.BP_PowerCerv_Account_Id__c;
            update acc1;
            
            Test.startTest();
            BP_CopyOldPowerCervId_Batch bch = new BP_CopyOldPowerCervId_Batch();
            DataBase.executeBatch(bch);        
            Test.stopTest();
        }
        
    }
    
}