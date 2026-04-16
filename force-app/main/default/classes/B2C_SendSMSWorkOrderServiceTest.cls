/**
@Classname :       B2C_SendSMSWorkOrderServiceTest
@Description :     This test class is written to cover B2C_SendSMSWorkOrderService.
@Author:           Shirin Chhabriya
@Last Modified:    05/08/2015
**/

@isTest(SeeAllData=false)
public class B2C_SendSMSWorkOrderServiceTest{
    
    /**
    @Description: Test Method for method processSMSCases.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void sendSMSWorkOrderTest() {
        
       //Account accountRecordObject = new Account();
       Contact contactRecordObject = new Contact();
       Task taskRecordObject = new Task();
       
         List<Case> newCaseRecordList = new List<Case>();
       List<Case> oldCaseRecordList = new List<Case>();
        String recipient = '';
        String Message = '';
        String template='B2C_Order_is_created';
        
            //accountRecordObject=B2C_TestDataUtility.upadteSMSAccount_Lan_Con_Match();
            account accountRecordObject=new account();
            accountRecordObject.firstname='Shirin';
            accountRecordObject.lastname='Chhabriya';
            accountRecordObject.personemail='test@wipro.com';
            accountRecordObject.PersonMobilePhone='+918446017977';
            accountRecordObject.Language__c='English';
            accountRecordObject.PersonOtherCountryCode='IN';
            upsert accountRecordObject;
            
            contactRecordObject=B2C_TestDataUtility.upadteSMSContact();
            insert contactRecordObject;
            
            //cusRecord =B2C_TestDataUtility.insertSMSCustomsetting();
            B2C_SMSConfigTable__c cusRecord = new B2C_SMSConfigTable__c();
            cusRecord.Change_Field__c='Work_Order_Status__c';
            cusRecord.Change_Value__c='113 – New jobsheet';
            cusRecord.Country__c='IN';
            cusRecord.Language__c='*';
            cusRecord.Priority__c=1;
            cusRecord.Template__c='B2C_Order_is_created';
            cusRecord.Name='SMS001';
            insert cusRecord;
        
            
            newCaseRecordList=B2C_TestDataUtility.insertSMSCase(accountRecordObject,contactRecordObject);
            insert newCaseRecordList;
                 
        test.startTest();
            
            
        
            oldCaseRecordList=B2C_TestDataUtility.updateSMSCase(accountRecordObject,newCaseRecordList[0]);
            update oldCaseRecordList;
            system.debug('the values of the new updated case is'+oldCaseRecordList[0].status);
            taskRecordObject =B2C_TestDataUtility.insertSMSTask(oldCaseRecordList[0],contactRecordObject);
            insert taskRecordObject;
            
            B2C_SendSMSWorkOrderService.processSMSCases(oldCaseRecordList,newCaseRecordList);
            B2C_SendSMSOpenMarketServiceForWorkOrder.sendSMSCaseDetails(oldCaseRecordList[0].id,template,recipient,contactRecordObject.id);
            
             
        
        test.stopTest();
 
    }
    
    
    static TestMethod void sendSMSWorkOrderTest1() {
        
       Account accountRecordObject = new Account();
       Contact contactRecordObject = new Contact();
       Task taskRecordObject = new Task();
       B2C_SMSConfigTable__c cusRecord = new B2C_SMSConfigTable__c();
        List<Case> newCaseRecordList = new List<Case>();
       List<Case> oldCaseRecordList = new List<Case>();
        String recipient = '';
        String Message = '';
        String template='B2C_Order_is_created';
        
            
        accountRecordObject.firstname='Shirin';
        accountRecordObject.lastname='Chhabriya';
        accountRecordObject.personemail='test@wipro.com';
        accountRecordObject.PersonMobilePhone='+918446017977';
        accountRecordObject.Language__c='English';
        accountRecordObject.PersonOtherCountryCode='IN';
        
            upsert accountRecordObject;
            contactRecordObject=B2C_TestDataUtility.upadteSMSContact();
            insert contactRecordObject;
            cusRecord =B2C_TestDataUtility.insertSMSCustomsetting();
        insert cusRecord;
            
            newCaseRecordList=B2C_TestDataUtility.insertSMSCase(accountRecordObject,contactRecordObject);
            insert newCaseRecordList;
                 
        test.startTest();
            
            
        
            oldCaseRecordList=B2C_TestDataUtility.updateSMSCase(accountRecordObject,newCaseRecordList[0]);
            update oldCaseRecordList;
            system.debug('the values of the new updated case is'+oldCaseRecordList[0].status);
            taskRecordObject =B2C_TestDataUtility.insertSMSTask(oldCaseRecordList[0],contactRecordObject);
            insert taskRecordObject;
            
            B2C_SendSMSWorkOrderService.processSMSCases(oldCaseRecordList,newCaseRecordList);
            B2C_SendSMSOpenMarketServiceForWorkOrder.sendSMSCaseDetails(oldCaseRecordList[0].id,template,recipient,contactRecordObject.id);
            
            
        
        test.stopTest();
 
    }
    @isTest
    static void sendSMSWorkOrderTest2() {
        
       Account accountRecordObject = new Account();
       Contact contactRecordObject = new Contact();
       Task taskRecordObject = new Task();
       B2C_SMSConfigTable__c cusRecord = new B2C_SMSConfigTable__c();
        List<Case> newCaseRecordList = new List<Case>();
       List<Case> oldCaseRecordList = new List<Case>();
        String recipient = '';
        String Message = '';
        String template='B2C_Order_is_created';
        
            
        accountRecordObject.firstname='Shirin';
        accountRecordObject.lastname='Chhabriya';
        accountRecordObject.personemail='test@wipro.com';
        accountRecordObject.PersonMobilePhone='+918446017977';
        accountRecordObject.Language__c='English';
        accountRecordObject.PersonOtherCountryCode='IN';
        
            upsert accountRecordObject;
            contactRecordObject=B2C_TestDataUtility.upadteSMSContact();
            insert contactRecordObject;
             system.assertequals(contactRecordObject.LastName,'Shirin','Contact Matched');
            cusRecord =B2C_TestDataUtility.insertSMSCustomsetting();
        insert cusRecord;
            
            newCaseRecordList=B2C_TestDataUtility.insertSMSCase(accountRecordObject,contactRecordObject);
            insert newCaseRecordList;
                 
        test.startTest();
            
            
        
            oldCaseRecordList=B2C_TestDataUtility.updateSMSCase(accountRecordObject,newCaseRecordList[0]);
            update oldCaseRecordList;
            system.debug('the values of the new updated case is'+oldCaseRecordList[0].status);
            taskRecordObject =B2C_TestDataUtility.insertSMSTask(oldCaseRecordList[0],contactRecordObject);
            insert taskRecordObject;
            
            B2C_SendSMSWorkOrderService.processSMSCases(oldCaseRecordList,newCaseRecordList);
            B2C_SendSMSOpenMarketServiceForWorkOrder.sendSMSCaseDetails(oldCaseRecordList[0].id,template,recipient,contactRecordObject.id);
            
            
        
        test.stopTest();
 
    }
    //Newly Added Method on 23-10-19 
    @isTest
     static void sendSMSWorkOrderTest_New() {
        
       //Account accountRecordObject = new Account();
       Contact contactRecordObject = new Contact();
       Task taskRecordObject = new Task();
       
         List<Case> newCaseRecordList = new List<Case>();
       List<Case> oldCaseRecordList = new List<Case>();
        String recipient = '';
        String Message = '';
        String template='B2C_Order_is_created';
        
            //accountRecordObject=B2C_TestDataUtility.upadteSMSAccount_Lan_Con_Match();
            account accountRecordObject=new account();
            accountRecordObject.firstname='Shirin';
            accountRecordObject.lastname='Chhabriya';
            accountRecordObject.personemail='test@wipro.com';
            accountRecordObject.PersonMobilePhone='+918446017977';
            accountRecordObject.Language__c='';
            accountRecordObject.PersonOtherCountryCode='IN';
            upsert accountRecordObject;
            
            contactRecordObject=B2C_TestDataUtility.upadteSMSContact();
            insert contactRecordObject;
            Contact conObj = [Select id, LastName from Contact where LastName = 'Shirin'];
               system.assertequals(conObj.LastName, 'Shirin' , 'Contact matched');
            
            //cusRecord =B2C_TestDataUtility.insertSMSCustomsetting();
            B2C_SMSConfigTable__c cusRecord = new B2C_SMSConfigTable__c();
            cusRecord.Change_Field__c='Work_Order_Status__c';
            cusRecord.Change_Value__c='113 – New jobsheet';
            cusRecord.Country__c='IN';
            cusRecord.Language__c='*';
            cusRecord.Priority__c=1;
            cusRecord.Template__c='B2C_Order_is_created';
            cusRecord.Name='SMS001';
            insert cusRecord;
        
           
            
            newCaseRecordList=B2C_TestDataUtility.insertSMSCase(accountRecordObject,contactRecordObject);
            insert newCaseRecordList;
                 
            test.startTest();
            oldCaseRecordList=B2C_TestDataUtility.updateSMSCase(accountRecordObject,newCaseRecordList[0]);
            update oldCaseRecordList;
            system.debug('the values of the new updated case is'+oldCaseRecordList[0].status);
            taskRecordObject =B2C_TestDataUtility.insertSMSTask(oldCaseRecordList[0],contactRecordObject);
            insert taskRecordObject;
            
            B2C_SendSMSWorkOrderService.processSMSCases(oldCaseRecordList,newCaseRecordList);
            B2C_SendSMSOpenMarketServiceForWorkOrder.sendSMSCaseDetails(oldCaseRecordList[0].id,template,recipient,contactRecordObject.id);
            
             
        
        test.stopTest();
 
    }
    
}