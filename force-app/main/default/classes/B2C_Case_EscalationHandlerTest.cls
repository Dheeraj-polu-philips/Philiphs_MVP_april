@isTest(seeAlldata=false)
public class B2C_Case_EscalationHandlerTest {
	@isTest
    public static void EscalationCheck()
    {
        Case c = B2C_DA_Utility.createcasetype1();

        Case_Escalation__c caseesc = new Case_Escalation__c();
        caseesc.Service_Request_Number__c=c.id;
        caseesc.Escalation_To__c='BSH';
        caseesc.Case_Type__c = 'NCH';
        caseesc.Source_of_Escalation__c='CRDF';
        caseesc.Type_of_Escalation__c='Fresh';
        caseesc.Reason_of_Escalation_by_CC__c='Legal';
        caseesc.Warranty_Status__c='In Warranty';
        caseesc.Description_of_the_Escalation__c='Description';
        List<Case_Escalation__c> caseescList = new List<Case_Escalation__c>();
        caseescList.add(caseesc);
        
        B2C_ASC_List__c asc1 = new B2C_ASC_List__c();
        asc1.Name='Testname';
        asc1.Branch__c='TestBranch'; 
        asc1.Region__c='TestRegion';
        asc1.ASC_Email__c = 'tst@getnada.com';
        asc1.ASC_Name__c = 'service';
        asc1.CSC_Email__c='tst@getnada.com';
        asc1.CSC_Email_1__c='tst@getnada.com';
        asc1.CSC_Email_2__c='tst@getnada.com';
        asc1.RCCM_Email__c='tst@getnada.com';
        asc1.BSH_Email__c='tst@getnada.com';
        insert asc1;
        
        B2C_Case_EscalationHandler.checkCaseDetails(caseescList);
        B2C_Case_EscalationHandler.updateCaseEsc(caseescList);
    }
}