@isTest(seealldata=false)
public class B2C_ToastController_CaseEscTest {
	@isTest
    public static void testSetup()
    {
         Id RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        Account wrkshp = B2C_DA_Utility.createaccounttype1();
        insert wrkshp;
        Account pers = B2C_DA_Utility.createaccounttype2();
        insert pers;
        Account Accdata = new Account();
        Accdata.FirstName ='testconname';
        Accdata.LastName='test12er';
        Accdata.ObjectName__c='Account';
        Accdata.Phone='+1234';
        Accdata.PersonEmail='emailtest@testy.com';
        Accdata.RecordTypeId=RecordTypeId;
        insert Accdata;
        
        Account Accdata1 = new Account();
       Accdata1.Name ='Workshop India1';
       Accdata1.Type='Workshop';
       Accdata1.email_address__c='workshop@test.com';
       Accdata1.Phone='754677753';
       insert Accdata1;
        
        Product2 proddata = new Product2();
       proddata.Name='MOTHER_AND_CHILD_CARE_ACCESSORIES_CA';
       proddata.ProductCode='Mother and child care';
       insert proddata;

       Asset assetdata = new Asset();
       assetdata.Name='MOTHER_AND_CHILD_CARE_ACCESSORIES_CA [5/14/2021 3:23 AM]';
       assetdata.AccountId=Accdata.id;
       assetdata.Product2Id=proddata.id;
       insert assetdata;
        
        Case c = new Case();
        c.Workshop__c = wrkshp.id;
        c.Status = 'New';
        c.AccountId = pers.id;
        c.Work_Order_Type__c='Repair';
        c.AssetId=assetdata.id;
        c.Work_Order_Status__c='161 - Order closed';
        insert c;
       
         B2C_ASC_List__c b = new B2C_ASC_List__c();
        b.Name = 'Testname';
        b.ASC_Email__c='test@test.com';
        b.CSC_Email__c='test@test.com';
        b.CSC_Email_1__c='test@test.com';
        b.CSC_Email_2__c='test@test.com';
        b.BSH_Email__c='test@test.com';
        b.RCCM_Email__c='test@test.com';
        b.Branch__c='Test Branch';
        b.Region__c='Test Region';
        b.ASC_Name__c='Testname';
        insert b;
        Case_Escalation__c ce = new Case_Escalation__c();
        ce.Service_Request_Number__c = c.id;
        ce.Case_Type__c = 'Spare Sales';
        ce.Description_of_the_Escalation__c ='desc';
        ce.Source_of_Escalation__c='Chat';
        ce.Escalation_To__c='ASC';
        ce.Reason_of_Escalation_by_CC__c='Legal';
        ce.Warranty_Status__c='In Warranty';
        ce.Type_of_Escalation__c='Fresh';
       insert ce;
        ce.Escalation_To__c='BSH';
        update ce;
        B2C_ToastController_CaseEsc.getRecDetails(ce.id);
       	ce.Status__c='Closed';
       	update ce;
        B2C_ToastController_CaseEsc.getRecDetails(ce.id);
        
}
}