/*
  @Author  : Hrishikesh Upadhye
* @Date : 19/06/2024
* @Project: Oral Health care
* @Description  : Test class for BP_SurveyController class. 
@Test Class : BP_SurveyControllerTest
 * */
@isTest
public class BP_SurveyControllerTest {
    static string integrationProfile = 'BP_OHC Integration Agent';
    @isTest
    static void getSurveyDataTest(){
        Profile pf=BP_TestSetup.profileName('BP_OHC Integration Agent');
        User ohcUser=BP_TestSetup.createUser('OHC', 'Integration User', pf.Id);
        insert ohcUser;
        
        System.runAs(ohcUser)
        {
            List<Account> accList=BP_TestSetup.bulkOhcAcc();
            insert accList;
            BP_Sample_Survey__c surveyRec = BP_TestSetup.sampleSurveyRec(accList[1].Id, Label.BP_CustomerSure_Survey1_Id);
            insert surveyRec;
            Test.startTest();
            BP_SurveyController.getSurveyData(accList[1].Id, Label.BP_CustomerSure_Survey1_Id,surveyRec.Id);
            BP_SurveyController.getAllSurvey(accList[1].Id);
        	Test.stopTest();
        }
    }
    
    @isTest 
    static void testMethod1() {
        Profile pf=BP_TestSetup.profileName(integrationProfile);        
        User ohcUser = BP_TestSetup.createUser('Check', 'Test', pf.Id);
        insert ohcUser;
        system.runAs(ohcUser)
        {
            Account acc = BP_TestSetup.businessAccRec('Check Acc1', 'NAM','US');
            acc.BillingStreet = 'Gatan 1';
            acc.BillingCity = 'Stockholm';
            acc.BillingPostalCode='90207';
            acc.BP_PowerCerv_Account_Id__c = '767322';
            insert acc;
        }
        // Create a test event instance
        String str1 ='{"id":2027623,"reference":null,"fields":{"company_code":"767322"},"answers":[{"question_id":9508,"question":"Please input the Evaluation Lunch \u0026 Learn Event ID';
		String str2=' (Ask your Philips business manager)","answer":"767322","type":"Text"},{"question_id":9529,"question":"First Name","answer":"Check15","type":"Text"},';
		String str3='{"question_id":9530,"question":"Last Name","answer":"Test15","type":"Text"},{"question_id":10401,"question":"Email","answer":"test15.check15@test.com","type":"Text"}],';
		String str4='"submitted_at":"2024-10-17T12:10:27Z","updated_at":"2024-10-17T12:10:27Z","survey_id":7939,"Marketing_optin":true,"survey":{"id":7939,"name":"Sonicare PTB In-person Eval L\u0026L signup","locale":"en"}}';
        str1=str1+str2+str3+str4;
        BP_Customer_Sure_Survey__e surveyEvent = new BP_Customer_Sure_Survey__e(Body__c=str1);
                  
        Test.startTest();
        
        // Publish test event
        Database.SaveResult sr = EventBus.publish(surveyEvent);
           
        Test.stopTest();
        
        // Verify SaveResult value
        System.assertEquals(true, sr.isSuccess());
        List<Account> accList = [Select Id from Account];
        // Verify that a survey was created by a trigger.
        List<BP_Sampling__c> sampleList = [SELECT Id FROM BP_Sampling__c];
        // Validate that this survey was found
        System.assertEquals(1, accList.size());
        BP_SurveyController.getAllSignUpData(accList[0].Id);
        BP_SurveyController.getSamplingData(sampleList[0].Id);
        
    }
    

}