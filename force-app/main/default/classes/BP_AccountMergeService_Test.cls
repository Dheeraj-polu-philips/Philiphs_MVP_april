/******************************************************************************
* @Author  : Naresh Chenikkayala
* @Date : 12/14/2023 
* @Project: Oral Health care
* @Description  : Test class of  BP_AccountMergeService class which checks the Potential Duplicate Accounts.
********************************************************************************/
@isTest
public with sharing class BP_AccountMergeService_Test { 
    @isTest
    static void verifyAccountMergeServiceMethods() {
        
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName', 'LastName', pf.Id);
        insert ohcDACHUser;        
        system.runAs(ohcDACHUser)
        {
            Test.startTest();
            Account acc= new Account(            
                name= 'TestFirstName1' , BillingPostalCode='97297' , BP_is_OHC_Account__c=true ,
                BillingCountry='Germany' , BillingCity = 'Minipolis',
                BillingCountryCode='DE' , BP_Market__c='DACH' , BP_PowerCerv_Account_Id__c = '9111110000',
                BP_ZoomRecommendationLadder__c='No interest',                                                        
                RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business_Account').getRecordTypeId()
            );
            insert acc;
            
            Account acc1= new Account(            
                name= 'TestFirstName1' , BillingPostalCode='97297' , BP_is_OHC_Account__c=true , BillingCountry='Germany' ,BillingCity = 'Minipolis', 
                BillingCountryCode='DE' , BP_Market__c='DACH' , BP_PowerCerv_Account_Id__c = '9111115673',                                                        
                RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business_Account').getRecordTypeId()
            );
            insert acc1;
            
            BP_AccountMergeService.getDuplicateAccounts(acc.id,'Account');
            BP_AccountMergeService.checkUserAccess(acc.id);
            BP_AccountMergeService.getAccountDetails(acc.id, acc1.id, true);
            BP_AccountMergeService.upsertAccountDetails(acc.id, acc1.id, true);
            Test.stopTest();
        }
    }
}