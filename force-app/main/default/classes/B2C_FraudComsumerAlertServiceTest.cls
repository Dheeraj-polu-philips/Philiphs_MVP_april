/**
@Classname :       B2C_CrossObjectReferenceServiceTest
@Description :     This test class is written to cover B2C_CrossObjectReferenceServiceTest. 
@Author:           Anurag Singh
@Last Modified:    12/05/2014
**/

@isTest(SeeAllData=false)
public class B2C_FraudComsumerAlertServiceTest {
    
    /**
    @Description: Coverage method to B2C_FraudComsumerAlertService.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void FraudComsumerAlertServiceTest() {
        Profile p = [SELECT Id FROM Profile WHERE Name='Support Agent']; 
        User SupportAgentUser = new User(Alias = 'standt', Email='standarduser@testorg.com', 
        EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
        LocaleSidKey='en_US', ProfileId = p.Id, 
        TimeZoneSidKey='America/Los_Angeles', UserName='SupportAgentuser@testorg.com');
        System.runAs(SupportAgentUser) {
        Account personAccount = new Account();
        List<Case> caseToInsertList = new List<Case>();
        List<task> TaskstoInsertList = new list<Task>();
        personAccount = B2C_TestDataUtility.getPersonAccount();
        personAccount.Language__c='English';
        personAccount.IsfraudConsumer__c=True;
        
        try {
            insert personAccount;
        }catch(DmlException dmle) {
             system.debug('Account Insert Failed ' + dmle);
        }
        
      caseToInsertList =B2C_TestDataUtility.getLanguageCaseData(personAccount);
        Asset ass= new Asset();
        ass.name='Test asset';
        ass.accountid=personAccount.id;
        ass.SerialNumber= '12345';
        ass.Contract_Number__c = '5463746534';
        insert ass;
          Case c1= new Case();
        c1.Accountid= personAccount.id;  
        c1.Origin = 'Phone';
        c1.Status = 'New';
        c1.Assetid= ass.id;
        c1.Work_Order_No__c = '1234';
        c1.Work_Order_Status_Consumer__c = 'Order is created';
        insert c1; 
        
        Case c2= new Case();
        c2.Accountid= personAccount.id;  
        c2.Origin = 'Phone';
        c2.Status = 'New';
        c2.Assetid= ass.id;
        //insert c2;
      test.startTest();
        try {
            insert caseToInsertList;
        }catch(DmlException dmle) {
             system.debug('Case List Insert Failed ' + dmle);
        }
     test.stopTest();
        
      
        
         List<Case> resultCaseList = new list<Case>();
         resultCaseList =[Select id,IsfraudConsumer__c,Status,Escalation_Type__c,language__c from case where id=: caseToInsertList ];
          for(integer i=0;i<resultCaseList.size();i++) {
            System.assertequals(resultCaseList[i].IsfraudConsumer__c,personAccount.IsfraudConsumer__c);
            System.assertequals(resultCaseList[i].Status,'Escalated');
            System.assertequals(resultCaseList[i].Escalation_Type__c,'Fraud Consumer');
            
        }      
       }      
     }
}