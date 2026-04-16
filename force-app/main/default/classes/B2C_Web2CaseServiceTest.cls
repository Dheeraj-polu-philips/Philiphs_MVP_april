/**
@Classname :       B2C_Web2CaseServiceTest
@Description :     This test class is written to cover  B2C_WebToCaseController. 
@Author:           Sandip Padekar
@Last Modified:    8/27/2014
**/

@isTest(SeeAllData=false)
public class B2C_Web2CaseServiceTest{
    
    /**
    @Description: Coverage method to submit.
    @Param :      Void.
    @Return:      Void.
    **/
    static TestMethod void Web2CaseServiceHandlerTest() {
        List<Case> testCaseListMatch = new List<Case>();
        list<B2C_WebToCaseSetting__c> B2C_WebToCaseSetting =B2C_TestDataUtility.getB2C_WebToCaseSetting();
        List<Account> personAccountList = new List<Account>();
        B2C_TestDataUtility.insertAccountMatch();
        test.startTest();  
            
            testCaseListMatch = B2C_TestDataUtility.getCaseDataMatch();
            insert testCaseListMatch[0];
            
        Case Caseobj = new Case();
        Account personAccount = new Account();
        
        list<Case> casList = new list<Case>();
        Caseobj = B2C_TestDataUtility.getCasejanRain();
        casList.add(Caseobj);
        insert casList;
        personAccount = B2C_TestDataUtility.getPersonAccount();
        insert personAccount;
        
        List<B2C_WebToCaseSetting__c> webCusList = new List<B2C_WebToCaseSetting__c>();
        B2C_WebToCaseSetting__c cus = new B2C_WebToCaseSetting__c();
        cus.Name='CL2';
        cus.Account_Fields__c=' PersonEmail';
        cus.Branch__c='CL';
        cus.Case_Fields__c='Email_Address__c';
        cus.QueriableFields__c='Id,PersonOtherStreet,PersonOtherPostalCode,PersonOtherCity,PersonOtherState,PersonOtherCountry,PersonOtherPhone,PersonHomePhone,PersonEmail,FirstName,LastName,Language__c,PersonContactId,House_Number__c,RecordTypeId';
        webCusList.add(cus);
        insert webCusList; 
        
        //B2C_Web2CaseService.WebToCase(testCaseListMatch);
        //B2C_Web2CaseService.getPersonAccount(testCaseListMatch);
        B2C_Web2CaseService.updateAccount(Caseobj,personAccount);
        B2C_Web2CaseService.getQueryString(webCusList,casList);
        B2C_JanRainData.getJanrainConsumerData(Caseobj.Email_Address__c,Caseobj.First_Name__c,Caseobj.Last_Name__c);
                  
        test.stopTest();
    }
}