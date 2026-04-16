/*****************************************************************************************************************************
  @Author  : Priyanka Rajput
* @Date : 1/07/2024
* @Project: Oral Health care
* @Description  : This class used to get sample survey data from Cuystomer Sure and map with Sample Survey object record in SFDC for OHC. 
* @Test Class : BP_CustomerSureSurveyTriggerHandlerTest
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0		    Priyanka Rajput			01-Jul-2024		 Initial
1.1         Hrishikesh Upadhye      25-Sep-2024      Changes related to import the Evaluation Lunch & Learn sign-up 
													 related changes to create BP_Sampling__c record
1.2			Hrishikesh Upadhye		11-Mar-2025		 Changes related to US3646725
1.3         Hrishikesh Upadhye		02-Apr-2025		 Changes related to US3661844
1.4         Hrishikesh Upadhye		21-May-2025		 Changes related to US3756650 L&L Survey1 for Canada
1.5			Hrishikesh Upadhye		26-Sep-2025		 Changes related to US3953822 optimization
*****************************************************************************************************************************/
public without sharing class BP_CustomerSureSurveyTriggerHandler {
    static String  ERROR_DESCRIPTION = 'Evaluation Lunch & Learn Sign-Up Error';
    Static String NAM_MARKET = 'NAM';
    public static BP_CustomerSureSurveyWrapper surveyResponse; 
    public static void getSurveyDetails(List<BP_Customer_Sure_Survey__e> cssList) {
        Map<String, BP_Sample_Survey_Question__mdt> mapSampleSurveyQuestion = BP_Sample_Survey_Question__mdt.getAll();
        Id recTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business_Account').getRecordTypeId();
        //Used to store the Sample Survey data  
        //DescribeSObjectResult objResult = Schema.getGlobalDescribe().get('BP_Sample_Survey__c').getDescribe();
        try{
                //Get the response from customerSure related platform event    
                String jsonSurveyInfo = cssList[0].Body__c;
                List<BP_Sample_Survey__c> surveys = new List<BP_Sample_Survey__c>();
                List<BP_Sampling__c> samples = new List<BP_Sampling__c>(); 
                List<Account> accList = new List<Account>();
                if(jsonSurveyInfo != null){
                    surveyResponse = (BP_CustomerSureSurveyWrapper)JSON.deserialize(jsonSurveyInfo,BP_CustomerSureSurveyWrapper.class);                    
                    Boolean condition1 = (surveyResponse.survey.id == Label.BP_CustomerSure_L_L_Survey1_Id || 
                                          surveyResponse.survey.id == Label.BP_CustomerSure_L_L_Survey1_Canada_Id);
                    Boolean condition2 = (surveyResponse.survey.id == Label.BP_CustomerSure_Lunch_Learn_Survey_Id ||
                                          surveyResponse.survey.id == Label.BP_CustomerSure_Lunch_Learn_Survey_Canada_Id);
                    //survey information present for the customerSure Survey
                    if(surveyResponse.reference != null){
                        //get account to add related survey details 
                        accList = [Select Id, BP_PowerCerv_Account_Id__c,Old_BP_PowerCerv_Account_Id__c From Account 
                                   Where BP_is_OHC_Account__c=true and recordTypeId =:recTypeId and
                                   BP_Market__c=:NAM_MARKET and
                                   (BP_PowerCerv_Account_Id__c =:surveyResponse.reference or 
                                    Old_BP_PowerCerv_Account_Id__c =:surveyResponse.reference) LIMIT 1];
                        if(accList.size() > 0){
                            BP_Sample_Survey__c sampleSurvey = new BP_Sample_Survey__c();
                            sampleSurvey = createSampleSurvey(mapSampleSurveyQuestion,accList,sampleSurvey,surveyResponse);
                            surveys.add(sampleSurvey);     
                        }
                    }else if(condition1){
                        //For Evaluation Lunch & Learn survey 1 
                        //surveyId '7937' for USA
                        //surveyId '8480' for CANADA
                        accList = [Select Id, BP_PowerCerv_Account_Id__c,Old_BP_PowerCerv_Account_Id__c From Account 
                                   Where BP_is_OHC_Account__c=true and recordTypeId =:recTypeId and
                                   BP_Market__c= :NAM_MARKET and
                                   (BP_PowerCerv_Account_Id__c =:surveyResponse.fields.company_code or 
                                    Old_BP_PowerCerv_Account_Id__c =:surveyResponse.fields.company_code) LIMIT 1 ];
                        if(accList.size() > 0){
                            BP_Sample_Survey__c sampleSurvey = new BP_Sample_Survey__c();
                            sampleSurvey = createSampleSurvey(mapSampleSurveyQuestion,accList,sampleSurvey,surveyResponse);
                            surveys.add(sampleSurvey);
                        }
                    }else if(condition2){
                        //For Evaluation Lunch & Learn sign-up - Hrishikesh Upadhye(03-10-2024)
                        //surveyId '7939' for L&L SignUp USA
                        //surveyId '8479' for L&L SignUp Canada
                        accList = [Select Id,BP_District__c,BP_Region__c,BP_Territory__c,BP_PowerCerv_Account_Id__c,Old_BP_PowerCerv_Account_Id__c 
                                   From Account 
                                   Where BP_is_OHC_Account__c=true and recordTypeId =:recTypeId and 
                                   		 BP_Market__c= :NAM_MARKET and
                                   		 (BP_PowerCerv_Account_Id__c =:surveyResponse.fields.company_code or 
                                          Old_BP_PowerCerv_Account_Id__c =:surveyResponse.fields.company_code) LIMIT 1];
                        if(accList.size() > 0){
                            BP_Sampling__c sampleRec = new BP_Sampling__c();
                            sampleRec = createSamplingRecord(mapSampleSurveyQuestion,accList,surveyResponse,sampleRec);
                            samples.add(sampleRec);
                        }else{ //if account not found, captureErrorLog
                                captureErrorLog('BP_CustomerSureSurveyTriggerHandler',
                                                'Customer Id: '+surveyResponse.fields.company_code+' not found for Lunch & Learn Evaluation Sign-Up',
                                                surveyResponse.id,
                                                ERROR_DESCRIPTION,
                                                surveyResponse.survey.id);
                        }
                    }                    
                }            
            
            //insert survey records
            if (surveys.size() > 0) {
                insert surveys;
            }

            //insert sample related records for L&L signUp
            if(samples.size() > 0){
                insert samples;
            }
        }
        catch (Exception e) {
            if(e.getMessage().contains('DUPLICATES_DETECTED') ){
                captureErrorLog('BP_CustomerSureSurveyTriggerHandler:DUPLICATE',
                                 'DUPLICATES_DETECTED, Already existing Sampling record with same First name, Last name and Email address',
                                 surveyResponse.id,
                                 ERROR_DESCRIPTION,
                                 surveyResponse.survey.id);
            }else{
                captureErrorLog('BP_CustomerSureSurveyTriggerHandler Exception',
                                'Line no: '+e.getLineNumber()+'Exception:'+' ' +e.getMessage(),
                                 surveyResponse.id,
                                 ERROR_DESCRIPTION,
                                 surveyResponse.survey.id);
            }            
        }
    }
    
     //This method used to capture Error Log
    public static void captureErrorLog(String objName,string errDesc,string extId,String comment,String surveyId){
        BP_OHC_Error_Log__c ohcEL = new BP_OHC_Error_Log__c();
        ohcEL.BP_Error_Description__c=errDesc;
        ohcEL.BP_Object_Name__c=objName;
        ohcEL.BP_Record_External_Id__c=extId;
        ohcEL.BP_Comments__c=comment;
        ohcEL.BP_Survey_Id__c = surveyId;
        ohcEL.BP_Record_Failure_Time__c= system.now();
        insert ohcEL;
    }

    //This method used to resolve Sonarfix
    public static BP_Sample_Survey__c createSampleSurvey(Map<String, BP_Sample_Survey_Question__mdt> mapSampleSurveyQuestion,
                                                         List<Account> accList,BP_Sample_Survey__c sampleSurvey,
                                                         BP_CustomerSureSurveyWrapper surveyResponse){
        sampleSurvey.BP_Survey_Id__c = surveyResponse.survey.id;                                
        sampleSurvey.BP_Survey_Name__c = surveyResponse.survey.name;
        sampleSurvey.BP_Account__c = accList[0].Id;
        if(surveyResponse.survey.id != Label.BP_CustomerSure_L_L_Survey1_Id &&
           surveyResponse.survey.id != Label.BP_CustomerSure_Lunch_Learn_Survey_Id && 
           surveyResponse.survey.id != Label.BP_CustomerSure_Lunch_Learn_Survey_Canada_Id){
        	sampleSurvey.BP_Survey_Send_On__c = surveyResponse.feedback_request.sent_at.date();                                                         
        }else{
            sampleSurvey.BP_Survey_Send_On__c = surveyResponse.submitted_at.date();
        }
       
       //check feedback_request exists or not 
       if(surveyResponse.feedback_request != null){
            sampleSurvey = getFeedbackRequest(sampleSurvey,surveyResponse);                                                               
        }                                                     
        
        //assign field value based on BP_Sample_Survey_Question__mdt setup
        sampleSurvey = getSurveyAnswers(mapSampleSurveyQuestion,sampleSurvey,surveyResponse);
        return sampleSurvey;
    }

    //This method used to resolve Sonarfix
    public static BP_Sample_Survey__c getFeedbackRequest(BP_Sample_Survey__c sampleSurvey,
                                                         BP_CustomerSureSurveyWrapper surveyResponse){
        if(surveyResponse.feedback_request.reminders != null 
            && surveyResponse.feedback_request.reminders.size()>0){                                
            sampleSurvey.BP_First_Reminder__c = surveyResponse.feedback_request.reminders[0].sent_at.date();
            if(surveyResponse.feedback_request.reminders.size() == 2){
                sampleSurvey.BP_Second_Reminder__c = surveyResponse.feedback_request.reminders[1].sent_at.date();
            }                            
        }
        return sampleSurvey;
    }

    //This method used to resolve Sonarfix
    public static BP_Sample_Survey__c getSurveyAnswers(Map<String, BP_Sample_Survey_Question__mdt> mapSampleSurveyQuestion,
                                                       BP_Sample_Survey__c sampleSurvey,
                                                       BP_CustomerSureSurveyWrapper surveyResponse){
        //Used to store the Sample Survey data  
        DescribeSObjectResult objResult = BP_Sample_Survey__c.sObjectType.getDescribe();
        String skipSurveyQuestionsUSA= Label.BP_CustomerSure_Skip_Survey_Question_Id;
        list<String> skipSurveyQuestionListUSA =skipSurveyQuestionsUSA.split(',');
        String skipSurveyQuestionsCanada= Label.BP_CustomerSure_Skip_Survey_Question_Id_Canada;
        list<String> skipSurveyQuestionListCanada =skipSurveyQuestionsCanada.split(','); 
                                                           
        for(SurveyAnswersWrapper ans : surveyResponse.answers){                
            if(mapSampleSurveyQuestion.containsKey('ID'+ String.valueOf(ans.question_id))
               && ( (surveyResponse.survey.id == Label.BP_CustomerSure_L_L_Survey1_Id &&
                     !skipSurveyQuestionListUSA.contains(String.valueOf(ans.question_id)) ) || 
                   (surveyResponse.survey.id == Label.BP_CustomerSure_L_L_Survey1_Canada_Id &&
                     !skipSurveyQuestionListCanada.contains(String.valueOf(ans.question_id))) )){
                //Get answer field related to question
                String answerField = mapSampleSurveyQuestion.get('ID'+ String.valueOf(ans.question_id)).BP_Answer__c;
                Schema.DisplayType fieldDataType = objResult.fields.getMap().get(answerField).getDescribe().getType(); 
                if(fieldDataType == Schema.DisplayType.DOUBLE){
                    sampleSurvey.put(answerField, DOUBLE.valueOf(ans.answer)); 
                }else if(objResult.fields.getMap().get(answerField).getDescribe().getLength() == 131072){
                    if((String)sampleSurvey.get(answerField) != null){
                        String answer = (String)sampleSurvey.get(answerField);
                        sampleSurvey.put(answerField, answer +', '+ ans.answer);
                    }
                    else{
                        sampleSurvey.put(answerField, ans.answer);                                                 
                    }
                }  
                else{
                    sampleSurvey.put(answerField, ans.answer);
                }
            } 
        }
        return sampleSurvey;
    }

    //Create BP_Sampling__c record for L&L signUp
    public static BP_Sampling__c createSamplingRecord(Map<String, BP_Sample_Survey_Question__mdt> mapSampleSurveyQuestion,List<Account> accList,
                                                        BP_CustomerSureSurveyWrapper surveyResponse,BP_Sampling__c sampleRec){
        //Used to store the sampling data related to L&L SignUp form
        DescribeSObjectResult sampleObj = BP_Sampling__c.sObjectType.getDescribe();                                                    
            sampleRec.BP_AccountDetail__c = accList[0].Id;
            sampleRec.BP_Survey__c = 'Sonicare PTB In-person Eval L&L signup';
            sampleRec.BP_CustomerSureID__c = surveyResponse.Id;
            sampleRec.BP_Status__c = 'Converted';
            sampleRec.BP_SampleType__c = 'TBM In-office PowerToothbrush';
            sampleRec.BP_EmailAddress__c = surveyResponse.email;
            sampleRec.BP_SampleOrderDate__c = surveyResponse.submitted_at.date();
            sampleRec.BP_AcknowledgeAllSampleInfoIsTrue__c= true;
            sampleRec.BP_MarketingOptIn__c= surveyResponse.Marketing_optin;                                                                                                  
            //get territory,district,region information from related Account 
          	if(surveyResponse.survey.id == Label.BP_CustomerSure_Lunch_Learn_Survey_Id ||
               surveyResponse.survey.id == Label.BP_CustomerSure_Lunch_Learn_Survey_Canada_Id){
                sampleRec.BP_Market__c= 'NAM';
                sampleRec.BP_District__c = accList[0].BP_District__c;
                sampleRec.BP_Region__c = accList[0].BP_Region__c;
                sampleRec.BP_Territory__c = accList[0].BP_Territory__c;
            }
            String skipQuestionsUSA= Label.BP_CustomerSure_Skip_Question_Id;
            list<String> skipQuestionListUSA =skipQuestionsUSA.split(',');
            String skipQuestionsCanada= Label.BP_CustomerSure_Skip_Question_Id_CA;
            list<String> skipQuestionListCanada =skipQuestionsCanada.split(',');                                                
              
                        
            for(SurveyAnswersWrapper ans : surveyResponse.answers){
                if( (surveyResponse.survey.id == Label.BP_CustomerSure_Lunch_Learn_Survey_Id && 
                     !skipQuestionListUSA.contains(String.valueOf(ans.question_id)) ) ||
                   (surveyResponse.survey.id == Label.BP_CustomerSure_Lunch_Learn_Survey_Canada_Id &&
                    !skipQuestionListCanada.contains(String.valueOf(ans.question_id)) )
                   ){
                        String answerField = mapSampleSurveyQuestion.get('ID'+ String.valueOf(ans.question_id)).BP_Answer__c;
                        Schema.DisplayType fieldDataType = sampleObj.fields.getMap().get(answerField).getDescribe().getType(); 
                    
                        if(fieldDataType == Schema.DisplayType.DOUBLE){
                            sampleRec.put(answerField, DOUBLE.valueOf(ans.answer)); 
                        }else if(fieldDataType == Schema.DisplayType.BOOLEAN){
                            sampleRec.put(answerField, (ans.answer=='Yes') ? true : false); 
                        }else {
                            sampleRec.put(answerField, ans.answer);
                        }
                }
            }                         
        return sampleRec; 
    }

    
    //Wrapper class related to Survey
    public class BP_CustomerSureSurveyWrapper {
        public String id;
        public String email;
        public Boolean Marketing_optin;
        public String reference;
        public String company_code;
        public DateTime submitted_at;
        public List<SurveyAnswersWrapper> answers;      
        public SurveyDetailsWrapper survey;
        public FeedbackRequestWrapper feedback_request;
        public SurveyFieldsWrapper fields;       
        
        public BP_CustomerSureSurveyWrapper(String reference, List<SurveyAnswersWrapper> answers,
                                            SurveyDetailsWrapper survey, FeedbackRequestWrapper feedback_request,
                                            SurveyFieldsWrapper fields){
            this.id=id;
            this.email=email;
            this.Marketing_optin =Marketing_optin;                                   
            this.reference = reference;
            this.answers = answers;
            this.survey = survey;
            this.submitted_at = submitted_at;
            this.feedback_request = feedback_request;
            this.fields = fields;
        }
    }
   
    //Wrapper class related to SurveyAnswers
    public class SurveyAnswersWrapper{        
        public Integer question_id;        
        public String question;        
        public String answer;        
        public String type;
        
        public SurveyAnswersWrapper(Integer question_id, String question, String answer, String type){
            this.question_id = question_id;
            this.question = question; 
            this.answer = answer;
            this.type = type;
        }   
    }
    
    //Wrapper class related to SurveyDetails
    public class SurveyDetailsWrapper{        
        public String id;        
        public String name;        
        
        public SurveyDetailsWrapper(String id,String name){
            this.id = id;
            this.name = name;            
        }   
    }
    
    //Wrapper related to FeedbackRequest
    public class FeedbackRequestWrapper{        
        public DateTime sent_at;
        public List<RemindersWrapper> reminders;        
        
        public FeedbackRequestWrapper(DateTime sent_at, List<RemindersWrapper> reminders){
            this.sent_at = sent_at;
            this.reminders = reminders;            
        }   
    }
    	//Wrapper related to Reminders
    public class RemindersWrapper{        
        public DateTime sent_at; 
        public RemindersWrapper(DateTime sent_at){
            this.sent_at = sent_at;            
        }   
    }
	//Wrapper related to SurveyFields
    public class SurveyFieldsWrapper{
        public String company_code;
        public SurveyFieldsWrapper(String company_code){
            this.company_code = company_code;            
        }   
    }
}