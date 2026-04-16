/**
@Classname :       B2C_CheckOpenActivityOnCaseServiceTest
@Description :     This test class is written to cover B2C_CheckOpenActivityOnCaseService. 
@Author:           Anurag Singh
@Last Modified:    07/21/2014
**/

@isTest(SeeAllData=false)
 public class B2C_CheckOpenActivityOnCaseServiceTest {
    
    /**
@Description: Coverage method to B2C_CheckOpenActivityOnCaseService.
@Param :      Void.
@Return:      Void.
**/
    static TestMethod void CheckOpenActivityOnCaseServiceTest() {
        Account personAccount = new Account();
        List<Case> caseToInsertList = new List<Case>();
        List<task> TaskstoInsertList = new list<Task>();
        personAccount = B2C_TestDataUtility.getPersonAccount();
        
        insert personAccount;
        caseToInsertList = B2C_TestDataUtility.getCaseData(personAccount.ID, personAccount.PersonEmail );
        insert caseToInsertList;
        TaskstoInsertList =  B2C_TestDataUtility.getTaskData(caseToInsertList);
        insert TaskstoInsertList;
        test.startTest();
        for(integer i=0;i<caseToInsertList.size();i++) {
            caseToInsertList[i].status='Closed';
        }
        try {
            Update caseToInsertList;
        } catch(DmlException dmle) {
            system.debug('Insert Failed ' + dmle);
        }
        
        // B2C_CheckOpenActivityOnCaseService.checkOpenActivity(caseToInsertList);
        test.stopTest();
    }
    
    @isTest
    static void updateNPSSCoreAccMethodTest() {
        Test.startTest();
        B2C_NPS_Metadata__mdt npsData = new B2C_NPS_Metadata__mdt(DeveloperName='NPS',Label='NPS',B2C_Detractors__c='0,1,2,3,4,5,6',B2C_Promotors__c='9,10');
        Id standardProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User'].Id;
        List<User> usrList = new List<User>();
        for(Integer i = 0; i < 2; i++) {
            User usr = new User(
                FirstName = 'Test',
                LastName = 'Demodemotestrand'+(i+7),
                Email = 'demotestrand'+(i+7)+'@example.com',
                Username = 'demotestrand'+(i+7)+'@example.com',
                Alias = 'usradt'+(i+2),
                ProfileId = standardProfileId,
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                TimeZoneSidKey = 'America/Los_Angeles'
            );
            usrList.add(usr);
        }
        insert usrList;
        List<Account> accList = new List<Account>();
        for(Integer i = 0; i < 2; i++) {
            System.debug('usrList-->'+usrList[i].Id);
            Account acc = new Account(
                Name = 'Demo case acc' + (i+1),
                OwnerId = usrList[i].Id // Set the owner of the Account
            );
            accList.add(acc);
        }
        insert accList;
        
        List<Case> csLst = new List<Case>();
        for(Integer i = 0; i < 8; i++) {
            Case cs = new Case();
            cs.Subject = 'Demo case' + (i+1);
            if(i<4){
                cs.AccountId = accList[0].Id;
            }else{
                cs.AccountId = accList[1].Id;
            }
            csLst.add(cs);
        }
        insert csLst;
        for(Integer i = 0; i < csLst.size(); i++) {
            if(i<2){
                csLst[i].B2C_Survey_Agent_Owner__c = usrList[0].Id;
                csLst[i].B2C_NPS_Score__c = 9;
            }else if(i==3){
                csLst[i].B2C_Survey_Agent_Owner__c = usrList[0].Id;
                csLst[i].B2C_NPS_Score__c = 5;
            }else if(i==4){
                csLst[i].B2C_NPS_Score__c = 2;
                csLst[i].B2C_Survey_Agent_Owner__c = usrList[0].Id;
            }
            else if(i==5){
                csLst[i].B2C_NPS_Score__c = 7;
                csLst[i].B2C_Survey_Agent_Owner__c = usrList[0].Id;
            }else if(i==6){
                csLst[i].B2C_NPS_Score__c = 7;
                csLst[i].B2C_Survey_Agent_Owner__c = usrList[0].Id;
            }else{
                csLst[i].B2C_NPS_Score__c = 10;
                csLst[i].B2C_Survey_Agent_Owner__c = usrList[1].Id;
            }
        }
        update csLst;
        Test.stopTest();
    }
   


}