/**
@Classname :       B2C_SymptomCodeCheck_ClassTest
@Description :     This test class is written to cover the code for B2C_SymptomCodeCheck_Class class.
@Author:           Isha Amoli
@Last Modified:    30/06/2017
@Last Modified:    7/7/2017 @ Anjali Shukla
@Last Modified:    19/7/2017 @ Anjali Shukla
**/


@isTest(SeeAllData=false)
public class B2C_SymptomCodeCheck_ClassTest{
   
     /**
    @Description: Method to test positive scenarios of B2C_SymptomCodeCheck_Class
    @Return : Void
    @Author : Isha Amoli
    **/
     static TestMethod void B2C_SymptomCodeCheck_ClassTest()
    {
        
        Boolean hasLangRecord = false;
        B2C_CountrySettings__c countryCusObj = new B2C_CountrySettings__c();
        countryCusObj.Name='IN';
        countryCusObj.QnR_enabled__c=true;
        insert countryCusObj;

        
        
        B2C_Case_Reason_QnR__c reasonObj = new B2C_Case_Reason_QnR__c();
        reasonObj.Case_Reason__c= 'Product Issue';
        reasonObj.name ='0101098';
        insert reasonObj;
           
        User u = new User();
        u = B2C_TestDataUtility.getUserDataForSymptomCode();
        insert u;
        
   
   Q_R_Symptom_Coding__c symptomCode = new Q_R_Symptom_Coding__c();
        symptomCode = B2C_TestDataUtility.getSymptomCode1Data();
        insert symptomCode;
        
    
    list<case> caseList = new list<case>();
       caseList =  B2C_TestDataUtility.getCaseDataForSymptomCode();

        insert caseList;
        

        caseList[0].Symptom_code_required__c = true;
        update caseList;
        Test.startTest();
       
        B2C_SymptomCodeCheck_Class controller = new B2C_SymptomCodeCheck_Class ();
        B2C_SymptomCodeCheck_Class.checkCode1(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkCode2('Nonfunctioning',caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkCode3('Testing','Nonfunctioning',caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkDefaultCode1(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkDefaultCode2(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkDefaultCode3(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkDefault(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.escalateCase('Nonfunctioning','Testing','Overheating',caseList[0].Id );
        
            try{
        B2C_SymptomCodeCheck_Class.submitCodes('Nonfunctioning','Testing','Overheating',caseList[0].Id);
        }catch(exception e){
            String exc = e.getMessage();
        }
      
  Test.stopTest();
}

      /**
    @Description: Method to test negative scenarios of B2C_SymptomCodeCheck_Class
    @Return : Void
    @Author : Anjali Shukla
    **/
static TestMethod void B2C_SymptomCodeCheck_ClassTest1()
    {
   Boolean hasLangRecord = false;
    
        B2C_CountrySettings__c countryCusObj = new B2C_CountrySettings__c();
        countryCusObj.Name='IN';
        countryCusObj.QnR_enabled__c=true;
      insert countryCusObj;
           User u = new User();
             u = B2C_TestDataUtility.getUserDataForSymptomCode();
            insert u;
           
   Q_R_Symptom_Coding__c symptomCode = new Q_R_Symptom_Coding__c();
        symptomCode = B2C_TestDataUtility.getSymptomCode2Data();
         insert symptomCode;
           
   list<case> caseList = new list<case>();
       caseList =  B2C_TestDataUtility.getCaseDataForSymptomCode1();
        insert caseList;
        
        caselist[0].Symptom_code_required__c = true;
        update caseList;
        Test.startTest();
        
        B2C_SymptomCodeCheck_Class controller = new B2C_SymptomCodeCheck_Class ();
        B2C_SymptomCodeCheck_Class.checkCode1(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkCode2('Test1',caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkCode3('Test1','Test2',caseList[0].Id); 
        B2C_SymptomCodeCheck_Class.checkDefault(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkDefaultCode1(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkDefaultCode2(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkDefaultCode3(caseList[0].Id);
        
        Test.stopTest();
        
}

    /**
    @Description: Method to test scenario when return of product is not required
    @Return : Void
    @Author : Ramandeep Kaur
    **/

    static TestMethod void B2C_SymptomCodeCheck_ClassTest2()
     {
       
        Boolean hasLangRecord = false;
        B2C_CountrySettings__c countryCusObj = new B2C_CountrySettings__c();
        countryCusObj.Name='IN';
        countryCusObj.QnR_enabled__c=true;
        insert countryCusObj;

        
        
        B2C_Case_Reason_QnR__c reasonObj = new B2C_Case_Reason_QnR__c();
        reasonObj.Case_Reason__c= 'Product Issue';
        reasonObj.name ='0101098';
        insert reasonObj;
           
        User u = new User();
        u = B2C_TestDataUtility.getUserDataForSymptomCode();
        insert u;
        
   
       Q_R_Symptom_Coding__c symptomCode = new Q_R_Symptom_Coding__c();
        symptomCode = B2C_TestDataUtility.getSymptomCode1Data();
        insert symptomCode;
        symptomCode.Requires_Product_Return__c = false;
        update symptomCode;
    
        list<case> caseList = new list<case>();
       caseList =  B2C_TestDataUtility.getCaseDataForSymptomCode();

        insert caseList;
        

        caseList[0].Symptom_code_required__c = true;
        update caseList;
         Test.startTest();
        B2C_SymptomCodeCheck_Class controller = new B2C_SymptomCodeCheck_Class ();
        B2C_SymptomCodeCheck_Class.checkCode1(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkCode2('Nonfunctioning',caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkCode3('Testing','Nonfunctioning',caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkDefaultCode1(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkDefaultCode2(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkDefaultCode3(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkDefault(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.escalateCase('Nonfunctioning','Testing','Overheating',caseList[0].Id );
      
        
            try{
        B2C_SymptomCodeCheck_Class.submitCodes('Nonfunctioning','Testing','Overheating',caseList[0].Id);
       
        }catch(exception e){
            String exc = e.getMessage();
        }
       Test.stopTest();
  }
       /**
    @Description: Method to cover the test coverage of fetchFollowUpInstruction method 
    @Return : Void
    @Author : Sayali Jogee US 2250098
    **/
     static TestMethod void B2C_SymptomCodeCheck_ClassTest3()
     {
       
        Boolean hasLangRecord = false;
        B2C_CountrySettings__c countryCusObj = new B2C_CountrySettings__c();
        countryCusObj.Name='IN';
        countryCusObj.QnR_enabled__c=true;
        insert countryCusObj;

        
        
        B2C_Case_Reason_QnR__c reasonObj = new B2C_Case_Reason_QnR__c();
        reasonObj.Case_Reason__c= 'Product Issue';
        reasonObj.name ='0101098';
        insert reasonObj;
           
        User u = new User();
        u = B2C_TestDataUtility.getUserDataForSymptomCode();
        insert u;
        
         Product2 productDetails = new Product2();
         productDetails.Name = 'TestingSkinCare';
         productDetails.Product_Type__c = 'TestType';
         productDetails.Category__c = 'TestCategory';
         productDetails.SubCategory__c = 'TestSubCategory';
         productDetails.Group__c = 'TestGroup';
         productDetails.ProductCode = 'TestCode';
         productDetails.SubCategory_Code__c = 'TestCategory';
         productDetails.Main_Article_Group_Code__c = 'test';
         insert productDetails;
   
       Q_R_Symptom_Coding__c symptomCode = new Q_R_Symptom_Coding__c();
        symptomCode = B2C_TestDataUtility.getSymptomCode1Data();
        insert symptomCode;
        symptomCode.Requires_Product_Return__c = false;
        symptomCode.Main_Article_Group_Code__c= Label.B2C_Generic_Symptom_Code;
        symptomCode.IsActive__c = true;
        update symptomCode;
    
        list<case> caseList = new list<case>();
       	caseList =  B2C_TestDataUtility.getCaseDataForSymptomCode();
        insert caseList;
        caseList[0].Symptom_code_required__c = true;
        update caseList;
         Test.startTest();
        B2C_SymptomCodeCheck_Class controller = new B2C_SymptomCodeCheck_Class ();
        B2C_SymptomCodeCheck_Class.checkCode1(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkCode2('Nonfunctioning',caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkCode3('Testing','Nonfunctioning',caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkDefaultCode1(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkDefaultCode2(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkDefaultCode3(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.checkDefault(caseList[0].Id);
        B2C_SymptomCodeCheck_Class.escalateCase('Nonfunctioning','Testing','Overheating',caseList[0].Id );
         B2C_SymptomCodeCheck_Class.chekbox(caseList[0].Id);
         B2C_SymptomCodeCheck_Class.checkboxcheck(caseList[0].Id);
          B2C_SymptomCodeCheck_Class.fetchFollowUpInstruction('Nonfunctioning','Testing','Overheating',caseList[0].Id);
         B2C_SymptomCodeCheck_Class.fetchFollowUpCaseDetails(caseList[0].Id);
        
            try{
        B2C_SymptomCodeCheck_Class.submitCodes('Nonfunctioning','Testing','Overheating',caseList[0].Id);
       
        }catch(exception e){
            String exc = e.getMessage();
        }
       Test.stopTest();
  }

}