/*****************************************************************************************************************************
  @Author  : Priyanka Rajput
* @Date : 1/07/2024
* @Project: Oral Health care
* @Description  : This class used test class for BP_CustomerSureSurveyTriggerHandler. 
* @Test Class : BP_CustomerSureSurveyTriggerHandlerTest
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0		    Priyanka Rajput			01-Jul-2024		 Initial
1.1         Hrishikesh Upadhye      25-Sep-2024      Changes related to import the Evaluation Lunch & Learn sign-up 
													 related changes to create BP_Sampling__c record
1.2			Hrishikesh Upadhye		11-Mar-2025		 Changes related to US3646725
1.3			Hrishikesh Upadhye		26-Sep-2025		 Changes related to US3953822 optimization
*****************************************************************************************************************************/
@isTest
public class BP_CustomerSureSurveyTriggerHandlerTest {
    static string integrationProfile = 'BP_OHC Integration Agent';

   @isTest static void testValidEvent() {
        Profile pf=BP_TestSetup.profileName(integrationProfile);        
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        insert ohcUser;
        system.runAs(ohcUser)
        {
            Account acc = BP_TestSetup.businessAccRec('Test Acc', 'NAM','US');
            acc.BillingStreet = 'Street 1';
            acc.BillingCity = 'Stockholm';
            acc.BP_PowerCerv_Account_Id__c = '100914734';
            insert acc;
        }

        // Create a test event instance
        String body='{"reference": "100914734","answers": [{"question_id": 50390,"question": "How satisfied are you with using the Philips Sonicare toothbrush?","answer": "Fairly satisfied","type":';
		String body1='"Rating"},{"question_id": 50313,"question": "How likely are you to recommend Philips Sonicare to a friend or colleague?","answer": "9","type": "Rating"},';
		String body2='{"question_id": 12349,"question": "Is there anything else you would like to tell us?","answer": "MOR Brand Answer 1","type": "Text"}],"survey": {"id":7515,"name": "Survey 1"},';
		String body3='"feedback_request" : {"sent_at": "2024-05-27T22:00:00Z","reminders": [{"sent_at": "2024-06-10T22:00:17Z"},{ "sent_at": "2024-06-24T22:00:11Z"}]}}';
        body= body+body1+body2+body3;
        BP_Customer_Sure_Survey__e surveyEvent = new BP_Customer_Sure_Survey__e(Body__c=body);
                
        Test.startTest();
        
        // Publish test event
        Database.SaveResult sr = EventBus.publish(surveyEvent);
            
        Test.stopTest();
        
        // Verify SaveResult value
        System.assertEquals(true, sr.isSuccess());
        
        // Verify that a survey was created by a trigger.
        List<BP_Sample_Survey__c> survey = [SELECT Id FROM BP_Sample_Survey__c];
        // Validate that this survey was found
        System.assertEquals(1, survey.size());
    }
       
    @isTest 
    static void testValidLunchAndLearnEvent() {
        Profile pf=BP_TestSetup.profileName(integrationProfile);        
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        insert ohcUser;
        system.runAs(ohcUser)
        {
            Account acc = BP_TestSetup.businessAccRec('Test Acc1', 'NAM','US');
            acc.BillingStreet = 'St 1';
            acc.BillingCity = 'Chicago';
            acc.BillingPostalCode='37010-7743';
            acc.BP_PowerCerv_Account_Id__c = '100914731';
            insert acc;
        }
        
        List<Account> accList = [Select Id from Account];
        system.debug('accList--'+accList.size());
        // Create a test event instance
        String str1 ='{"id":2027623,"reference":null,"fields":{"company_code":"100914731"},"answers":[{"question_id":9508,"question":"Please input the Evaluation Lunch \u0026 Learn Event ID';
		String str2=' (Ask your Philips business manager)","answer":"100914731","type":"Text"},{"question_id":9529,"question":"First Name","answer":"Test15","type":"Text"},';
		String str3='{"question_id":9530,"question":"Last Name","answer":"Name15","type":"Text"},{"question_id":10401,"question":"Email","answer":"test.check@test.com","type":"Text"}],';
		String str4='"submitted_at":"2024-10-17T12:10:27Z","updated_at":"2024-10-17T12:10:27Z","survey_id":7939,"Marketing_optin":true,"survey":{"id":7939,"name":"Sonicare PTB In-person Eval L\u0026L signup","locale":"en"}}';
        str1=str1+str2+str3+str4;
        BP_Customer_Sure_Survey__e surveyEvent = new BP_Customer_Sure_Survey__e(Body__c=str1);
                  
        Test.startTest();
        
        // Publish test event
        Database.SaveResult sr = EventBus.publish(surveyEvent);
            
        Test.stopTest();
        
        // Verify SaveResult value
        System.assertEquals(true, sr.isSuccess());
        
        // Verify that a survey was created by a trigger.
        List<BP_Sampling__c> sample = [SELECT Id FROM BP_Sampling__c];
        // Validate that this survey was found
        System.assertEquals(1, sample.size());
    }
    
    @isTest 
    static void testLunchAndLearnErrorEvent() {
        Profile pf=BP_TestSetup.profileName(integrationProfile);        
        User ohcUser = BP_TestSetup.createUser('firstName1', 'LastName1', pf.Id);
        insert ohcUser;
        system.runAs(ohcUser)
        {
            Account acc = BP_TestSetup.businessAccRec('Test Acc2', 'NAM','CA');
            acc.BillingStreet = 'Street 2';
            acc.BillingCity = 'Ottawa';
            acc.BillingPostalCode='K1A 0A0';
            acc.BP_PowerCerv_Account_Id__c = '10147312';
            insert acc;
        }
        // Create a test event instance
        String str1 ='{"id":2027623,"reference":null,"fields":{"company_code":"1009147"},"answers":[{"question_id":9508,"question":"Please input the Evaluation Lunch \u0026 Learn Event ID';
		String str2=' (Ask your Philips business manager)","answer":"100914731","type":"Text"},{"question_id":9529,"question":"First Name","answer":"Test15","type":"Text"},';
		String str3='{"question_id":9530,"question":"Last Name","answer":"Name15","type":"Text"},{"question_id":10401,"question":"Email","answer":"test.check@test.com","type":"Text"}],';
		String str4='"submitted_at":"2024-10-17T12:10:27Z","updated_at":"2024-10-17T12:10:27Z","survey_id":8479,"Marketing_optin":true, "survey":{"id":8479,"name":"Sonicare PTB In-person Eval L\u0026L signup","locale":"en"}}';
        str1=str1+str2+str3+str4;
        BP_Customer_Sure_Survey__e surveyEvent = new BP_Customer_Sure_Survey__e(Body__c=str1);
                  
        Test.startTest();
        
        // Publish test event
        Database.SaveResult sr = EventBus.publish(surveyEvent);
            
        Test.stopTest();
        
        // Verify SaveResult value
        System.assertEquals(true, sr.isSuccess());
        
        // Verify that a survey was created by a trigger.
        List<BP_Sampling__c> sample = [SELECT Id FROM BP_Sampling__c];
        // Validate that this survey was found
        System.assertEquals(0, sample.size());
    }

    @isTest 
    static void testValidLunchNLearnSurvey() {
        Profile pf=BP_TestSetup.profileName(integrationProfile);        
        User ohcUser = BP_TestSetup.createUser('firstName1', 'LastName1', pf.Id);
        insert ohcUser;
        system.runAs(ohcUser)
        {
            Account acc = BP_TestSetup.businessAccRec('Test Acc2', 'NAM','US');
            acc.BillingStreet = 'Street 21';
            acc.BillingCity = 'Stockholm';
            acc.BillingPostalCode='37010-7744';
            acc.BP_PowerCerv_Account_Id__c = '100914732';
            insert acc;
        }
        // Create a test event instance
        String str1 ='{"id":2027623,"reference":null,"machine_id":null,"survey_id":7937,"answers":[{"question_id":54675,"question":"How satisfied are you with using the Philips ';
		String str2=' Sonicare toothbrush? ","answer":"Very satisfied","type":"Rating"},{"question_id":10400,"question":"Name","answer":"Test1 Test2","type":"Text"},';
		String str3='{"question_id":54683,"question":"Which toothbrush(es) are you using at the moment? Select all that apply.","answer":"Waterpik","type":"Checkbox"},';
        String str4='{"question_id":10401,"question":"Email","answer":"test.check1@test.com","type":"Text"}],"fields":{"company_code":"100914732"},';
		String str5='"submitted_at":"2024-10-17T12:10:27Z","updated_at":"2024-10-17T12:10:27Z","survey":{"id":7937,"name":"Sonicare PTB In-person Eval L\u0026L Experience 1st Survey","locale":"en"}}';
        str1=str1+str2+str3+str4+str5;
        BP_Customer_Sure_Survey__e surveyEvent = new BP_Customer_Sure_Survey__e(Body__c=str1);
                  
        Test.startTest();
        
        // Publish test event
        Database.SaveResult sr = EventBus.publish(surveyEvent);
            
        Test.stopTest();
        
        // Verify SaveResult value
        System.assertEquals(true, sr.isSuccess());
        
        // Verify that a survey was created by a trigger.
        List<BP_Sample_Survey__c> surveyRec = [SELECT Id FROM BP_Sample_Survey__c];
        // Validate that this survey was found
        System.assertEquals(1, surveyRec.size());
    }
    
    
    @isTest static void testWrapper() {
        Profile pf=BP_TestSetup.profileName(integrationProfile);        
        User ohcUser = BP_TestSetup.createUser('firstName2', 'LastName2', pf.Id);
        insert ohcUser;
        system.runAs(ohcUser)
        {
            Account acc = BP_TestSetup.businessAccRec('Test Acc3', 'NAM','US');
            acc.BillingStreet = 'Gatan 3';
            acc.BillingCity = 'Stockholm';
            acc.BillingPostalCode='37010-7745';
            acc.BP_PowerCerv_Account_Id__c = '1009147343';
            insert acc;
        }
        Test.startTest();
        BP_CustomerSureSurveyTriggerHandler.SurveyAnswersWrapper surveyAnswer = new BP_CustomerSureSurveyTriggerHandler.SurveyAnswersWrapper(50390, 
                                                                                                      'How satisfied are you with using the Philips Sonicare toothbrush?', 
                                                                                                       'Fairly satisfied', 'Rating');
        BP_CustomerSureSurveyTriggerHandler.SurveyDetailsWrapper surveyDetails = new BP_CustomerSureSurveyTriggerHandler.SurveyDetailsWrapper('7515',
                                                                                                        'Sonicare PTB Experience 2nd Survey');        
    	BP_CustomerSureSurveyTriggerHandler.RemindersWrapper reminderDetails = new BP_CustomerSureSurveyTriggerHandler.RemindersWrapper( Date.TODAY());        
		List<BP_CustomerSureSurveyTriggerHandler.RemindersWrapper> reminderList= new List<BP_CustomerSureSurveyTriggerHandler.RemindersWrapper>();
        reminderList.add(reminderDetails);
        BP_CustomerSureSurveyTriggerHandler.FeedbackRequestWrapper feedbackReq = new BP_CustomerSureSurveyTriggerHandler.FeedbackRequestWrapper(System.now(), reminderList);        
    	List<BP_CustomerSureSurveyTriggerHandler.SurveyAnswersWrapper> surveyAnswerList = new List<BP_CustomerSureSurveyTriggerHandler.SurveyAnswersWrapper>();
        surveyAnswerList.add(surveyAnswer);
        BP_CustomerSureSurveyTriggerHandler.SurveyFieldsWrapper surveyFields = new BP_CustomerSureSurveyTriggerHandler.SurveyFieldsWrapper('100914731');
        BP_CustomerSureSurveyTriggerHandler.BP_CustomerSureSurveyWrapper surveywrapperRec;
        surveywrapperRec = new BP_CustomerSureSurveyTriggerHandler.BP_CustomerSureSurveyWrapper('7515', surveyAnswerList,surveyDetails,feedbackReq,surveyFields);  
        Test.stopTest();
    }
}