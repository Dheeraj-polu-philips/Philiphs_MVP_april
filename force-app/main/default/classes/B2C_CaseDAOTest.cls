/**
@Classname :       B2C_CaseDAOTest
@Description :     This test class is written to cover insertNewCase(). 
@Author:           Sandip Padekar
@Last Modified:    09/05/2014
**/

@isTest(SeeAllData=false)
public class B2C_CaseDAOTest{
    
    /**
    @Description: Covers insertNewCase methods.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void getCaseRecordTest()
    {
        list<case> caseList = new list<case>();
        B2C_WorkOrderClass.WorkOrderWrapperObject workOrderInformation = new B2C_WorkOrderClass.WorkOrderWrapperObject();
        recordType prodRT = [SELECT Id FROM RecordType WHERE sObjectType='Case' AND Name='Products'];
        for(integer i = 0; i < 5; i++)
        {
            case cs = new case();
            cs.RecordTypeId = prodRT.id;
            cs.Subject = 'new case'+i;
            cs.Origin = 'web';
            caseList.add(cs);
        }
        insert caseList;
        set<id> setCaseID = new set<id>();
        for(case cas: caseList)
        {
            setCaseID.add(cas.id);
        }
        
       
        
        Case newCase = new Case();
        Set<Id> testid = new Set<Id>();
        List<Account> accList = B2C_TestDataUtility.getPersonAccountData();
        set<ID> accIds = new set<ID>();
        for(account acc: accList)
        {
            accIds.add(acc.id);
        }
        
        workOrderInformation = B2C_TestDataUtility.workOrderInfo(workOrderInformation);
        insert newCase;     
        test.startTest();

        B2C_CaseDAO.insertNewCase(workOrderInformation,newCase);
        system.assert(newCase.id != null, 'Case was not created.');
        B2C_CaseDAO.updateCaseList(caseList);
        system.assert(caseList[0].id != null, 'Case was not updated.');
        B2C_CaseDAO.getCaseRecord();
        B2C_CaseDAO.getcasesWithAddressBlank(setCaseID);
        B2C_CaseDAO.UpdateCase(workOrderInformation,newCase);
        system.assert(newCase.id != null, 'Case was not updated.');
        B2C_CaseDAO.webtocaseRecord('jairaj','jairaj.jadhav@wipro.com', 'test');
        B2C_CaseDAO.updateCaseList(caseList);
        system.assert(caseList[0].id != null, 'Case was not updated.');
        B2C_CaseDAO.getcasesCreatedNowList(caseList);
        B2C_CaseDAO.getWorkOrderCase(setCaseID);
        B2C_CaseDAO.webtocaseRecordDlife('jairaj','jairaj.jadhav@wipro.com', 'test');
        B2C_CaseDAO.getWorkOrderexistingCaseInfo(newCase.CaseNumber);
        system.assert(newCase.id != null, 'Case was not queried.');
        B2C_CaseDAO.getWOCaseByExtWONo(newCase.External_Work_Order_Number__c);
        B2C_CaseDAO.GetopenWOAsset(testid, accIds);
        test.stopTest();
    }
}