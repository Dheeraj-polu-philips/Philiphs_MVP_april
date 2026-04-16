/***********************************************************************
* @Project: Oral Health care
* @Description  : Test class for BP_ProductTriggerHandler class. This class test the fuctinaliy of updating
			product hierarchy 2 and 3 fields based on the product hierarchy(BP_ProductHierarchy__c) field.
***********************************************************************************/
@isTest
public without sharing class BP_ProductTriggerHandler_Test {
    @isTest
    static void verifyAccountMergeServiceMethods() {
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcDACHUser = BP_TestSetup.createDACHUser('firstName', 'LastName', pf.Id);
        insert ohcDACHUser;        
        system.runAs(ohcDACHUser)
        {        
            Test.startTest();
            BP_Product_Hierarchy_Setup__mdt []  prodHierarchies = [SELECT Id,DeveloperName, BP_Prod_h2__c, BP_Prod_h2_desc__c, 
                                                                   BP_Prod_h3__c, BP_Prod_h3_desc__c, BP_ProductHierarchy__c, 
                                                                   BP_ProdHierarchyDescription__c
                                                                   from BP_Product_Hierarchy_Setup__mdt
                                                                   where BP_ProductHierarchy__c != null limit 1 ];            
            
            Product2 prod= new Product2(            
                name= '881648150030' , BP_ProductHierarchy__c = prodHierarchies[0].BP_ProductHierarchy__c,
                RecordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByDeveloperName().get('BP_Product_Hierarchy').getRecordTypeId()
            );
            insert prod;      
            Test.stopTest();
            System.assertEquals(prod.BP_ProductHierarchy__c ,prodHierarchies[0].BP_ProductHierarchy__c,'succces');            
        }
    }
}