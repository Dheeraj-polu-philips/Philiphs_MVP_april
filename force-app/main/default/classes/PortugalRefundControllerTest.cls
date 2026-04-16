@isTest
public class PortugalRefundControllerTest {
     public static boolean isEmailVerified = false;
     public static boolean isOTPVerified = false;
     public static boolean isAccountInfoSubmitted =false;
	   
    @isTest
    public static void testCase1() {
        Account acc = new Account();
        acc.recordtypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId(); 
        acc.PersonEmail = 'test@test.com';
        acc.PersonOtherCountry = 'Portugal';
        acc.FirstName = 'TestFName';
        acc.LastName = 'TestLName';
        insert acc;
        
        Case cs = new Case();
        cs.Origin = 'Phone';
        cs.Status = 'New';
        cs.Case_Domain__c = 'ONLINE SHOP';
        cs.Case_Type__c = 'Refund';
        cs.Case_Reason__c = 'Refund update';
        cs.AccountId = acc.Id;
        insert cs;

        Refund_Tracking__c rt = new Refund_Tracking__c();
        rt.Case__c = '60-00000001';
        rt.CaseNumber__c = cs.id;
        rt.ConsumerHomeCity__c = 'testCity';
        rt.ConsumerHomeCountryCode__c = 'PT';
        rt.ConsumerHomePO__c = '700101';
        rt.ConsumerHomeStreet__c = 'testStreet';
        rt.ConsumerName__c = 'testName';
        rt.Document_Number__c ='98670';
        rt.Email__c ='test@test.com';
        rt.IBAN__c = 'PT12345678901234567890123';
        rt.IBANaccountNo__c = '12345678';
        rt.IBANcountry__c = 'PT';
        rt.Is_Submitted__c = false;
        rt.OTP__c = '0050';
        rt.ProductMAGCode__c = 'wet&dryTrimmer';
        rt.Refund_Amount__c = 65.00;
        insert rt;
        
        Test.startTest();
        List<Refund_Tracking__c> refundTrackingList = [select id, name, email__c from Refund_Tracking__c where name=:rt.Name and email__c=:rt.Email__c];
        system.debug('refundTrackingList='+refundTrackingList);
        
        boolean result = PortugalRefundController.emailVerification(rt.Email__c, rt.Name);
        PortugalRefundController.generateOTP(rt.Name);
        boolean result1 = PortugalRefundController.otpVerification(rt.OTP__c, rt.Name);
        Test.stopTest(); 
    }
}