@isTest
public class B2C_InvokeCAPASafetyFlowTest {
    @IsTest
    static void testInhancedFlow(){
        
        User usr = [Select id from User where id=:userinfo.getUserId()];
        
        System.RunAs(usr){
            
            Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
            Product2 p2 = new product2();
            p2.name='Test';
            p2.Language__c = 'AEN';
            p2.Product_Country__c = 'US';
            p2.IsActive = true;
            insert p2;  
            
            Product2 p3 = new product2();
            p3.name='Test';
            p3.Language__c = 'AEN';
            p3.Product_Country__c = 'IN';
            p3.IsActive = true;
            insert p3; 
            
            // Create a test account
            Account testAcct = new Account();
            testAcct.FirstName = 'Account';
            testAcct.LastName = 'My Test Account';
            testAcct.RecordTypeId = accountRecordTypeId;
            insert testAcct;
            
            //Create a test case  
            Case testCase = new Case();      
            testCase.Origin = 'Phone';
            testCase.Status = 'New';
            testCase.Order_Number__c = '1234'; 
            insert testCase;
            
            
            List<B2C_InvokeCAPASafetyFlow.Flowinput> rtList= new List<B2C_InvokeCAPASafetyFlow.Flowinput>();
            B2C_InvokeCAPASafetyFlow.Flowinput rti = new B2C_InvokeCAPASafetyFlow.Flowinput();
            rti.CaseId=testCase.id;
            rtList.add(rti);
            Test.startTest();
            B2C_InvokeCAPASafetyFlow.invokeSafetyEmailSubflow(rtList);
            Test.stopTest();
            
        }
    }
}