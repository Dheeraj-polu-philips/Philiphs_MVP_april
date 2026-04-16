@isTest(seeAllData=false)
public class B2C_BSH_DetailControllerTest {

    @isTest
    public static void checkASC()
    {
        
        B2C_ASC_List__c asc1 = new B2C_ASC_List__c();
        asc1.Name='Test1';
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
        B2C_ASC_List__c asc11 = new B2C_ASC_List__c();
        asc11.Name='Test11';
        asc11.Branch__c='TestBranch'; 
        asc11.Region__c='TestRegion';
        asc11.ASC_Email__c = 'tst@getnada.com';
        asc11.ASC_Name__c = 'service';
        asc11.CSC_Email__c='tst@getnada.com';
        asc11.CSC_Email_1__c='tst@getnada.com';
        asc11.CSC_Email_2__c='tst@getnada.com';
        asc11.RCCM_Email__c='tst@getnada.com';
        asc11.BSH_Email__c='tst@getnada.com';
        List<B2C_ASC_List__c> ascList=B2C_BSH_DetailController.getASC();
        
        ascList[0].Branch__c='TestBranch1';
        B2C_BSH_DetailController.updateACSrec(ascList);
        B2C_BSH_DetailController.deleteASC(asc1);
        B2C_BSH_DetailController.createACSrec(asc11);
    }
    
    
    
}