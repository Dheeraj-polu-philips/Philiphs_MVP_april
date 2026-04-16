/**
@Classname :       B2C_QnRValidationTest
@Description :     This test class is written to to cover the code for B2C_QnRValidation class.
@Author:           Anjali Shukla
@Last Modified:    30/06/2017
**/

@isTest(SeeAllData=false)
public class B2C_QnRValidationTest {

        /**
    @Description: Insert Case records which satisfy QnR coding.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void showQnRErrorTest()
    {
    B2C_CountrySettings__c countryCusObj = new B2C_CountrySettings__c();
        countryCusObj.Name='IN';
        countryCusObj.QnR_enabled__c=true;
        insert countryCusObj;
        
       B2C_Case_Reason_QnR__c reasonCusObj = new B2C_Case_Reason_QnR__c();
        reasonCusObj.Name='Product Issue';
        reasonCusObj.Case_Reason__c='Product Issue';
        insert reasonCusObj;
        
        Product2 productDetails = new Product2();
        productDetails.Name = 'TestingSkinCare';
        productDetails.Product_Type__c = 'TestType';
        productDetails.Category__c = 'TestCategory';
        productDetails.SubCategory__c = 'TestSubCategory';
        productDetails.Group__c = 'TestGroup';
        productDetails.ProductCode = 'TestCode';
        productDetails.SubCategory_Code__c = 'TestCategory';
        productDetails.Product_Country__c = 'IN';
        insert productDetails;
        system.debug('### product inserted'+productDetails);
        
        Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId();
        Account personAccount = new Account();
        personAccount.RecordTypeId= accountRecordTypeId ;
        personAccount.FirstName = 'James';
        personAccount.LastName = 'Harrison';
        personAccount.PersonEmail = 'mayank.jain2007@gmail.com';
        personAccount.Phone='1234567890';
        personAccount.AccountNumber='98765';
        personAccount.PersonOtherPostalCode='567';
        personAccount.BillingPostalCode='876';
        personAccount.ShippingPostalCode='345';
        personAccount.PersonOtherCity='Pune';
        personAccount.BillingCountry = 'India';
        personAccount.BillingCountryCode = 'IN';
        personAccount.BillingCity='Mumbai';
        personAccount.ShippingCity ='Nagpur';
        personAccount.PersonOtherStreet='Bandra'; 
        personAccount.BillingStreet = 'Worli';
        personAccount.ShippingStreet='Dadar';
        personAccount.UUID__c='1b9f67c1-9b06-4d55-8e07-3b44937f4d7b';
        personAccount.PersonOtherCountry = 'India';
        personAccount.PersonOtherState = 'Karnataka';
        personAccount.PersonMobilePhone = '1234567890';
        insert personAccount;
        system.debug('### account inserted'+personAccount);
        
        Q_R_Symptom_Coding__c symptomCode = new Q_R_Symptom_Coding__c();
        symptomCode.Name = 'TestSymptom';
        symptomCode.Language__c = 'en_US';
        symptomCode.Product_Category_Name__c = 'TestCategory';
        insert symptomCode;
        
        list<case> caseList = new list<case>();
        recordType prodRT = [SELECT Id FROM RecordType WHERE sObjectType='Case' AND Name='Products'];
         for(integer i = 0; i < 5; i++)
        {
            case cs = new case();
            cs.RecordTypeId = prodRT.id;
            cs.Subject = 'new case'+i;
            cs.Origin = 'web';
            cs.Status = 'closed';
            cs.Case_Domain__c = 'CARE';
            cs.Case_Reason__c = 'Product Issue';
            cs.Case_Type__c = 'Product related';
            cs.AccountId = personAccount.id;
            cs.Product__c = productDetails.id;
            caseList.add(cs);
        }
        try{
        	insert caseList;
        }catch (Exception e) {
        System.assert(e.getMessage().contains(Label.B2C_Symptom_code_error), 'Error=' + e.getMessage());
    }
  
    }   
    
}