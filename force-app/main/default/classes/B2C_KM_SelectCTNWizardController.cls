/**
@Classname:			B2C_KM_SelectCTNWizardController 
@Description:		This class is written to send valid check (Boolean true / false) to aura component.
@Author:			Sujit Nirkhe
@Modified:			Piyush Sharma - 20 Sept 2022 - Validation for recrod of Request Intake	
@Modified:			Piyush Sharma - 12 Oct 2022 - US2267348: KM Content Intake Form - Assign Product Message Update
**/
public class B2C_KM_SelectCTNWizardController {
    @AuraEnabled
    public static Boolean getValidCheck(String recordId){
        Boolean isValidCheck = false;
        List<Knowledge_Article__kav> kn = [Select Id, IsMasterLanguage,PublishStatus FROM Knowledge_Article__kav WHERE Id =:recordId LIMIT 1];
        if(!kn.isEmpty() && kn[0].IsMasterLanguage == TRUE && kn[0].PublishStatus =='Draft') {
            isValidCheck = true;
        }
        return isValidCheck;
    }

    //US2267348
    @AuraEnabled
    public static String RIValidation(String recordId){
        String riValidStr = '';
        List<B2C_KM_Request_Intake__c> intakeForms = [SELECT Id, RecordType.DeveloperName, B2C_KM_Status__c FROM B2C_KM_Request_Intake__c WHERE Id =: recordId LIMIT 1];
        if(!intakeForms.isEmpty()) {
            String RecrodTypeName = intakeForms[0].RecordType.DeveloperName;
            riValidStr = RecrodTypeName + '-' + intakeForms[0].B2C_KM_Status__c;
        } 
        return riValidStr;
    }
}