/*****************************************************************************************************************************
  @Author  : Priyanka Rajput
* @Date : 1/07/2024
* @Project: Oral Health care
* @Description  : This class used as controller for Bp_SurveyLink and bp_accountSurveyForm LWC. 
* @Test Class : BP_SurveyControllerTest
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0		    Priyanka Rajput			01-Jul-2024		 Initial
1.1         Hrishikesh Upadhye      07-Nov-2024      Changes related US3335964 Evaluation Lunch & Learn Survey1
1.2         Hrishikesh Upadhye      02-Apr-2025      Changes related US3661844 Link related to L&L SignUp
*****************************************************************************************************************************/
public without sharing class BP_SurveyController {
    @AuraEnabled(cacheable=true)
    public static BP_Sample_Survey__c getSurveyData(Id accountId,String surveyId,String surveyRecId) {
        List<BP_Sample_Survey__c> surveyList = new List<BP_Sample_Survey__c>();
        String query = 'SELECT BP_Survey_Id__c,BP_HaveYouUsedPhilipsSonicare__c,BP_WhyNotUsed__c,BP_CSAT_Score__c,';
        query += 'BP_LikedFeatures__c,BP_DislikedFeatures__c,BP_StillUsingPhilipsSonicare__c,';
        query += 'BP_RecommendPhilipsSonicareToPatients__c,BP_TypicalWeekRecommendSonicare__c,';
        query += 'BP_ImprovementRecommendedInSonicare__c,BP_WhyStoppedUsingPhilipsSonicare__c,BP_WhichToothbrushUsing__c,';
        query += 'BP_ToothbrushRecommendingToPatient__c,BP_MOR_Brand__c,BP_NeedToRecommendingToothbrush__c,BP_NPS_Score__c,';
        query += 'BP_ThingToMakePhilipsSonicareBetter__c,BP_ContactName__c,BP_EmailAddress__c';
        query += ' FROM BP_Sample_Survey__c WHERE BP_Account__c = :accountId';
        
        if(surveyRecId != null && surveyRecId != '') {
            query += ' and Id = :surveyRecId LIMIT 1';
            surveyList =  Database.query(query);
        }else{
            query += ' and BP_Survey_Id__c = :surveyId LIMIT 1';
            surveyList =  Database.query(query);
        }
        return surveyList[0];
    }

    @AuraEnabled(cacheable=true)
    public static List<BP_Sample_Survey__c> getAllSurvey(Id accountId) {
        List<BP_Sample_Survey__c> surveys = [SELECT BP_Survey_Id__c,BP_Account__c,BP_ContactName__c  
            FROM BP_Sample_Survey__c 
            WHERE BP_Account__c = :accountId
        ];

        return surveys;
    }

    @AuraEnabled(cacheable=true)
    public static List<BP_Sampling__c> getAllSignUpData(Id accountId) {
        List<BP_Sampling__c> lnlSamples = [SELECT Id,BP_Survey__c,BP_AccountDetail__c,BP_FirstName__c,BP_LastName__c  
            FROM BP_Sampling__c 
            WHERE BP_AccountDetail__c = :accountId and 
            BP_Survey__c =: Label.BP_CustomerSure_Lunch_Learn_SignUp_Name and 
            createdBy.Name='Automated Process'
        ];

        return lnlSamples;
    }

    @AuraEnabled(cacheable=true)
    public static BP_Sampling__c getSamplingData(String sampleId) {
        List<BP_Sampling__c> samplingList = new List<BP_Sampling__c>();
        String query = 'SELECT BP_AccountDetail__c,BP_Survey__c,BP_FirstName__c,BP_LastName__c,';
        query += 'BP_EmailAddress__c,BP_Account_Powercerv_Id__c,BP_AreaOfSpecialty__c,BP_DentalProfessionalLicenseNumber__c,';
        query += 'BP_HXCodeCTN__c,BP_PrimaryPracticeAddress__PostalCode__s,BP_PrimaryPracticeName__c,';
        query += 'BP_PTBCurrentUsageBrand__c,BP_PTBCurrentMORBrand__c,BP_PTBCurrentUsageType__c,BP_RoleInPractice__c,';
        query += 'BP_StateLicenseWasIssuedIn__c,BP_TerritoryBusinessManager__c';
        query += ' FROM BP_Sampling__c WHERE id =:sampleId';
        samplingList =  Database.query(query);
        return samplingList[0];
    }
    
}