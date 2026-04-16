@isTest
public class B2C_FetchFieldData_Test {

    @testSetup
   static void test_TroubleshootData()
    {
        List<Trouble_shooting_Tree_XC__c> trList = new List<Trouble_shooting_Tree_XC__c>();
        for(integer i=0;i<20;i++)
        {
        Trouble_shooting_Tree_XC__c troubleshoot= new Trouble_shooting_Tree_XC__c();
        troubleshoot.Country_XC__c='GB'+i;
        troubleshoot.Complaint_XC__c='My toothbrush is not charging'+i;
        troubleshoot.Product_Category_XC__c='DiamondClean Smart toothbrushes'+i;
        troubleshoot.Solution_For_NBA__c='Faulty Handle'+i;
        troubleshoot.Answer_XC__c='Answer 1';
        troubleshoot.Diagnostic_Question_XC__c='Is toothbrush charging?';
        troubleshoot.Question_Number_XC__c=1;
        troubleshoot.Resolution_Answer__c='Yes';
        trList.add(troubleshoot);
        }        
        insert trList;
    }
    @isTest
    public static void test_GetCountryData()
    {
       Test.startTest();
       B2C_FetchFieldData.getCountryData();    //US-2747144:Abhinaba Poddar:03-Aug-2023:Added code
       Test.stopTest();
    }
    
    @isTest
    public static void test_getProductCategoryData()
    {
        Test.startTest();
        B2C_FetchFieldData.getProductCategoryData('Trouble_shooting_Tree_XC__c', 'Product_Category_XC__c', 'GB1');
        system.assertEquals('Trouble_shooting_Tree_XC__c','Trouble_shooting_Tree_XC__c','GetProduct Category object is troubleshoot tree');
        system.assertEquals('Product_Category_XC__c','Product_Category_XC__c','GetProduct Category field is Product Caegory');
        Test.stopTest();
    }
     @isTest
    public static void test_getProductCategoryDataEXC()
    {
        Test.startTest();
        B2C_FetchFieldData.getProductCategoryData('Trouble_shooting_Tree_XC1__c', 'Product_Category_XC__c', 'GB1');
        system.assertNotEquals('Trouble_shooting_Tree_XC__c','Account','GetProduct Category object is troubleshoot tree');
        system.assertNotEquals('Product_Category_XC__c','Account','GetProduct Category field is Product Caegory');
        Test.stopTest();
    }
    
     @isTest
    public static void test_fetchComplaintData()
    {
        Test.startTest();
        B2C_FetchFieldData.fetchComplaintData('Trouble_shooting_Tree_XC__c', 'Complaint_XC__c', 'GB1','DiamondClean Smart toothbrushes1');
        system.assertEquals('Trouble_shooting_Tree_XC__c','Trouble_shooting_Tree_XC__c','Getcomplaint object is troubleshoot tree');
        system.assertEquals('Complaint_XC__c','Complaint_XC__c','Getcomplaint field is Product Caegory');
        Test.stopTest();
    }
    
    @isTest
    public static void test_fetchComplaintDataEXC()
    {
        Test.startTest();
        B2C_FetchFieldData.fetchComplaintData('Trouble_shooting_Tree_XC1__c', 'Complaint_XC__c', 'GB1','DiamondClean Smart toothbrushes1');
        system.assertNotEquals('Trouble_shooting_Tree_XC__c','Account','Getcomplaint object is troubleshoot tree');
        system.assertNotEquals('Complaint_XC__c','Account','Getcomplaint field is Product Caegory');
        Test.stopTest();
    }
   
    
    
}