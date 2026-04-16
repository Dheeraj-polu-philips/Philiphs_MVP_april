/**
@Classname :       B2C_InvokeOutboundTaskTest
@Description :     This test class is written to cover B2C_InvokeOutboundTask. 
@Author:           Karan Arora    
@Last Modified:    27/10/2016

@ Modification Log =======================================
@Modification Description :   Added logic to  cover code for cases closed more than 30 days before.
@Author:         Anjali Shukla
@Last Modified:  24/03/2017
**/


@isTest(SeeAllData=false)

public class B2C_InvokeOutboundTaskTest{

    static TestMethod void invokeAfterInsert() {
        
        List<Case> caseToInsertList = new List<Case>();
            Product2 p1 = new Product2(Name='58PFL9956H/12',ProductCode='58PFL9956H/12');
        Insert p1;
       // Creating the account for testing
        account a1 = new account(Name = 'test'); 
        //a1.RecordTypeId = B2C_AccountDAO.getPersonAccountRecordType().Id;
        Insert a1;
       // Creating the Contact w/email
        contact con = new contact(lastname ='testing', firstname = 'testcontact',email='testingit@gmail.com', accountid = a1.Id);
        Insert con;
        
        RecordType rt = [Select Id from RecordType Where Name = :'Products'];
        case cs2 = new Case(Account = a1, Contact = con, Status = 'Closed', Origin = 'Web',   Subject = 'testing for apex class',recordTypeId = rt.Id, 
                         Description = 'this needs to be a long description', No_Info_Account__c = true, Product__c = p1.id, Case_Domain__c='CARE',
            B2C_Case_Issue__c = 'Sustainability',Case_Reason__c='Recycling queries',Case_Action_Resolution__c='Referral', Case_Type__c='Philips Brand');
            Insert cs2;

        List<sObject> ps = Test.loadData(Product2.sObjectType,'testProduct');
        
        List<Case> caseList = new List<Case>();
        caseList.add(cs2);
        List<sObject> ls = caseList;
        
        Case c = (Case)ls[0]; 
        test.startTest();
        //Sending an email for case closed more than 30 days before
        EmailMessage emsg = New EmailMessage(FromAddress ='dsacks@control4.com.dev', ToAddress= 'testingit@gmail.com', Subject = 'Testing Apex trigger',
                                              TextBody = 'this is the message of the email', Incoming = true, ParentId = c.Id); 
            Insert emsg;
        
        //Sending an email for case closed less than 30 days before
        EmailMessage emess = New EmailMessage(FromAddress ='dsacks@control4.com.dev', ToAddress= 'testingit@gmail.com', Subject = 'Testing Apex trigger',
                                              TextBody = 'this his the message of the email', Incoming = true, ParentId = cs2.Id);
            Insert emess;

        
        test.stopTest();
        
    }
    
     static TestMethod void invokeAfterInsertwithTasks() {
        
        List<Case> caseToInsertList = new List<Case>();
        // Creating the account for testing
        account a1 = new account(LastName = 'test'); 
        a1.RecordTypeId = B2C_AccountDAO.getPersonAccountRecordType().Id;
        Insert a1;
        RecordType rt = [Select Id from RecordType Where Name = :'Products'];
        case cs2 = new Case(Account = a1, Status = 'Open', Origin = 'Email',   Subject = 'testing for apex class',recordTypeId = rt.Id, 
                         Description = 'this needs to be a long description', No_Info_Account__c = true,  Case_Reason__c = 'Inquiry');
            Insert cs2;

        List<sObject> ps = Test.loadData(Product2.sObjectType,'testProduct');

        List<Case> caseList = new List<Case>();
        caseList.add(cs2);
        List<sObject> ls = caseList;
        Case c = (Case)ls[0]; 
        test.startTest();
        Task tsk = new Task();
        tsk.Type = 'Email Inbound';
        insert tsk;
        EmailMessage emsg = New EmailMessage(FromAddress ='dsacks@control4.com.dev', ToAddress= 'testingit@gmail.com', Subject = 'Testing Apex trigger',
                                              TextBody = 'this is the message of the email',  ParentId = c.Id,Incoming=true, activityId = tsk.Id); 
            Insert emsg;
        
        EmailMessage emsg1 = New EmailMessage(FromAddress ='dsacks@control4.com.dev', ToAddress= 'testingit@gmail.com', Subject = 'Testing Apex trigger',
                                              TextBody = 'this is the message of the email',  ParentId = c.Id,Incoming=false,ReplyToEmailMessageId = emsg.Id,activityId = tsk.Id); 
            Insert emsg1;
        

        
        test.stopTest();
        
    }

}