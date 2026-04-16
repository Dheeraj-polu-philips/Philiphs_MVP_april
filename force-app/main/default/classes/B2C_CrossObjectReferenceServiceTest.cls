/**
@Classname :       B2C_CrossObjectReferenceServiceTest
@Description :     This test class is written to cover B2C_CrossObjectReferenceServiceTest. 
@Author:           Anurag Singh
@Last Modified:    12/05/2014
**/

@isTest(SeeAllData=false)
public class B2C_CrossObjectReferenceServiceTest {
    
    /**
    @Description: Coverage method to B2C_CrossObjectReferenceService.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void CrossObjectReferenceServiceTest() {
        Profile p = [SELECT Id FROM Profile WHERE Name='Support Agent']; 
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com', 
        EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
        LocaleSidKey='en_US', ProfileId = p.Id, 
        TimeZoneSidKey='America/Los_Angeles', UserName='SupportAgentuser@testorg.com');
        System.runAs(u) {
        Account personAccount = new Account();
        List<Case> caseToInsertList = new List<Case>();
        List<task> TaskstoInsertList = new list<Task>();
        personAccount = B2C_TestDataUtility.getPersonAccount();
        personAccount.Language__c='English';
        try {
            insert personAccount;
        }catch(DmlException dmle) {
             system.debug('Account Insert Failed ' + dmle);
        }
      
      caseToInsertList =B2C_TestDataUtility.getLanguageCaseData(personAccount);
      

      
         test.startTest();
        try {
            insert caseToInsertList;
        }catch(DmlException dmle) {
             system.debug('Case List Insert Failed ' + dmle);
        }
           test.stopTest();
         List<case> results = [Select language__c from case];
        for(integer i=0;i<results.size();i++) {
            System.assertequals(results[i].language__c,personAccount.Language__c);
        }
        }
    }
    static TestMethod void putAccountAddressInCaseTest() {
        Account personAccount = new Account();
        personAccount = B2C_TestDataUtility.getPersonAccount();
        insert personAccount;
        
        Account businessAccount = new Account();
        businessAccount = B2C_TestDataUtility.getBusinessAccount();
        businessAccount.Type='WorkShop';
        insert businessAccount;
        
        Product2 productDetails = new Product2();
        productDetails = B2C_TestDataUtility.getProduct();
        insert productDetails;
        
        Asset assetDetails = new Asset();
        assetDetails  = B2C_TestDataUtility.getAssetData(personAccount.id, productDetails.id);
        insert assetDetails;
        
        /*
        List<Case> caseToInsertList = new List<Case>();
          Case caseRec = new case();
          caseRec.Workshop__c = businessAccount.id;
          caseRec.accountid=personAccount.id;
          caseRec.Street_Address__c='456';
          caseRec.City__c='Hubli';
          caseRec.Ship_To_Country__c='India';
          caseRec.State__c='Karnataka';
          caseRec.Zip_Code__c='501123';
          caseRec.Work_Order_Type__c= 'Exchange';
          caseRec.Ship_To_Consumer__c=true;
          caseRec.AssetId = assetDetails.id;        
        insert caseRec;
        */
        
        RecordType mSRecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Managed_Services' limit 1];
        list <Case> caseRecordList = new list <case>();
        Case testCase = new Case();
        
        //testCase.accountID=accRec.id;
        testCase.RecordTypeId = mSRecTypID.id;
        testCase.Ship_To_Consumer__c=true;
        //testCase.Name__c= accRec.id;
        testCase.Workshop__c = businessAccount.id;
        testCase.accountid=personAccount.id;
        testCase.Street_Address__c='456';
        testCase.City__c='Hubli';
        testCase.Ship_To_Country__c='India';
        testCase.State__c='Karnataka';
        testCase.Zip_Code__c='501123';
        testCase.Work_Order_Type__c= 'Exchange';
        testCase.Ship_To_Consumer__c=true;
        testCase.AssetId = assetDetails.id;
      
        caseRecordList.add(testCase);                    
        insert caseRecordList;
        
        test.startTest();
        {
         
          testCase.Ship_To_Consumer__c=true;
          B2C_CrossObjectReferenceService.putAccountAddressInCase(caseRecordList);
        }
        test.stopTest();
  }        
}