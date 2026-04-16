/**
@Classname :       B2C_SendSMSServiceTest
@Description :     This test class is written to cover B2C_SendSMSOpenMarketService.
@Author:           Shirin Chhabriya
@Last Modified:    05/08/2015
**/

@isTest(SeeAllData=true)
public class B2C_SendSMSOpenMarketServiceTest{
    
    /**
    @Description: Test Method for method smsSMS.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void sendSMSOpenMarketTest() {
        
        String recipient = '+31616311424';
        String Message = 'Hi Test Message';
        
        test.startTest();
            
            try {
                B2C_SendSMSOpenMarketService.SendSMSOpenMarket(recipient , Message);
            } catch (System.TypeException ex) {
                system.debug('SendSMS Failed'+ ex);
            }
        test.stopTest();
    }
    //--- Added for test code coverage of class B2C_SendSMSOpenMarketServiceForWorkOrder
    @isTest
    public static void test_SendSMSMethod()
    {
        List<Case> csList1 = new List<Case>();
        List<Case> csList2 = new List<Case>();
        
        Account acc=new Account();
        acc.RecordTypeId =[select id, name from recordType where sObjectType = 'Account' AND Name='Business Account'].id;
        acc.Name='SMS Account';
        insert acc;
        
        Contact con = new Contact();
        con.LastName='SMS LastName';
        con.AccountId =acc.Id;
        insert con;
        
        Case cs = new Case();
        cs.Subject ='SMS Subject';
        cs.Description='Case Description';
        cs.AccountId=acc.Id;
        cs.ContactId=con.Id;
        insert cs;
        csList1.add(cs);
        
        Case cs1 = new Case();
        cs1.Subject='SMS Subject 2';
        cs1.Description='Case Description 2';
        cs1.AccountId=acc.Id;
        cs1.ContactId=con.Id;
        insert cs1;
        csList2.add(cs1);
        
        Case cs3 = new Case();
        cs3.Subject='SMS Subject 3';
        cs3.Description='Case Description 3';
        cs3.AccountId=acc.Id;
       
        insert cs3;
        
        B2C_SMSConfigTable__c csSetting = new B2C_SMSConfigTable__c();
        csSetting.Name='TestCS';
        csSetting.Change_Field__c='Work_Order_Status__c';
        csSetting.Change_Value__c='431 - Approved AR';
        csSetting.Country__c='BR';
        csSetting.Language__c='Portuguese (Brazil)';
        csSetting.Priority__c=1;
        csSetting.Template__c='B2C_Approved_AR_BR';
        insert csSetting;
        
        B2C_SmsMergeFields__c merg1 = new B2C_SmsMergeFields__c();
        merg1.Name='Merg1 Asset';
        merg1.Field_Name__c ='AssetId';
        merg1.Object_Name__c='Asset';
        insert merg1;
        
        B2C_SmsMergeFields__c merg2 = new B2C_SmsMergeFields__c();
        merg2.Name='Merg1 Exchange_By_Model__r';
        merg2.Field_Name__c ='Exchange_By_Model__r';
        merg2.Object_Name__c='Exchange_By_Model__r';
        insert merg2;
        
        B2C_SmsMergeFields__c merg3 = new B2C_SmsMergeFields__c();
        merg3.Name='Merg1 Product__r';
        merg3.Field_Name__c ='Product__r';
        merg3.Object_Name__c='Product__r';
        insert merg3;
            
            
        Test.startTest();
        B2C_SendSMSWorkOrderService.processSMSCases(csList1,csList2);
        B2C_SendSMSOpenMarketServiceForWorkOrder.sendSMSCaseDetails(cs1.ID,'B2C_Approved_AR_BR','9518508349',con.Id);
        B2C_SendSMSOpenMarketServiceForWorkOrder.sendSMSCaseDetails(cs3.ID,'B2C_Approved_AR_BR','+919518508349',con.Id);
        Test.stopTest();
        
    }
}